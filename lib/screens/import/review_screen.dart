import 'package:isked/components/unsaved_changes_guard.dart';
import 'package:isked/screens/import/scan_comparison_screen.dart';
import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' as drift;
import 'package:uuid/uuid.dart';

import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/schedule_providers.dart';
import 'package:isked/providers/engine_providers.dart';
import 'package:isked/services/extraction/schedule_parser.dart';
import 'package:isked/domain/engine/schedule_validation.dart';
import 'package:isked/services/extraction/subject_matcher.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  final ExtractionResult extractionResult;

  const ReviewScreen({super.key, required this.extractionResult});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  late List<ExtractedEvent> _events;
  bool _isSaving = false;
  bool _saved = false;
  String _scheduleType = 'class';
  final _nameController = TextEditingController(text: 'My schedule');
  final _companyController = TextEditingController();
  final _requiredHoursController = TextEditingController(text: '486');
  ExtractedEvent? _expandedEvent;
  final _editorKey = GlobalKey();
  final Set<ExtractedEvent> _separateLabels = {};
  final Map<ExtractedEvent, int> _titleRevisions = {};

  // Curated Neo-Brutalist Subject Color Palette
  static final List<Color> _subjectPalette = [
    AppColors.coralOrange,
    AppColors.tealMint,
    AppColors.brightYellow,
    AppColors.softBlue,
    AppColors.lavenderPurple,
    AppColors.pinkRose,
  ];

  @override
  void initState() {
    super.initState();
    _events = List.from(widget.extractionResult.events);
    _initializeSubjectColors();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _requiredHoursController.dispose();
    super.dispose();
  }

  void _initializeSubjectColors() {
    final subjectColorMap = <String, int>{};
    int colorIndex = 0;

    for (final event in _events) {
      final key = SubjectMatcher.labelKey(event.title ?? 'Untitled');
      if (!subjectColorMap.containsKey(key)) {
        subjectColorMap[key] =
            event.color ??
            _subjectPalette[colorIndex % _subjectPalette.length].toARGB32();
        colorIndex++;
      }
      event.color = subjectColorMap[key];
    }
  }

  /// Changes the color of all events matching the given subject title
  void _syncSubjectColor(String subjectTitle, Color newColor) {
    if (_isSaving) return;
    final target = SubjectMatcher.labelKey(subjectTitle);
    setState(() {
      for (final event in _events) {
        if (!_separateLabels.contains(event) &&
            SubjectMatcher.labelKey(event.title ?? 'Untitled') == target) {
          event.color = newColor.toARGB32();
        }
      }
    });
  }

  int _timeToMinutes(String time) {
    final parts = time.split(':');
    final h = int.tryParse(parts[0]) ?? 0;
    final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return h * 60 + m;
  }

  Future<void> _saveSchedule() async {
    if (_isSaving || _events.isEmpty) return;
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter a schedule name.')));
      return;
    }
    for (var i = 0; i < _events.length; i++) {
      final event = _events[i];
      final error = ScheduleValidation.eventError(
        title: event.title,
        weekday: event.dayOfWeek,
        start: event.startTime,
        end: event.endTime,
      );
      if (error != null ||
          event.fieldConfidence['matchedLabel'] == 0.0 ||
          event.fieldConfidence['inferred'] == 0.0 ||
          event.fieldConfidence['invalidMeridiem'] == 0.0) {
        _openEditor(event);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Class ${i + 1}: ${error ?? (event.fieldConfidence['matchedLabel'] == 0.0 ? 'Accept the label match or keep it separate.' : 'Confirm the start and end times.')}',
            ),
          ),
        );
        return;
      }
    }
    setState(() => _isSaving = true);

    try {
      final scheduleDao = ref.read(scheduleDaoProvider);
      final entryDao = ref.read(scheduleEntryDaoProvider);

      const uuid = Uuid();
      final scheduleId = uuid.v4();

      final companions = <ScheduleEntriesCompanion>[];
      for (int i = 0; i < _events.length; i++) {
        final e = _events[i];
        companions.add(
          ScheduleEntriesCompanion.insert(
            id: uuid.v4(),
            scheduleId: scheduleId,
            title: e.title!.trim(),
            dayOfWeek: e.dayOfWeek!,
            startTime: e.startTime!,
            endTime: e.endTime!,
            location: drift.Value(e.location),
            instructor: drift.Value(e.instructor),
            category: drift.Value(
              e.category ?? (_scheduleType == 'ojt' ? 'ojt' : 'class'),
            ),
            color: drift.Value(
              e.color ?? _subjectPalette[i % _subjectPalette.length].toARGB32(),
            ),
            isAllDay: const drift.Value(false),
            createdAt: drift.Value(DateTime.now()),
            updatedAt: drift.Value(DateTime.now()),
          ),
        );
      }

      final reqMins = _scheduleType == 'ojt'
          ? ((double.tryParse(_requiredHoursController.text.trim()) ?? 486) *
                    60)
                .round()
                .clamp(60, 1000000)
          : null;
      final companyText = _companyController.text.trim();

      final database = ref.read(databaseProvider);
      await database.transaction(() async {
        await (database.update(
          database.schedules,
        )..where((t) => t.isActive.equals(true))).write(
          SchedulesCompanion(
            isActive: const drift.Value(false),
            updatedAt: drift.Value(DateTime.now()),
          ),
        );
        await (database.update(
          database.shiftPatterns,
        )..where((t) => t.isActive.equals(true))).write(
          ShiftPatternsCompanion(
            isActive: const drift.Value(false),
            updatedAt: drift.Value(DateTime.now()),
          ),
        );
        await scheduleDao.insertSchedule(
          SchedulesCompanion.insert(
            id: scheduleId,
            title: _nameController.text.trim(),
            isActive: const drift.Value(true),
            scheduleType: drift.Value(_scheduleType),
            ojtCompany: drift.Value(
              _scheduleType == 'ojt' && companyText.isNotEmpty
                  ? companyText
                  : null,
            ),
            ojtRequiredMinutes: drift.Value(reqMins),
            ojtCompletedOffsetMinutes: drift.Value(
              _scheduleType == 'ojt' ? 0 : null,
            ),
            ojtBreakMinutes: drift.Value(_scheduleType == 'ojt' ? 60 : null),
            ojtDutyMode: drift.Value(_scheduleType == 'ojt' ? 'fixed' : null),
          ),
        );
        await entryDao.insertEntries(companions);
      });

      ref.invalidate(allSchedulesProvider);
      ref.invalidate(activeSchedulesProvider);
      ref.invalidate(allActiveEntriesProvider);
      ref.invalidate(activeShiftPatternsProvider);
      ref.invalidate(isOjtModeProvider);
      ref.invalidate(scheduleStateProvider);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Schedule saved.')));
        _saved = true;
        context.go('/schedule/details/$scheduleId');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppErrors.message(
                e,
                fallback:
                    'Could not save this schedule. Your entries are still available; try again.',
              ),
            ),
          ),
        );
        setState(() => _isSaving = false);
      }
    }
  }

  void _duplicateEvent(int index) {
    setState(() {
      final e = _events[index];
      final clone = ExtractedEvent(
        title: e.title,
        day: e.day,
        startTime: e.startTime,
        endTime: e.endTime,
        location: e.location,
        instructor: e.instructor,
        category: e.category,
        color: e.color,
        sourceColor: e.sourceColor,
        originalTitle: e.originalTitle,
        confidence: e.confidence,
        needsReview: e.needsReview,
        fieldConfidence: Map.from(e.fieldConfidence),
      );
      _events.insert(index + 1, clone);
      if (_separateLabels.contains(e)) _separateLabels.add(clone);
      _expandedEvent = clone;
    });
    _revealEditor();
  }

  void _deleteEvent(int index) {
    final deleted = _events[index];
    setState(() {
      _events.removeAt(index);
      if (identical(_expandedEvent, deleted)) _expandedEvent = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${deleted.title ?? 'Class'}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (!mounted || _isSaving) return;
            setState(() {
              _events.insert(index.clamp(0, _events.length), deleted);
            });
          },
        ),
      ),
    );
  }

  void _addNewClassManually() {
    setState(() {
      final newEvent = ExtractedEvent(
        title: 'New Class',
        day: 'Monday',
        startTime: '08:00',
        endTime: '09:00',
        location: null,
        category: 'class',
        color: _subjectPalette[_events.length % _subjectPalette.length]
            .toARGB32(),
        confidence: 1.0,
        needsReview: false,
      );
      _events.add(newEvent);
      _expandedEvent = newEvent;
    });
    _revealEditor();
  }

  void _exitNow() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/import');
    }
  }

  Future<void> _requestClose() async {
    if (_isSaving) return;
    if (_saved || _events.isEmpty || await confirmDiscardChanges(context)) {
      if (mounted && !_isSaving) _exitNow();
    }
  }

  void _openEditor(ExtractedEvent event) {
    setState(() => _expandedEvent = event);
    _revealEditor();
  }

  void _revealEditor() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final editorContext = _editorKey.currentContext;
      if (!mounted || editorContext == null) return;
      Scrollable.ensureVisible(
        editorContext,
        duration: const Duration(milliseconds: 200),
        alignment: 0.1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final needsReview = _events.where((e) => _issues(e).isNotEmpty).length;
    final ordered = _events.asMap().keys.toList()
      ..sort((a, b) {
        final day = (_events[a].dayOfWeek ?? 8).compareTo(
          _events[b].dayOfWeek ?? 8,
        );
        return day != 0
            ? day
            : (_events[a].startTime ?? '').compareTo(
                _events[b].startTime ?? '',
              );
      });
    return UnsavedChangesGuard(
      hasChanges: !_saved && _events.isNotEmpty,
      busy: _isSaving,
      onExit: _exitNow,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Check Your Classes'),
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _isSaving ? null : _requestClose,
          ),
          actions: [
            if (widget.extractionResult.sourceImagePath != null)
              IconButton(
                tooltip: 'Compare with photo',
                icon: const Icon(Icons.image_search_outlined),
                onPressed: _isSaving
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ScanComparisonScreen(
                            imagePath: widget.extractionResult.sourceImagePath!,
                            events: _events,
                          ),
                        ),
                      ),
              ),
            IconButton(
              tooltip: 'Add class',
              onPressed: _isSaving ? null : _addNewClassManually,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        body: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(
                    labelText: 'Schedule name',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'class',
                      label: Text('Academic / Class'),
                      icon: Icon(Icons.school_rounded, size: 16),
                    ),
                    ButtonSegment(
                      value: 'ojt',
                      label: Text('OJT / Internship'),
                      icon: Icon(Icons.work_rounded, size: 16),
                    ),
                  ],
                  selected: {_scheduleType},
                  onSelectionChanged: _isSaving
                      ? null
                      : (sel) => setState(() => _scheduleType = sel.first),
                ),
                if (_scheduleType == 'ojt') ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _companyController,
                          enabled: !_isSaving,
                          decoration: const InputDecoration(
                            labelText: 'Company / Site (optional)',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _requiredHoursController,
                          enabled: !_isSaving,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Goal Hrs',
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_events.length} classes · ${needsReview == 0 ? 'Ready to save' : '$needsReview need review'}',
                      style: TextStyle(color: muted, fontSize: 13),
                    ),
                    if (widget.extractionResult.sourceImagePath != null)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        icon: const Icon(Icons.image_search_outlined, size: 16),
                        label: const Text(
                          'Compare photo',
                          style: TextStyle(fontSize: 12),
                        ),
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ScanComparisonScreen(
                                      imagePath: widget
                                          .extractionResult
                                          .sourceImagePath!,
                                      events: _events,
                                    ),
                                  ),
                                ),
                      ),
                  ],
                ),
                if (_events.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('No classes found. Tap + to add a class.'),
                  ),
                for (
                  var position = 0;
                  position < ordered.length;
                  position++
                ) ...[
                  if (position == 0 ||
                      _events[ordered[position - 1]].dayOfWeek !=
                          _events[ordered[position]].dayOfWeek)
                    Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 8),
                      child: Text(
                        _events[ordered[position]].day ?? 'Choose day',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  _buildEventCard(ordered[position]),
                ],
              ],
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'New schedule active · Older schedules paused',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving || _events.isEmpty
                        ? null
                        : _saveSchedule,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    child: Text(_isSaving ? 'Saving…' : 'Save schedule'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEventCard(int index) {
    final event = _events[index];
    final expanded = identical(_expandedEvent, event);
    final theme = Theme.of(context);
    final issues = _issues(event);
    final warningColor = theme.brightness == Brightness.dark
        ? AppColors.brightYellow
        : const Color(0xFF855000);
    final color = Color(event.color ?? _subjectPalette.first.toARGB32());
    return Padding(
      key: ObjectKey(event),
      padding: const EdgeInsets.only(bottom: 8),
      child: AbsorbPointer(
        absorbing: _isSaving,
        child: Material(
          color: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: issues.isNotEmpty
                  ? warningColor
                  : theme.colorScheme.outline,
              width: 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  if (expanded) {
                    setState(() => _expandedEvent = null);
                  } else {
                    _openEditor(event);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 5, right: 10),
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.title?.trim().isNotEmpty == true
                                  ? event.title!
                                  : 'Enter class name',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${event.day ?? 'Choose day'} · ${_displayTime(event.startTime)} – ${_displayTime(event.endTime)}',
                              style: TextStyle(
                                fontSize: 13,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (event.location?.trim().isNotEmpty == true)
                              Text(
                                event.location!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            if (issues.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                issues.join(' · '),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: warningColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        expanded ? Icons.expand_less : Icons.edit_outlined,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              if (expanded)
                Padding(
                  key: _editorKey,
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: _buildEditor(event, index),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditor(ExtractedEvent event, int index) {
    return Column(
      key: ObjectKey(event),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 16, thickness: 1),
        TextFormField(
          key: ValueKey(
            '${identityHashCode(event)}:${_titleRevisions[event] ?? 0}',
          ),
          initialValue: event.title ?? '',
          minLines: 1,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: 'Class name',
            isDense: true,
            helperText: event.fieldConfidence['matchedLabel'] == 0.0
                ? 'Read as: ${event.originalTitle ?? ''}'
                : null,
            helperMaxLines: 3,
          ),
          onChanged: (value) => setState(() {
            event.title = value.trim();
            event.fieldConfidence.remove('matchedLabel');
            event.originalTitle = null;
            for (final other in _events) {
              if (!_separateLabels.contains(event) &&
                  !_separateLabels.contains(other) &&
                  !identical(other, event) &&
                  SubjectMatcher.labelKey(other.title ?? '') ==
                      SubjectMatcher.labelKey(event.title!)) {
                event.color = other.color;
                break;
              }
            }
            ScheduleParser().calculateConfidence(event);
          }),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final day in [
              'Monday',
              'Tuesday',
              'Wednesday',
              'Thursday',
              'Friday',
              'Saturday',
              'Sunday',
            ])
              ChoiceChip(
                label: Text(day.substring(0, 3)),
                tooltip: day,
                selected: event.day?.toLowerCase() == day.toLowerCase(),
                onSelected: (_) => setState(() {
                  event.day = day;
                  ScheduleParser().calculateConfidence(event);
                }),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _timeButton(event, start: true),
            _timeButton(event, start: false),
          ],
        ),
        if (event.fieldConfidence['matchedLabel'] == 0.0)
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => _resolveLabel(event, false),
                child: const Text('Accept match'),
              ),
              TextButton(
                onPressed: () => _resolveLabel(event, true),
                child: const Text('Keep separate'),
              ),
            ],
          ),
        if (event.fieldConfidence['inferred'] == 0.0 ||
            event.fieldConfidence['invalidMeridiem'] == 0.0)
          TextButton(
            onPressed:
                ScheduleValidation.timeMinutes(event.startTime) == null ||
                    ScheduleValidation.timeMinutes(event.endTime) == null ||
                    _timeToMinutes(event.endTime!) <=
                        _timeToMinutes(event.startTime!)
                ? null
                : () => setState(() {
                    event.fieldConfidence.remove('inferred');
                    event.fieldConfidence.remove('invalidMeridiem');
                    event.fieldConfidence['confirmedStart'] = 1.0;
                    event.fieldConfidence['confirmedEnd'] = 1.0;
                    ScheduleParser().calculateConfidence(event);
                  }),
            child: const Text('Confirm displayed times'),
          ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: event.location ?? '',
          decoration: const InputDecoration(
            labelText: 'Room / location',
            isDense: true,
          ),
          onChanged: (value) => setState(() => event.location = value.trim()),
        ),
        const SizedBox(height: 12),
        TextFormField(
          initialValue: event.instructor ?? '',
          decoration: const InputDecoration(
            labelText: 'Instructor',
            isDense: true,
          ),
          onChanged: (value) => event.instructor = value.trim(),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final category in ['class', 'lab', 'lecture', 'internship'])
              ChoiceChip(
                label: Text(category),
                selected: (event.category ?? 'class') == category,
                onSelected: (_) => setState(() => event.category = category),
              ),
          ],
        ),
        const SizedBox(height: 8),
        const Text('Subject color', style: TextStyle(fontSize: 12)),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final color in _subjectPalette)
              ChoiceChip(
                avatar: CircleAvatar(backgroundColor: color, radius: 6),
                label: Text(_colorName(color)),
                selected: event.color == color.toARGB32(),
                onSelected: (_) {
                  if (_separateLabels.contains(event)) {
                    setState(() => event.color = color.toARGB32());
                  } else {
                    _syncSubjectColor(event.title ?? '', color);
                  }
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              onPressed: () => _duplicateEvent(index),
              child: const Text('Duplicate'),
            ),
            TextButton(
              onPressed: () => _deleteEvent(index),
              child: const Text('Delete'),
            ),
            if (widget.extractionResult.sourceImagePath != null)
              TextButton.icon(
                icon: const Icon(Icons.image_search_outlined, size: 16),
                label: const Text('Compare photo'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ScanComparisonScreen(
                      imagePath: widget.extractionResult.sourceImagePath!,
                      events: _events,
                    ),
                  ),
                ),
              ),
            TextButton(
              onPressed: () {
                FocusScope.of(context).unfocus();
                setState(() => _expandedEvent = null);
              },
              child: const Text('Done'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _timeButton(ExtractedEvent event, {required bool start}) {
    final time = start ? event.startTime : event.endTime;
    return OutlinedButton(
      onPressed: () => AppErrors.run(context, 'select time', () async {
        final minutes = ScheduleValidation.timeMinutes(time) ?? 480;
        final picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
        );
        if (picked == null || !mounted || _isSaving || !_events.contains(event))
          return;
        setState(() {
          final value =
              '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
          if (start) {
            event.startTime = value;
          } else {
            event.endTime = value;
          }
          event.fieldConfidence[start ? 'confirmedStart' : 'confirmedEnd'] =
              1.0;
          if (event.fieldConfidence['confirmedStart'] == 1.0 &&
              event.fieldConfidence['confirmedEnd'] == 1.0) {
            event.fieldConfidence.remove('inferred');
            event.fieldConfidence.remove('invalidMeridiem');
          }
          ScheduleParser().calculateConfidence(event);
        });
      }),
      child: Text('${start ? 'Start' : 'End'}: ${_displayTime(time)}'),
    );
  }

  String _displayTime(String? time) {
    final minutes = ScheduleValidation.timeMinutes(time);
    if (minutes == null) return 'Choose time';
    final h = minutes ~/ 60;
    return '${h % 12 == 0 ? 12 : h % 12}:${(minutes % 60).toString().padLeft(2, '0')} ${h < 12 ? 'AM' : 'PM'}';
  }

  List<String> _issues(ExtractedEvent event) {
    final issues = <String>[];
    final error = ScheduleValidation.eventError(
      title: event.title,
      weekday: event.dayOfWeek,
      start: event.startTime,
      end: event.endTime,
    );
    if (error != null) issues.add(error);
    if (event.fieldConfidence['matchedLabel'] == 0.0)
      issues.add('Check label match');
    if (event.fieldConfidence['inferred'] == 0.0 ||
        event.fieldConfidence['invalidMeridiem'] == 0.0)
      issues.add('Confirm AM/PM');
    for (final other in _events) {
      if (identical(event, other) ||
          event.dayOfWeek == null ||
          event.dayOfWeek != other.dayOfWeek)
        continue;
      final start = ScheduleValidation.timeMinutes(event.startTime);
      final end = ScheduleValidation.timeMinutes(event.endTime);
      final otherStart = ScheduleValidation.timeMinutes(other.startTime);
      final otherEnd = ScheduleValidation.timeMinutes(other.endTime);
      if (start != null &&
          end != null &&
          otherStart != null &&
          otherEnd != null &&
          start < otherEnd &&
          otherStart < end) {
        issues.add('Overlaps ${other.title ?? 'another class'}');
        break;
      }
    }
    return issues;
  }

  void _resolveLabel(ExtractedEvent event, bool separate) => setState(() {
    if (separate) {
      event.title = event.originalTitle ?? event.title;
      _titleRevisions[event] = (_titleRevisions[event] ?? 0) + 1;
      _separateLabels.add(event);
      final used = _events
          .where((other) => !identical(other, event))
          .map((other) => other.color)
          .toSet();
      event.color = _subjectPalette
          .firstWhere(
            (c) => !used.contains(c.toARGB32()),
            orElse: () =>
                _subjectPalette[_events.indexOf(event) %
                    _subjectPalette.length],
          )
          .toARGB32();
    }
    event.originalTitle = null;
    event.fieldConfidence.remove('matchedLabel');
    ScheduleParser().calculateConfidence(event);
  });

  String _colorName(Color c) {
    if (c == AppColors.coralOrange) return 'Coral';
    if (c == AppColors.tealMint) return 'Mint';
    if (c == AppColors.brightYellow) return 'Yellow';
    if (c == AppColors.softBlue) return 'Blue';
    if (c == AppColors.lavenderPurple) return 'Purple';
    if (c == AppColors.pinkRose) return 'Pink';
    return 'Color';
  }
}
