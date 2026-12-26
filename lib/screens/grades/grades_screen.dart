import 'package:isked/components/error_state.dart';
import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' as drift;
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/gpa_calculator.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/grade_provider.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'package:isked/components/grades/add_grade_modal.dart';
import 'package:isked/components/grades/gpa_progression_chart.dart';
import 'package:isked/components/neo_brutalist/neo_coach_mark.dart';
import 'package:isked/services/onboarding_service.dart';

/// Full-screen Neo-Brutalist Grade Tracker & GPA Calculator.
class GradesScreen extends ConsumerStatefulWidget {
  const GradesScreen({super.key});

  @override
  ConsumerState<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends ConsumerState<GradesScreen> {
  // Quick target GPA calculator controllers
  double _targetGpa = 1.25;
  GpaScaleType? _targetScale;
  double _remainingUnits = 18.0;

  @override
  Widget build(BuildContext context) {
    final gradesAsync = ref.watch(allGradesProvider);
    final gpaSummary = ref.watch(cumulativeGpaProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final bgColor = isDark ? AppColors.deepNavy : AppColors.warmCream;
    final cardBg = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    if (gradesAsync.hasError)
      return Scaffold(
        appBar: AppBar(title: const Text('Grades & Honors')),
        body: AppErrorState(
          message: 'Could not load grades.',
          onRetry: () => ref.invalidate(allGradesProvider),
        ),
      );
    if (gradesAsync.isLoading && !gradesAsync.hasValue)
      return Scaffold(
        appBar: AppBar(title: const Text('Grades & Honors')),
        body: const Center(child: CircularProgressIndicator()),
      );
    final grades = gradesAsync.valueOrNull ?? [];
    final progressionTrend = ref.watch(gpaProgressionProvider);
    final termsList = ref.watch(termsListProvider);
    final selectedTermFilter = ref.watch(selectedTermFilterProvider);
    final filteredGrades = ref.watch(filteredGradesProvider);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Grades & Honors',
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        iconTheme: IconThemeData(color: textColor),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: textColor),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/settings');
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Change Scale',
            onPressed: () => _showScaleSelectorSheet(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddGradeModal.show(context),
        backgroundColor: AppColors.coralOrange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Add Grade',
          style: GoogleFonts.fredoka(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPaddingH,
          ),
          children: [
            const SizedBox(height: AppSpacing.sm),

            // Hero Cumulative GPA Card
            _buildGpaHeroCard(
              gpaSummary,
              isDark,
              textColor,
              mutedColor,
              outlineColor,
            ),

            const SizedBox(height: AppSpacing.lg),

            // Stats breakdown row (Total Units, Courses, Honors)
            _buildStatsRow(
              gpaSummary,
              isDark,
              textColor,
              mutedColor,
              outlineColor,
            ),

            // Multi-Year Cumulative GPA Progression Trend Chart
            if (progressionTrend.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xl),
              GpaProgressionChart(
                trendPoints: progressionTrend,
                scaleType: gpaSummary.scaleType,
                isDark: isDark,
              ),
            ],

            const SizedBox(height: AppSpacing.xl),

            // Contextual Hint: Grade Goal Calculator
            const NeoCoachMark(
              hintKey: OnboardingService.hintGpaSimulator,
              title: 'Grade Goal Calculator',
              message:
                  'See what grades you need in your remaining units to hit your goal.',
              badgeText: 'GOAL PLANNER',
              badgeIcon: Icons.psychology_rounded,
              accentColor: AppColors.lavenderPurple,
              arrowPosition: CoachMarkArrowPosition.bottom,
              arrowOffset: 30.0,
            ),
            const SizedBox(height: AppSpacing.xs),

            // Target GPA Planner Section
            _buildTargetGpaCard(
              gpaSummary,
              isDark,
              textColor,
              mutedColor,
              outlineColor,
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Header for Courses List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Courses & Grades (${grades.length})',
                  style: GoogleFonts.fredoka(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                if (grades.isNotEmpty)
                  Text(
                    'Swipe to delete',
                    style: TextStyle(fontSize: 12, color: mutedColor),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // Horizontal Term Filter Chips
            if (termsList.isNotEmpty) ...[
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildTermFilterChip(
                      label: 'All Terms (${grades.length})',
                      isSelected: selectedTermFilter == 'all',
                      onTap: () =>
                          ref.read(selectedTermFilterProvider.notifier).state =
                              'all',
                      isDark: isDark,
                      outlineColor: outlineColor,
                    ),
                    const SizedBox(width: 8),
                    ...termsList.map((t) {
                      final count = grades
                          .where((g) => g.term?.trim() == t)
                          .length;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildTermFilterChip(
                          label: '$t ($count)',
                          isSelected: selectedTermFilter == t,
                          onTap: () =>
                              ref
                                      .read(selectedTermFilterProvider.notifier)
                                      .state =
                                  t,
                          isDark: isDark,
                          outlineColor: outlineColor,
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ] else ...[
              const SizedBox(height: AppSpacing.sm),
            ],

            // Course Grades List
            if (grades.isEmpty)
              Container(
                padding: const EdgeInsets.all(AppSpacing.cardPadding),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(color: outlineColor, width: 2),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.school_outlined,
                      size: 48,
                      color: AppColors.coralOrange,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No course grades added yet',
                      style: GoogleFonts.fredoka(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Track your semester subjects and calculate your running GPA effortlessly.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: mutedColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => AddGradeModal.show(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add First Course Grade'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.coralOrange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else if (filteredGrades.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(
                    color: outlineColor.withValues(alpha: 0.4),
                  ),
                ),
                child: Center(
                  child: Text(
                    'No courses found for "$selectedTermFilter"',
                    style: TextStyle(color: mutedColor, fontSize: 13),
                  ),
                ),
              )
            else
              ...filteredGrades.map((grade) {
                return _buildGradeItemCard(
                  grade,
                  isDark,
                  textColor,
                  mutedColor,
                  outlineColor,
                );
              }),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildTermFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
    required Color outlineColor,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.tealMint : AppColors.darkOutline)
              : (isDark ? AppColors.deepNavySurface : AppColors.creamSurface),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? outlineColor
                : outlineColor.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: outlineColor, offset: const Offset(2, 2))]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.fredoka(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? (isDark ? AppColors.deepNavy : Colors.white)
                : (isDark ? AppColors.textMutedDark : AppColors.text),
          ),
        ),
      ),
    );
  }

  Widget _buildGpaHeroCard(
    GpaSummary summary,
    bool isDark,
    Color textColor,
    Color mutedColor,
    Color outlineColor,
  ) {
    final scale = ref.watch(gpaScaleTypeProvider);
    final scaleName = scale == 'philippine'
        ? '1.0 – 5.0 Scale'
        : (scale == 'us' ? '4.0 US Scale' : 'Percentage Scale');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: isDark ? AppColors.deepNavySurface : AppColors.creamSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: outlineColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: outlineColor,
            offset: const Offset(4.0, 4.0),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.coralOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.coralOrange, width: 1.5),
                ),
                child: Text(
                  'CUMULATIVE GPA',
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.coralOrange,
                  ),
                ),
              ),
              InkWell(
                onTap: () => _showScaleSelectorSheet(context),
                child: Row(
                  children: [
                    Text(
                      scaleName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.swap_horiz_rounded, size: 16, color: mutedColor),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            summary.gpa > 0 ? summary.gpa.toStringAsFixed(2) : '—',
            style: GoogleFonts.fredoka(
              fontSize: 54,
              fontWeight: FontWeight.w700,
              color: AppColors.coralOrange,
              letterSpacing: -1.0,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.tealMint.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.tealMint, width: 1.5),
            ),
            child: Text(
              summary.honorsStanding,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.tealMint : const Color(0xFF00755E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(
    GpaSummary summary,
    bool isDark,
    Color textColor,
    Color mutedColor,
    Color outlineColor,
  ) {
    final cardBg = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;

    return Row(
      children: [
        Expanded(
          child: _buildMiniStat(
            title: 'Earned Units',
            value: summary.totalUnits.toStringAsFixed(1),
            icon: Icons.check_circle_outline_rounded,
            color: AppColors.tealMint,
            cardBg: cardBg,
            textColor: textColor,
            mutedColor: mutedColor,
            outlineColor: outlineColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildMiniStat(
            title: 'Subjects',
            value: '${summary.passedSubjects} / ${summary.totalSubjects}',
            icon: Icons.menu_book_rounded,
            color: AppColors.softBlue,
            cardBg: cardBg,
            textColor: textColor,
            mutedColor: mutedColor,
            outlineColor: outlineColor,
          ),
        ),
      ],
    );
  }

  Widget _buildMiniStat({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color cardBg,
    required Color textColor,
    required Color mutedColor,
    required Color outlineColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: outlineColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: outlineColor,
            offset: const Offset(2.5, 2.5),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    color: mutedColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.fredoka(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetGpaCard(
    GpaSummary summary,
    bool isDark,
    Color textColor,
    Color mutedColor,
    Color outlineColor,
  ) {
    final cardBg = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final scaleStr = ref.watch(gpaScaleTypeProvider);

    final GpaScaleType scaleType;
    switch (scaleStr) {
      case 'us':
        scaleType = GpaScaleType.us4Point;
        break;
      case 'percentage':
        scaleType = GpaScaleType.percentage;
        break;
      case 'philippine':
      default:
        scaleType = GpaScaleType.philippine5Point;
        break;
    }

    if (_targetScale != scaleType) {
      _targetScale = scaleType;
      _targetGpa = switch (scaleType) {
        GpaScaleType.philippine5Point => 1.25,
        GpaScaleType.us4Point => 3.5,
        GpaScaleType.percentage => 90.0,
      };
    }

    final whatIfResult = GpaCalculator.calculateWhatIf(
      currentSummary: summary,
      targetGpa: _targetGpa,
      remainingUnits: _remainingUnits,
      scaleType: scaleType,
    );

    // Honors presets according to scale
    final List<({String label, double gpa})> presets;
    switch (scaleType) {
      case GpaScaleType.philippine5Point:
        presets = const [
          (label: 'Summa (1.20)', gpa: 1.20),
          (label: 'Magna (1.45)', gpa: 1.45),
          (label: 'Cum Laude (1.75)', gpa: 1.75),
          (label: 'Dean\'s List (2.00)', gpa: 2.00),
          (label: 'Good Standing (2.50)', gpa: 2.50),
        ];
        break;
      case GpaScaleType.us4Point:
        presets = const [
          (label: 'Summa (3.90)', gpa: 3.90),
          (label: 'Magna (3.70)', gpa: 3.70),
          (label: 'Cum Laude (3.50)', gpa: 3.50),
          (label: 'Dean\'s List (3.00)', gpa: 3.00),
        ];
        break;
      case GpaScaleType.percentage:
        presets = const [
          (label: 'Highest (96%)', gpa: 96.0),
          (label: 'High (92%)', gpa: 92.0),
          (label: 'Honors (88%)', gpa: 88.0),
          (label: 'Pass (75%)', gpa: 75.0),
        ];
        break;
    }

    Color badgeBg;
    Color badgeBorder;
    IconData badgeIcon;
    switch (whatIfResult.feasibility) {
      case WhatIfFeasibility.alreadySecured:
        badgeBg = AppColors.tealMint.withValues(alpha: 0.15);
        badgeBorder = AppColors.tealMint;
        badgeIcon = Icons.verified_rounded;
        break;
      case WhatIfFeasibility.achievable:
        badgeBg = AppColors.softBlue.withValues(alpha: 0.12);
        badgeBorder = AppColors.softBlue;
        badgeIcon = Icons.track_changes_rounded;
        break;
      case WhatIfFeasibility.impossible:
        badgeBg = AppColors.coralOrange.withValues(alpha: 0.15);
        badgeBorder = AppColors.coralOrange;
        badgeIcon = Icons.warning_amber_rounded;
        break;
      case WhatIfFeasibility.unrealistic:
        badgeBg = AppColors.brightYellow.withValues(alpha: 0.15);
        badgeBorder = AppColors.brightYellow;
        badgeIcon = Icons.info_outline_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: outlineColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: outlineColor,
            offset: const Offset(3.0, 3.0),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.psychology_rounded,
                    color: AppColors.coralOrange,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Grade Goal Calculator',
                    style: GoogleFonts.fredoka(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.coralOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.coralOrange, width: 1),
                ),
                child: Text(
                  'WHAT-IF',
                  style: GoogleFonts.fredoka(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.coralOrange,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'See what grades you need in your remaining units to hit your goal.',
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: mutedColor),
          ),
          const SizedBox(height: 14),

          // Honors Presets Quick Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: presets.map((preset) {
                final isSelected = (_targetGpa - preset.gpa).abs() < 0.01;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(
                      preset.label,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected ? Colors.white : textColor,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.coralOrange,
                    backgroundColor: isDark
                        ? AppColors.deepNavy
                        : AppColors.warmCream,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.coralOrange
                            : outlineColor,
                        width: 1.5,
                      ),
                    ),
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _targetGpa = preset.gpa),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Target Slider
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Target: ${_targetGpa.toStringAsFixed(2)} (${whatIfResult.honorsStanding})',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _targetGpa.clamp(
                        scaleType == GpaScaleType.philippine5Point ? 1.0 : 0.0,
                        scaleType == GpaScaleType.philippine5Point
                            ? 3.0
                            : (scaleType == GpaScaleType.us4Point
                                  ? 4.0
                                  : 100.0),
                      ),
                      min: scaleType == GpaScaleType.philippine5Point
                          ? 1.0
                          : 0.0,
                      max: scaleType == GpaScaleType.philippine5Point
                          ? 3.0
                          : (scaleType == GpaScaleType.us4Point ? 4.0 : 100.0),
                      divisions: 40,
                      activeColor: AppColors.coralOrange,
                      onChanged: (val) => setState(
                        () => _targetGpa = double.parse(val.toStringAsFixed(2)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Remaining Units Stepper / Selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Remaining Units: ${_remainingUnits.toInt()} u',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              Row(
                children: [3.0, 6.0, 15.0, 18.0, 21.0].map((units) {
                  final isSelected = (_remainingUnits - units).abs() < 0.1;
                  return Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: InkWell(
                      onTap: () => setState(() => _remainingUnits = units),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.softBlue
                              : (isDark
                                    ? AppColors.deepNavy
                                    : AppColors.warmCream),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: outlineColor, width: 1),
                        ),
                        child: Text(
                          '${units.toInt()}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : textColor,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Feasibility Actionable Advisor Card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: badgeBorder, width: 1.5),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(badgeIcon, color: badgeBorder, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        whatIfResult.feasibility == WhatIfFeasibility.achievable
                            ? 'Required Grade: ${whatIfResult.requiredGrade.toStringAsFixed(2)}'
                            : (whatIfResult.feasibility ==
                                      WhatIfFeasibility.alreadySecured
                                  ? 'Goal Secured!'
                                  : (whatIfResult.feasibility ==
                                            WhatIfFeasibility.impossible
                                        ? 'Unattainable Target'
                                        : 'Notice')),
                        style: GoogleFonts.fredoka(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        whatIfResult.message,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: textColor.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradeItemCard(
    Grade grade,
    bool isDark,
    Color textColor,
    Color mutedColor,
    Color outlineColor,
  ) {
    final cardBg = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;

    return Dismissible(
      key: Key(grade.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
      confirmDismiss: (_) => AppErrors.run(context, 'delete record', () async {
        await ref.read(gradeDaoProvider).deleteGrade(grade.id);
      }),
      onDismissed: (_) {
        final dao = ref.read(gradeDaoProvider);

        if (mounted) {
          HapticFeedback.mediumImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Deleted "${grade.subjectTitle}"'),
              action: SnackBarAction(
                label: 'UNDO',
                textColor: AppColors.brightYellow,
                onPressed: () async {
                  await AppErrors.run(context, 'restore record', () async {
                    await dao.insertGrade(
                      GradesCompanion(
                        id: drift.Value(grade.id),
                        scheduleId: drift.Value(grade.scheduleId),
                        subjectTitle: drift.Value(grade.subjectTitle),
                        courseCode: drift.Value(grade.courseCode),
                        grade: drift.Value(grade.grade),
                        units: drift.Value(grade.units),
                        term: drift.Value(grade.term),
                        isPassed: drift.Value(grade.isPassed),
                        createdAt: drift.Value(grade.createdAt),
                        updatedAt: drift.Value(DateTime.now()),
                      ),
                    );
                  });
                },
              ),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: outlineColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: outlineColor,
              offset: const Offset(2.5, 2.5),
              blurRadius: 0,
            ),
          ],
        ),
        child: InkWell(
          onTap: () => AddGradeModal.show(context, existingGrade: grade),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.coralOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.coralOrange, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    grade.grade.toString(),
                    style: GoogleFonts.fredoka(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.coralOrange,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      grade.subjectTitle,
                      style: GoogleFonts.fredoka(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (grade.courseCode != null) ...[
                          Text(
                            grade.courseCode!,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.softBlue,
                            ),
                          ),
                          Text(' · ', style: TextStyle(color: mutedColor)),
                        ],
                        Text(
                          '${grade.units} Units',
                          style: TextStyle(fontSize: 12, color: mutedColor),
                        ),
                        if (grade.term != null) ...[
                          Text(' · ', style: TextStyle(color: mutedColor)),
                          Text(
                            grade.term!,
                            style: TextStyle(fontSize: 12, color: mutedColor),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.edit_outlined, size: 18, color: mutedColor),
            ],
          ),
        ),
      ),
    );
  }

  void _showScaleSelectorSheet(BuildContext context) {
    final currentScale = ref.read(gpaScaleTypeProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final bgColor = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: outlineColor, width: 2.5),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Grading Scale',
                style: GoogleFonts.fredoka(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 14),
              _buildScaleOption(
                ctx,
                title: 'Philippine Scale (1.0 – 5.0)',
                subtitle:
                    '1.0 is highest grade, 3.0 is passing, 5.0 is failing',
                scaleKey: 'philippine',
                isSelected: currentScale == 'philippine',
              ),
              _buildScaleOption(
                ctx,
                title: 'US College Scale (4.0 – 0.0)',
                subtitle: '4.0 is A (highest), 2.0 is C, 0.0 is F',
                scaleKey: 'us',
                isSelected: currentScale == 'us',
              ),
              _buildScaleOption(
                ctx,
                title: 'Percentage Scale (100% – 0%)',
                subtitle: '100% is highest, 75% is passing',
                scaleKey: 'percentage',
                isSelected: currentScale == 'percentage',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScaleOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String scaleKey,
    required bool isSelected,
  }) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: AppColors.tealMint)
          : null,
      onTap: () {
        AppErrors.run(
          context,
          'save grading scale',
          () => ref.read(gpaScaleTypeProvider.notifier).setScale(scaleKey),
        );
        Navigator.pop(context);
      },
    );
  }
}
