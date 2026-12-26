import 'dart:convert';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/ojt_engine.dart';
import 'package:isked/domain/engine/shift_pattern_engine.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/engine_providers.dart';
import 'package:isked/providers/schedule_providers.dart';

/// Opens the Option 3 3-step guided schedule setup sheet (Academic vs OJT).
Future<String?> showScheduleSetupSheet(
  BuildContext context, {
  String initialType = 'class',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ScheduleSetupSheet(initialType: initialType),
  );
}

class _ScheduleSetupSheet extends ConsumerStatefulWidget {
  final String initialType;

  const _ScheduleSetupSheet({required this.initialType});

  @override
  ConsumerState<_ScheduleSetupSheet> createState() =>
      _ScheduleSetupSheetState();
}

class _ScheduleSetupSheetState extends ConsumerState<_ScheduleSetupSheet> {
  static const _weekdays = [
    (1, 'Mon'),
    (2, 'Tue'),
    (3, 'Wed'),
    (4, 'Thu'),
    (5, 'Fri'),
    (6, 'Sat'),
    (7, 'Sun'),
  ];

  late int _step;
  late String _scheduleType;

  final _titleController = TextEditingController();
  final _termController = TextEditingController();
  final _yearController = TextEditingController();

  final _companyController = TextEditingController();
  final _roleController = TextEditingController();
  final _supervisorController = TextEditingController();
  final _requiredHoursController = TextEditingController(text: '486');
  final _offsetHoursController = TextEditingController(text: '0');
  final _breakMinutesController = TextEditingController(text: '60');

