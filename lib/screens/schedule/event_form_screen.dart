import 'dart:convert';
import 'package:isked/components/unsaved_changes_guard.dart';
import 'package:isked/core/theme/app_typography.dart';
import 'package:isked/providers/schedule_providers.dart';
import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/time_utils.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/preferences_provider.dart';

/// Create or edit a schedule event.
class EventFormScreen extends ConsumerStatefulWidget {
  final String? eventId; // null = create mode
  final String? scheduleId; // used when creating new events

  const EventFormScreen({super.key, this.eventId, this.scheduleId});

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _instructorController = TextEditingController();
  final _notesController = TextEditingController();

  int _dayOfWeek = 1;
  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);
  String _category = 'class';
  int _colorIndex = 0;
  int? _customColor;
  String? _selectedScheduleId;
  bool _isLoading = false;
  String? _initialSnapshot;
  String get _snapshot => jsonEncode([
    _titleController.text,
    _locationController.text,
    _instructorController.text,
    _notesController.text,
    _dayOfWeek,
    _startTime.hour,
    _startTime.minute,
    _endTime.hour,
    _endTime.minute,
    _category,
    _colorIndex,
    _customColor,
    _selectedScheduleId,
  ]);
  bool get _hasChanges =>
      _initialSnapshot != null && _snapshot != _initialSnapshot;
  bool _isEditMode = false;
  ScheduleEntry? _existingEntry;
  String? _loadError;

  static const _categories = [
    'class',
    'internship',
    'ojt',
    'lecture',
    'lab',
    'tutorial',
    'seminar',
    'workshop',
    'meeting',
    'shift',
  ];

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.eventId != null;
    if (_isEditMode) {
      _loadExistingEvent();
    } else {
      _initialSnapshot = _snapshot;
    }
  }

  void _exitNow() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/schedule');
    }
  }

  Future<void> _requestClose() async {
    if (_isLoading) return;
    if (!_hasChanges || await confirmDiscardChanges(context)) {
      if (mounted && !_isLoading) _exitNow();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _instructorController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingEvent() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final entry = await ref
          .read(scheduleEntryDaoProvider)
          .getById(widget.eventId!);
      if (entry == null) throw const AppFailure('This class no longer exists.');
      if (mounted) {
        setState(() {
          _existingEntry = entry;
          _titleController.text = entry.title;
          _locationController.text = entry.location ?? '';
          _instructorController.text = entry.instructor ?? '';
          _notesController.text = entry.description ?? '';
          _dayOfWeek = entry.dayOfWeek;
          _startTime = TimeUtils.parseTime(entry.startTime);
          _endTime = TimeUtils.parseTime(entry.endTime);
          _category = entry.category;
          // Find color index
          final idx = AppColors.eventPalette.indexWhere(
            (c) => c.toARGB32() == entry.color,
          );
          _colorIndex = idx >= 0 ? idx : 0;
          _customColor = idx < 0 ? entry.color : null;
          _initialSnapshot = _snapshot;
        });
      }
    } catch (error, stack) {
      AppErrors.log('Load class for editing', error, stack);
      if (mounted)
        setState(
          () => _loadError = AppErrors.message(
            error,
            fallback: 'Could not load this class. Try again.',
          ),
        );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Class')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_loadError!),
              TextButton(
                onPressed: _loadExistingEvent,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final use24h = ref.watch(use24hProvider);
    final activeSchedules =
        ref.watch(activeSchedulesProvider).valueOrNull ?? <Schedule>[];

    return UnsavedChangesGuard(
      hasChanges: _hasChanges,
      busy: _isLoading,
      onExit: _exitNow,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _isEditMode ? 'Edit class' : 'Add class',
            style: AppTypography.screenTitle(color: textColor),
          ),
          iconTheme: IconThemeData(color: textColor),
          leading: IconButton(
            icon: Icon(Icons.close_rounded, color: textColor),
            onPressed: _isLoading ? null : _requestClose,
          ),
          actions: [
            TextButton(
              onPressed: _isLoading ? null : _save,
              child: Text(
                _isEditMode ? 'Save' : 'Create',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        body: AbsorbPointer(
          absorbing: _isLoading,
          child: Form(
            key: _formKey,
            onChanged: () {
              if (!_isLoading) setState(() {});
            },
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenPaddingH),
              children: [
                // Class Name
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Class Name',
                    hintText: 'e.g., Database Systems',
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Title is required'
                      : null,
                ),

                const SizedBox(height: AppSpacing.lg),

                // Day of week
                Text(
                  'Day',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: mutedColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: List.generate(7, (i) {
                    final day = i + 1;
                    final isSelected = _dayOfWeek == day;
                    final primary = isDark
                        ? AppColors.primaryDark
                        : AppColors.primary;

                    return ChoiceChip(
                      label: Text(TimeUtils.dayNameShort(day)),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) setState(() => _dayOfWeek = day);
                      },
                      selectedColor: primary,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : textColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    );
                  }),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Time pickers
                Row(
                  children: [
                    Expanded(
                      child: _TimePicker(
                        label: 'Start Time',
                        time: _startTime,
                        use24h: use24h,
                        onChanged: _updateStartTime,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: _TimePicker(
                        label: 'End Time',
                        time: _endTime,
                        use24h: use24h,
                        onChanged: (t) => setState(() => _endTime = t),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Text(
                      'Quick duration: ',
                      style: TextStyle(fontSize: 12, color: mutedColor),
                    ),
                    const SizedBox(width: 4),
                    ...[1.0, 1.5, 2.0, 3.0].map((h) {
                      final label = h == 1.0
                          ? '1h'
                          : (h == 1.5 ? '1.5h' : '${h.toInt()}h');
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: InkWell(
                          onTap: () => _applyDurationPreset(h),
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.surfaceDark
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.borderDark
                                    : AppColors.border,
                              ),
                            ),
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: textColor,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),

                const SizedBox(height: AppSpacing.lg),

                // Room
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Room',
                    hintText: 'e.g., Room 301, Lab 2',
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Teacher
                TextFormField(
                  controller: _instructorController,
                  decoration: const InputDecoration(
                    labelText: 'Teacher',
                    hintText: 'e.g., Dr. Smith',
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                ExpansionTile(
                  key: ValueKey('more_options_${_existingEntry?.id ?? 'new'}'),
                  initiallyExpanded:
                      _isEditMode &&
                      ((_existingEntry?.description?.trim().isNotEmpty ??
                              false) ||
                          (_existingEntry != null &&
                              _existingEntry!.category != 'class')),
                  title: const Text(
                    'More options (color, type, notes)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  tilePadding: EdgeInsets.zero,
                  maintainState: true,
                  children: [
                    if (!_isEditMode &&
                        widget.scheduleId == null &&
                        activeSchedules.length > 1) ...[
                      DropdownButtonFormField<String>(
                        initialValue:
                            activeSchedules.any(
                              (s) => s.id == _selectedScheduleId,
                            )
                            ? _selectedScheduleId
                            : activeSchedules.first.id,
                        decoration: const InputDecoration(labelText: 'Schedule'),
                        items: activeSchedules
                            .map(
                              (s) => DropdownMenuItem(
                                value: s.id,
                                child: Text(s.title),
                              ),
                            )
                            .toList(),
                        onChanged: _isLoading
                            ? null
                            : (id) => setState(() => _selectedScheduleId = id),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],

                    // Category
                    Text(
                      'Category',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: _categories.map((cat) {
                        final isSelected = _category == cat;
                        final primary = isDark
                            ? AppColors.primaryDark
                            : AppColors.primary;

                        return ChoiceChip(
                          avatar: Icon(
                            _getCategoryIcon(cat),
                            size: 16,
                            color: isSelected ? Colors.white : textColor,
                          ),
                          label: Text(_formatCategoryLabel(cat)),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) setState(() => _category = cat);
                          },
                          selectedColor: primary,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : textColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Color
                    Text(
                      'Color',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: List.generate(AppColors.eventPalette.length, (
                        i,
                      ) {
                        final color = AppColors.eventPalette[i];
                        final isSelected =
                            _customColor == null && _colorIndex == i;

                        return GestureDetector(
                          onTap: () => setState(() {
                            _colorIndex = i;
                            _customColor = null;
                          }),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? (isDark
                                          ? Colors.white
                                          : AppColors.darkOutline)
                                    : (isDark
                                          ? AppColors.darkOutlineSoft
                                          : AppColors.darkOutline),
                                width: isSelected ? 2.5 : 1.5,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: isDark
                                            ? AppColors.warmCream
                                            : AppColors.darkOutline,
                                        offset: const Offset(2.5, 2.5),
                                        blurRadius: 0,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  )
                                : null,
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Notes
                    TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notes',
                        hintText: 'Additional notes...',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                    ),

                    const SizedBox(height: AppSpacing.xxxl),
                  ],
                ),

                // Validation hint
                if (_endTimeBeforeStart())
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: Text(
                      'End time must be after start time',
                      style: TextStyle(
                        color: isDark ? AppColors.dangerDark : AppColors.danger,
                        fontSize: 13,
                      ),
                    ),
                  ),

                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _updateStartTime(TimeOfDay newStart) {
    setState(() {
      _startTime = newStart;
      final startMin = newStart.hour * 60 + newStart.minute;
      final endMin = _endTime.hour * 60 + _endTime.minute;
      if (endMin <= startMin) {
        final newEndMin = (startMin + 60) % (24 * 60);
        _endTime = TimeOfDay(hour: newEndMin ~/ 60, minute: newEndMin % 60);
      }
    });
  }

  void _applyDurationPreset(double hours) {
    setState(() {
      final startMin = _startTime.hour * 60 + _startTime.minute;
      final newEndMin = (startMin + (hours * 60).round()) % (24 * 60);
      _endTime = TimeOfDay(hour: newEndMin ~/ 60, minute: newEndMin % 60);
    });
  }

  IconData _getCategoryIcon(String cat) {
    switch (cat.toLowerCase()) {
      case 'class':
        return Icons.school_rounded;
      case 'internship':
        return Icons.business_center_rounded;
      case 'ojt':
        return Icons.work_rounded;
      case 'lecture':
        return Icons.menu_book_rounded;
      case 'lab':
        return Icons.science_rounded;
      case 'tutorial':
        return Icons.edit_note_rounded;
      case 'seminar':
        return Icons.auto_stories_rounded;
      case 'workshop':
        return Icons.build_rounded;
      case 'meeting':
        return Icons.groups_rounded;
      case 'shift':
        return Icons.timer_rounded;
      default:
        return Icons.event_note_rounded;
    }
  }

  String _formatCategoryLabel(String cat) {
    switch (cat.toLowerCase()) {
      case 'class':
        return 'Class';
      case 'internship':
        return 'Internship';
      case 'ojt':
        return 'OJT Shift';
      case 'lecture':
        return 'Lecture';
      case 'lab':
        return 'Lab';
      case 'tutorial':
        return 'Tutorial';
      case 'seminar':
        return 'Seminar';
      case 'workshop':
        return 'Workshop';
      case 'meeting':
        return 'Meeting';
      case 'shift':
        return 'Work Shift';
      default:
        return _capitalize(cat);
    }
  }

  bool _endTimeBeforeStart() {
    final startMinutes = _startTime.hour * 60 + _startTime.minute;
    final endMinutes = _endTime.hour * 60 + _endTime.minute;
    return endMinutes <= startMinutes;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_endTimeBeforeStart()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after start time')),
      );
      return;
    }

    if (_isLoading || (_isEditMode && _existingEntry == null)) return;
    setState(() => _isLoading = true);

    try {
      final entryDao = ref.read(scheduleEntryDaoProvider);
      final startTimeStr = TimeUtils.formatTimeOfDay(_startTime);
      final endTimeStr = TimeUtils.formatTimeOfDay(_endTime);
      final colorValue =
          _customColor ?? AppColors.eventPalette[_colorIndex].toARGB32();

      if (_isEditMode && _existingEntry != null) {
        await entryDao.updateEntry(
          ScheduleEntriesCompanion(
            id: Value(widget.eventId!),
            scheduleId: Value(_existingEntry!.scheduleId),
            title: Value(_titleController.text.trim()),
            description: Value(
              _notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim(),
            ),
            dayOfWeek: Value(_dayOfWeek),
            startTime: Value(startTimeStr),
            endTime: Value(endTimeStr),
            location: Value(
              _locationController.text.trim().isEmpty
                  ? null
                  : _locationController.text.trim(),
            ),
            instructor: Value(
              _instructorController.text.trim().isEmpty
                  ? null
                  : _instructorController.text.trim(),
            ),
            category: Value(_category),
            color: Value(colorValue),
            updatedAt: Value(DateTime.now()),
          ),
        );
      } else {
        // Determine schedule ID
        String scheduleId = widget.scheduleId ?? _selectedScheduleId ?? '';
        if (scheduleId.isEmpty) {
          // Get or create a default schedule
          final scheduleDao = ref.read(scheduleDaoProvider);
          final schedules = await scheduleDao.watchActive().first;
          if (schedules.isNotEmpty) {
            scheduleId = schedules.first.id;
          } else {
            // Create default schedule
            scheduleId = const Uuid().v4();
            await scheduleDao.insertSchedule(
              SchedulesCompanion(
                id: Value(scheduleId),
                title: const Value('My Schedule'),
                createdAt: Value(DateTime.now()),
                updatedAt: Value(DateTime.now()),
              ),
            );
          }
        }

        await entryDao.insertEntry(
          ScheduleEntriesCompanion(
            id: Value(const Uuid().v4()),
            scheduleId: Value(scheduleId),
            title: Value(_titleController.text.trim()),
            description: Value(
              _notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim(),
            ),
            dayOfWeek: Value(_dayOfWeek),
            startTime: Value(startTimeStr),
            endTime: Value(endTimeStr),
            location: Value(
              _locationController.text.trim().isEmpty
                  ? null
                  : _locationController.text.trim(),
            ),
            instructor: Value(
              _instructorController.text.trim().isEmpty
                  ? null
                  : _instructorController.text.trim(),
            ),
            category: Value(_category),
            color: Value(colorValue),
            createdAt: Value(DateTime.now()),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
          _initialSnapshot = _snapshot;
        });
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/schedule');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppErrors.message(
                e,
                fallback: 'Could not save this class. Try again.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}

class _TimePicker extends StatelessWidget {
  final String label;
  final TimeOfDay time;
  final bool use24h;
  final ValueChanged<TimeOfDay> onChanged;

  const _TimePicker({
    required this.label,
    required this.time,
    required this.use24h,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.background;
    final borderColor = isDark ? AppColors.borderDark : AppColors.border;

    final displayTime = use24h
        ? '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}'
        : TimeUtils.formatTimeDisplay(
            TimeUtils.formatTimeOfDay(time),
            use24h: false,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: mutedColor,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        GestureDetector(
          onTap: () async {
            await AppErrors.run(context, 'select date or time', () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: time,
                builder: (context, child) {
                  return MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(alwaysUse24HourFormat: use24h),
                    child: child!,
                  );
                },
              );
              if (picked != null) onChanged(picked);
            });
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time_rounded, size: 18, color: mutedColor),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  displayTime,
                  style: TextStyle(fontSize: 15, color: textColor),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
