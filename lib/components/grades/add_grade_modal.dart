import 'dart:convert';
import 'package:isked/components/unsaved_changes_guard.dart';
import 'package:isked/core/theme/app_typography.dart';
import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as drift;
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/schedule_providers.dart';
import 'package:isked/providers/preferences_provider.dart';

/// Modal dialog / sheet to add or edit a course grade.
class AddGradeModal extends ConsumerStatefulWidget {
  final Grade? existingGrade;

  const AddGradeModal({super.key, this.existingGrade});

  static Future<void> show(BuildContext context, {Grade? existingGrade}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => AddGradeModal(existingGrade: existingGrade),
    );
  }

  @override
  ConsumerState<AddGradeModal> createState() => _AddGradeModalState();
}

class _AddGradeModalState extends ConsumerState<AddGradeModal> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _codeController = TextEditingController();
  final _gradeController = TextEditingController();
  final _unitsController = TextEditingController(text: '3.0');
  final _termController = TextEditingController();

  bool _isSaving = false;
  late String _initialSnapshot;
  String get _snapshot => jsonEncode([
    _titleController.text,
    _codeController.text,
    _gradeController.text,
    _unitsController.text,
    _termController.text,
    _isPassed,
    _selectedScheduleId,
  ]);
  bool get _hasChanges => _snapshot != _initialSnapshot;
  bool _isPassed = true;
  String? _selectedScheduleId;

  @override
  void initState() {
    super.initState();
    if (widget.existingGrade != null) {
      final g = widget.existingGrade!;
      _titleController.text = g.subjectTitle;
      _codeController.text = g.courseCode ?? '';
      _gradeController.text = g.grade.toString();
      _unitsController.text = g.units.toString();
      _termController.text = g.term ?? '';
      _isPassed = g.isPassed;
      _selectedScheduleId = g.scheduleId;
    }
    _initialSnapshot = _snapshot;
  }

  Future<void> _requestClose() async {
    if (_isSaving) return;
    if (!_hasChanges || await confirmDiscardChanges(context)) {
      if (mounted && !_isSaving) Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _codeController.dispose();
    _gradeController.dispose();
    _unitsController.dispose();
    _termController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final bgColor = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;
    final activeEntries = ref.watch(allActiveEntriesProvider).valueOrNull ?? [];
    final scale = ref.watch(gpaScaleTypeProvider);

    return UnsavedChangesGuard(
      hasChanges: _hasChanges,
      busy: _isSaving,
      onExit: () => Navigator.pop(context),
      child: AbsorbPointer(
        absorbing: _isSaving,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border.all(color: outlineColor, width: 2.5),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  onChanged: () {
                    if (!_isSaving) setState(() {});
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: mutedColor.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.existingGrade != null
                                  ? 'Edit grade'
                                  : 'Add grade',
                              style: AppTypography.screenTitle(
                                color: textColor,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Close',
                            onPressed: _isSaving ? null : _requestClose,
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        scale == 'philippine'
                            ? 'Scale: 1.0 (Highest) to 5.0 (Lowest)'
                            : (scale == 'us'
                                  ? 'Scale: 4.0 (Highest) to 0.0'
                                  : 'Scale: 0% to 100%'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.coralOrange,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Subject Title Quick-select suggestions if any
                      if (activeEntries.isNotEmpty &&
                          widget.existingGrade == null) ...[
                        Text(
                          'Quick pick from your schedule:',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: mutedColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: activeEntries
                                .map((e) => e.title)
                                .toSet()
                                .take(5)
                                .map((title) {
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: ActionChip(
                                      label: Text(
                                        title,
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                      backgroundColor: isDark
                                          ? AppColors.deepNavy
                                          : Colors.white,
                                      side: BorderSide(color: outlineColor),
                                      onPressed: () {
                                        setState(() {
                                          _titleController.text = title;
                                        });
                                      },
                                    ),
                                  );
                                })
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Subject Name Field
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: 'Subject Name *',
                          hintText: 'e.g. Data Structures & Algorithms',
                          prefixIcon: const Icon(Icons.menu_book_rounded),
                          filled: true,
                          fillColor: isDark ? AppColors.deepNavy : Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: outlineColor,
                              width: 2,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: outlineColor,
                              width: 2,
                            ),
                          ),
                        ),
                        validator: (val) => val == null || val.trim().isEmpty
                            ? 'Please enter subject name'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      // Row: Course Code & Term
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _codeController,
                              decoration: InputDecoration(
                                labelText: 'Course Code',
                                hintText: 'e.g. CS 201',
                                filled: true,
                                fillColor: isDark
                                    ? AppColors.deepNavy
                                    : Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: outlineColor,
                                    width: 2,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: outlineColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _termController,
                              decoration: InputDecoration(
                                labelText: 'Semester / Term',
                                hintText: 'e.g. 1st Sem 2026',
                                filled: true,
                                fillColor: isDark
                                    ? AppColors.deepNavy
                                    : Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: outlineColor,
                                    width: 2,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: outlineColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Row: Grade & Units
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _gradeController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                labelText: 'Grade Received *',
                                hintText: scale == 'philippine'
                                    ? '1.25'
                                    : (scale == 'us' ? '3.8' : '92.5'),
                                prefixIcon: const Icon(Icons.grade_rounded),
                                filled: true,
                                fillColor: isDark
                                    ? AppColors.deepNavy
                                    : Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: outlineColor,
                                    width: 2,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: outlineColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Enter grade';
                                }
                                final parsed = double.tryParse(val.trim());
                                if (parsed == null || !parsed.isFinite)
                                  return 'Enter a finite grade';
                                final scale = ref.read(gpaScaleTypeProvider);
                                final min =
                                    scale == 'us' || scale == 'percentage'
                                    ? 0.0
                                    : 1.0;
                                final max = scale == 'us'
                                    ? 4.0
                                    : scale == 'percentage'
                                    ? 100.0
                                    : 5.0;
                                if (parsed < min || parsed > max)
                                  return 'Grade must be $min–$max';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _unitsController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                labelText: 'Units *',
                                hintText: '3.0',
                                prefixIcon: const Icon(Icons.calculate_rounded),
                                filled: true,
                                fillColor: isDark
                                    ? AppColors.deepNavy
                                    : Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: outlineColor,
                                    width: 2,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: outlineColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Enter units';
                                }
                                final parsed = double.tryParse(val.trim());
                                if (parsed == null ||
                                    !parsed.isFinite ||
                                    parsed <= 0) {
                                  return 'Invalid units';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Passed Switch Tile
                      SwitchListTile(
                        title: Text(
                          'Passed Subject',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        subtitle: Text(
                          _isPassed
                              ? 'Units count towards GPA completion'
                              : 'Marked as failed / incomplete',
                          style: TextStyle(fontSize: 12, color: mutedColor),
                        ),
                        value: _isPassed,
                        activeThumbColor: AppColors.tealMint,
                        onChanged: (val) => setState(() => _isPassed = val),
                        contentPadding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 18),

                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveGrade,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.coralOrange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: outlineColor, width: 2),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            widget.existingGrade != null
                                ? 'Update Grade'
                                : 'Save Grade',
                            style: GoogleFonts.fredoka(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveGrade() async {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    try {
      final saved = await AppErrors.run(context, 'save grade', () async {
        final dao = ref.read(gradeDaoProvider);
        final id = widget.existingGrade?.id ?? const Uuid().v4();
        final gradeVal = double.parse(_gradeController.text.trim());
        final unitsVal = double.parse(_unitsController.text.trim());

        if (widget.existingGrade != null) {
          await dao.updateGrade(
            GradesCompanion(
              id: drift.Value(id),
              scheduleId: drift.Value(_selectedScheduleId),
              subjectTitle: drift.Value(_titleController.text.trim()),
              courseCode: drift.Value(
                _codeController.text.trim().isEmpty
                    ? null
                    : _codeController.text.trim(),
              ),
              grade: drift.Value(gradeVal),
              units: drift.Value(unitsVal),
              term: drift.Value(
                _termController.text.trim().isEmpty
                    ? null
                    : _termController.text.trim(),
              ),
              isPassed: drift.Value(_isPassed),
              updatedAt: drift.Value(DateTime.now()),
            ),
          );
        } else {
          await dao.insertGrade(
            GradesCompanion(
              id: drift.Value(id),
              scheduleId: drift.Value(_selectedScheduleId),
              subjectTitle: drift.Value(_titleController.text.trim()),
              courseCode: drift.Value(
                _codeController.text.trim().isEmpty
                    ? null
                    : _codeController.text.trim(),
              ),
              grade: drift.Value(gradeVal),
              units: drift.Value(unitsVal),
              term: drift.Value(
                _termController.text.trim().isEmpty
                    ? null
                    : _termController.text.trim(),
              ),
              isPassed: drift.Value(_isPassed),
              createdAt: drift.Value(DateTime.now()),
              updatedAt: drift.Value(DateTime.now()),
            ),
          );
        }
      });
      if (saved && mounted) {
        _initialSnapshot = _snapshot;
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