  late String _startDate;
  late String _endDate;
  String _dutyMode = 'fixed';
  final Set<int> _fixedDays = {1, 2, 3, 4, 5};
  String _startTime = '08:00';
  String _endTime = '17:00';
  String _rotationPresetKey = 'eightDayRotation';
  String? _errorText;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _scheduleType = widget.initialType == 'ojt' ? 'ojt' : 'class';
    _step = _scheduleType == 'ojt' ? 2 : 1;
    final today = ShiftPatternEngine.formatYmd(DateTime.now());
    _startDate = today;
    _endDate = ShiftPatternEngine.addDaysToYmd(today, 90);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _termController.dispose();
    _yearController.dispose();
    _companyController.dispose();
    _roleController.dispose();
    _supervisorController.dispose();
    _requiredHoursController.dispose();
    _offsetHoursController.dispose();
    _breakMinutesController.dispose();
    super.dispose();
  }

  int get _breakMinutes =>
      (int.tryParse(_breakMinutesController.text.trim()) ?? 60).clamp(0, 240);

  int get _netShiftMinutes =>
      OjtEngine.getShiftNetMinutes(_startTime, _endTime, _breakMinutes);

  bool _validateOjtStep2() {
    if (_companyController.text.trim().isEmpty) {
      setState(() => _errorText = 'Enter your OJT company or host site.');
      return false;
    }
    final req = double.tryParse(_requiredHoursController.text.trim());
    if (req == null || req <= 0) {
      setState(() => _errorText = 'Enter required OJT hours greater than 0.');
      return false;
    }
    final off = double.tryParse(_offsetHoursController.text.trim().isEmpty
        ? '0'
        : _offsetHoursController.text.trim());
    if (off == null || off < 0) {
      setState(() => _errorText = 'Already completed hours cannot be negative.');
      return false;
    }
    setState(() => _errorText = null);
    return true;
  }

  Future<void> _pickDate(bool isStart) async {
    final current = ShiftPatternEngine.parseYmdUtc(
          isStart ? _startDate : _endDate,
        ) ??
        DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(current.year, current.month, current.day),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        final formatted = ShiftPatternEngine.formatYmd(picked);
        if (isStart) {
          _startDate = formatted;
        } else {
          _endDate = formatted;
        }
      });
    }
  }

  Future<void> _pickTime(bool isStart) async {
    final raw = isStart ? _startTime : _endTime;
    final parts = raw.split(':');
    final initial = TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      setState(() {
        if (isStart) {
          _startTime = '$hh:$mm';
        } else {
          _endTime = '$hh:$mm';
        }
      });
    }
  }

  Future<void> _submitClass() async {
    if (_titleController.text.trim().isEmpty) {
      setState(() => _errorText = 'Enter a schedule title.');
      return;
    }
    setState(() => _saving = true);
    try {
      final id = const Uuid().v4();
      await ref.read(scheduleDaoProvider).insertSchedule(
            SchedulesCompanion.insert(
              id: id,
              title: _titleController.text.trim(),
              term: drift.Value(
                _termController.text.trim().isEmpty
                    ? null
                    : _termController.text.trim(),
              ),
              academicYear: drift.Value(
                _yearController.text.trim().isEmpty
                    ? null
                    : _yearController.text.trim(),
              ),
              scheduleType: const drift.Value('class'),
              isActive: const drift.Value(true),
            ),
          );
      _invalidateProviders();
      if (mounted) Navigator.pop(context, id);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _submitOjt() async {
    if (!_validateOjtStep2()) {
      setState(() => _step = 2);
      return;
    }
    if (_dutyMode == 'fixed') {
      if (_fixedDays.isEmpty) {
        setState(() => _errorText = 'Select at least one duty day.');
        return;
      }
      if (_netShiftMinutes <= 0) {
        setState(
          () => _errorText =
              'Duty window must allow positive hours after break deduction.',
        );
        return;
      }
    } else if (_endDate.compareTo(_startDate) < 0) {
      setState(
        () => _errorText = 'Target end date must be on or after start date.',
      );
      return;
    }

    setState(() => _saving = true);
    try {
      const uuid = Uuid();
      final scheduleId = uuid.v4();
      final company = _companyController.text.trim();
      final role = _roleController.text.trim().isEmpty
          ? 'Intern'
          : _roleController.text.trim();
      final supervisor = _supervisorController.text.trim();
      final resolvedTitle = _titleController.text.trim().isNotEmpty
          ? _titleController.text.trim()
          : '$company · $role';
      final reqMins =
          (double.parse(_requiredHoursController.text.trim()) * 60).round();
      final offMins = ((double.tryParse(
                    _offsetHoursController.text.trim().isEmpty
                        ? '0'
                        : _offsetHoursController.text.trim(),
                  ) ??
                  0) *
              60)
          .round();

      String? patternId;
      ShiftPatternsCompanion? patternCompanion;
      final entries = <ScheduleEntriesCompanion>[];

      if (_dutyMode == 'rotating') {
        patternId = uuid.v4();
        final preset = ShiftPatternEngine.presets[_rotationPresetKey]!;
        patternCompanion = ShiftPatternsCompanion.insert(
          id: patternId,
          title: resolvedTitle,
          startDate: _startDate,
          endDate: _endDate,
          weekStartsSunday: drift.Value(preset.weekStartsSunday),
          legendJson: jsonEncode(
            preset.legend.map((e) => e.toJson()).toList(),
          ),
          patternJson: jsonEncode(preset.pattern),
          isActive: const drift.Value(true),
        );
      } else {
        final sortedDays = _fixedDays.toList()..sort();
        for (final dow in sortedDays) {
          entries.add(
            ScheduleEntriesCompanion.insert(
              id: uuid.v4(),
              scheduleId: scheduleId,
              title: role,
              dayOfWeek: dow,
              startTime: _startTime,
              endTime: _endTime,
              location: drift.Value(company),
              instructor: drift.Value(supervisor.isEmpty ? null : supervisor),
              category: const drift.Value('ojt'),
              color: drift.Value(AppColors.tealMint.toARGB32()),
            ),
          );
        }
      }

      final startDt = ShiftPatternEngine.parseYmdUtc(_startDate);
      final endDt = ShiftPatternEngine.parseYmdUtc(_endDate);

      await ref.read(scheduleDaoProvider).createOjtScheduleWithSetup(
            schedule: SchedulesCompanion.insert(
              id: scheduleId,
              title: resolvedTitle,
              startDate: drift.Value(startDt),
              endDate: drift.Value(endDt),
              isActive: const drift.Value(true),
              scheduleType: const drift.Value('ojt'),
              ojtCompany: drift.Value(company),
              ojtRole: drift.Value(role),
              ojtSupervisor:
                  drift.Value(supervisor.isEmpty ? null : supervisor),
              ojtRequiredMinutes: drift.Value(reqMins),
              ojtCompletedOffsetMinutes: drift.Value(offMins),
              ojtBreakMinutes: drift.Value(_breakMinutes),
              ojtDutyMode: drift.Value(_dutyMode),
              ojtShiftPatternId: drift.Value(patternId),
            ),
            entries: entries,
            shiftPattern: patternCompanion,
          );

      _invalidateProviders();
      if (mounted) Navigator.pop(context, scheduleId);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _invalidateProviders() {
    ref.invalidate(allSchedulesProvider);
    ref.invalidate(activeSchedulesProvider);
    ref.invalidate(allActiveEntriesProvider);
    ref.invalidate(allShiftPatternsProvider);
    ref.invalidate(activeShiftPatternsProvider);
    ref.invalidate(isOjtModeProvider);
    ref.invalidate(scheduleStateProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    final stepsMeta = _scheduleType == 'ojt'
        ? const [
            (1, '1. Type'),
            (2, '2. Site & Hours'),
            (3, '3. Work Days & Hours'),
          ]
        : const [(1, '1. Type'), (2, '2. Term Details')];

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'New Schedule Setup',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // 3-Step Guided Setup Rail
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: stepsMeta.map((item) {
                final num = item.$1;
                final active = _step == num;
                return ChoiceChip(
                  label: Text(item.$2),
                  selected: active,
                  selectedColor: _scheduleType == 'ojt'
                      ? AppColors.tealMint
                      : AppColors.coralOrange,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: active
                        ? (_scheduleType == 'ojt'
                            ? AppColors.darkOutline
                            : Colors.white)
                        : textColor,
                  ),
                  onSelected: (_) {
                    if (num <= _step ||
                        (num == 3 &&
                            _scheduleType == 'ojt' &&
                            _validateOjtStep2())) {
                      setState(() {
                        _step = num;
                        _errorText = null;
                      });
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            if (_step == 1) ...[
              Text(
                'Choose how this schedule runs. Only one mode is active at a time.',
                style: TextStyle(fontSize: 13, color: mutedColor),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _TypeCard(
                      selected: _scheduleType == 'class',
                      accent: AppColors.coralOrange,
                      icon: Icons.school_rounded,
                      title: 'Academic / Class',
                      subtitle: 'Courses, rooms & GWA/GPA',
                      onTap: () => setState(() {
                        _scheduleType = 'class';
                        _step = 2;
                        _errorText = null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TypeCard(
                      selected: _scheduleType == 'ojt',
                      accent: AppColors.tealMint,
                      icon: Icons.work_rounded,
                      title: 'OJT / Internship',
                      subtitle: 'Hours ring, punch & shifts',
                      onTap: () => setState(() {
                        _scheduleType = 'ojt';
                        _step = 2;
                        _errorText = null;
                      }),
                    ),
                  ),
                ],
              ),
            ] else if (_step == 2 && _scheduleType == 'class') ...[
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Schedule Title *',
                  hintText: 'e.g. 2nd Semester 2026-2027',
                ),
                autofocus: true,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _termController,
                      decoration: const InputDecoration(
                        labelText: 'Term (optional)',
                        hintText: '2nd Semester',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _yearController,
                      decoration: const InputDecoration(
                        labelText: 'Academic Year',
                        hintText: '2026-2027',
                      ),
                    ),
                  ),
                ],
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 12),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => setState(() => _step = 1),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Change Type'),
                  ),
                  FilledButton(
                    onPressed: _saving ? null : _submitClass,
                    child: const Text('Create Class Schedule'),
                  ),
                ],
              ),
            ] else if (_step == 2 && _scheduleType == 'ojt') ...[
              TextField(
                controller: _companyController,
                decoration: const InputDecoration(
                  labelText: 'Company / Host Site *',
                  hintText: 'e.g. Acme Engineering Corp',
                ),
                autofocus: true,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _roleController,
                      decoration: const InputDecoration(
                        labelText: 'Role / Position',
                        hintText: 'e.g. Backend Intern',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _supervisorController,
                      decoration: const InputDecoration(
                        labelText: 'Supervisor (opt.)',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Required OJT Hours',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: mutedColor,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: OjtEngine.hourPresets.map((hrs) {
                  final active =
                      double.tryParse(_requiredHoursController.text.trim()) ==
                          hrs.toDouble();
                  return ChoiceChip(
                    label: Text('${hrs}h'),
                    selected: active,
                    selectedColor: AppColors.tealMint,
                    onSelected: (_) => setState(
                      () => _requiredHoursController.text = hrs.toString(),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _requiredHoursController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Required Hours',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _offsetHoursController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Hours Already Done',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _breakMinutesController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Lunch / Break Time (minutes)',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(true),
                      icon: const Icon(Icons.date_range_rounded, size: 16),
                      label: Text('Start: $_startDate'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(false),
                      icon: const Icon(Icons.event_available_rounded, size: 16),
                      label: Text('End: $_endDate'),
                    ),
                  ),
                ],
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 12),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => setState(() => _step = 1),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Change Type'),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.tealMint,
                      foregroundColor: AppColors.darkOutline,
                    ),
                    onPressed: () {
                      if (_validateOjtStep2()) setState(() => _step = 3);
                    },
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text('Next: Work Days & Hours'),
                  ),
                ],
              ),
            ] else if (_step == 3 && _scheduleType == 'ojt') ...[
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'fixed',
                    label: Text('Same Days Every Week'),
                    icon: Icon(Icons.view_week_rounded),
                  ),
                  ButtonSegment(
                    value: 'rotating',
                    label: Text('Rotating Shifts'),
                    icon: Icon(Icons.repeat_rounded),
                  ),
                ],
                selected: {_dutyMode},
                onSelectionChanged: (sel) =>
                    setState(() => _dutyMode = sel.first),
              ),
              const SizedBox(height: 14),
              if (_dutyMode == 'fixed') ...[
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _weekdays.map((wd) {
                    final active = _fixedDays.contains(wd.$1);
                    return FilterChip(
                      label: Text(wd.$2),
                      selected: active,
                      selectedColor: AppColors.tealMint,
                      onSelected: (v) {
                        setState(() {
                          if (v) {
                            _fixedDays.add(wd.$1);
                          } else {
                            _fixedDays.remove(wd.$1);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickTime(true),
                        icon: const Icon(Icons.login_rounded, size: 16),
                        label: Text('In: $_startTime'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickTime(false),
                        icon: const Icon(Icons.logout_rounded, size: 16),
                        label: Text('Out: $_endTime'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Net ${OjtEngine.formatMinutesAsHours(_netShiftMinutes)} / day · '
                  '${OjtEngine.formatMinutesAsHours(_netShiftMinutes * _fixedDays.length)} / wk after ${_breakMinutes}m break',
                  style: TextStyle(fontSize: 12, color: mutedColor),
                ),
              ] else ...[
                ...ShiftPatternEngine.presets.entries.map((entry) {
                  final selected = _rotationPresetKey == entry.key;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: selected
                              ? AppColors.tealMint
                              : AppColors.darkOutlineSoft,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      tileColor: selected
                          ? AppColors.tealMint.withValues(alpha: 0.14)
                          : null,
                      title: Text(
                        entry.value.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(entry.value.pattern.join(' · ')),
                      onTap: () =>
                          setState(() => _rotationPresetKey = entry.key),
                    ),
                  );
                }),
              ],
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 12),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => setState(() => _step = 2),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Back'),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.tealMint,
                      foregroundColor: AppColors.darkOutline,
                    ),
                    onPressed: _saving ? null : _submitOjt,
                    child: const Text('Activate OJT Mode'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  final bool selected;
  final Color accent;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _TypeCard({
    required this.selected,
    required this.accent,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.16) : null,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? accent : AppColors.darkOutline,
            width: selected ? 2 : 1.2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accent, size: 28),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
