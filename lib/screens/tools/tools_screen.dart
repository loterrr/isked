import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_typography.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/providers/grade_provider.dart';
import 'package:isked/providers/schedule_providers.dart';
import 'package:isked/domain/engine/gpa_calculator.dart';
import 'package:isked/providers/study_timer_provider.dart';

/// Hub screen housing student utility tools (Study Timer / Pomodoro, GWA / GPA Calculator).
class ToolsScreen extends ConsumerWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    final timerState = ref.watch(studyTimerProvider);
    final isOjtMode = ref.watch(isOjtModeProvider);
    final activePatternsCount =
        ref.watch(activeShiftPatternsProvider).valueOrNull?.length ?? 0;
    final gpaSummary = ref.watch(cumulativeGpaProvider);
    final sessionsAsync = ref.watch(allStudySessionsProvider);
    final gradesAsync = ref.watch(allGradesProvider);
    final allSessions = sessionsAsync.valueOrNull ?? [];

    final totalStudyMinutes = allSessions.fold<int>(
      0,
      (sum, s) => sum + s.durationMinutes,
    );

    return Scaffold(
      backgroundColor: isDark ? AppColors.deepNavy : AppColors.warmCream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPaddingH,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                isOjtMode ? 'Duty & Focus Tools' : 'Student Tools',
                style: AppTypography.tabTitle(color: textColor),
              ),
              const SizedBox(height: 4),
              Text(
                isOjtMode
                    ? 'Focus timer, rotating duty shifts, and deliverables'
                    : 'Study time, grades, and rotating shifts',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: mutedColor,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              if (sessionsAsync.hasError || gradesAsync.hasError)
                TextButton.icon(
                  onPressed: () {
                    if (sessionsAsync.hasError)
                      ref.invalidate(allStudySessionsProvider);
                    if (gradesAsync.hasError) ref.invalidate(allGradesProvider);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry loading stats'),
                ),

              // Tool 1: Study Timer & Pomodoro Focus Card
              _buildToolCard(
                context: context,
                isDark: isDark,
                outlineColor: outlineColor,
                title: 'Study Timer',
                badge: timerState.status == StudyTimerStatus.running
                    ? 'ACTIVE NOW'
                    : 'FOCUS TOOL',
                badgeColor: timerState.status == StudyTimerStatus.running
                    ? AppColors.tealMint
                    : AppColors.coralOrange,
                icon: Icons.timer_outlined,
                iconColor: AppColors.coralOrange,
                description: 'Track study time by subject.',
                statLabel: 'Total Studied',
                statValue: sessionsAsync.hasError
                    ? 'Could not load'
                    : sessionsAsync.isLoading
                    ? 'Loading…'
                    : '${totalStudyMinutes ~/ 60}h ${totalStudyMinutes % 60}m',
                actionLabel: timerState.status != StudyTimerStatus.initial
                    ? 'Open current timer'
                    : 'Open timer',
                onTap: () {
                  if (timerState.status != StudyTimerStatus.initial) {
                    context.push('/study-timer/focus');
                  } else {
                    context.push('/study-timer');
                  }
                },
              ),

              const SizedBox(height: AppSpacing.lg),

              // Tool 2: GWA / GPA Calculator (hidden in OJT mode)
              if (!isOjtMode) ...[
                _buildToolCard(
                  context: context,
                  isDark: isDark,
                  outlineColor: outlineColor,
                  title: 'Grades & Honors',
                  badge: gpaSummary.honorsStanding.contains('Cum Laude')
                      ? 'HONORS STANDING'
                      : 'ACADEMIC',
                  badgeColor: AppColors.lavenderPurple,
                  icon: Icons.calculate_outlined,
                  iconColor: AppColors.lavenderPurple,
                  description: 'Track grades and plan your targets.',
                  statLabel: gpaSummary.scaleType == GpaScaleType.philippine5Point
                      ? 'Current GWA'
                      : 'Current GPA',
                  statValue: gradesAsync.hasError
                      ? 'Could not load'
                      : gradesAsync.isLoading
                      ? 'Loading…'
                      : gpaSummary.totalUnits > 0
                      ? '${gpaSummary.gpa.toStringAsFixed(2)} (${gpaSummary.totalUnits.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '')} Units)'
                      : 'No grades yet',
                  actionLabel: 'Open grades',
                  onTap: () => context.push('/grades'),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],

              // Tool 3: Rotating Shift Patterns
              _buildToolCard(
                context: context,
                isDark: isDark,
                outlineColor: outlineColor,
                title: 'Rotating Work Shifts',
                badge: '$activePatternsCount ACTIVE',
                badgeColor: AppColors.tealMint,
                icon: Icons.repeat_rounded,
                iconColor: AppColors.tealMint,
                description:
                    'Set up repeating work shifts and mark daily attendance.',
                statLabel: 'Shift Schedules',
                statValue: '$activePatternsCount active',
                actionLabel: 'Open shift patterns',
                onTap: () => context.push('/schedule/patterns'),
              ),

              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToolCard({
    required BuildContext context,
    required bool isDark,
    required Color outlineColor,
    required String title,
    required String badge,
    required Color badgeColor,
    required IconData icon,
    required Color iconColor,
    required String description,
    required String statLabel,
    required String statValue,
    required String actionLabel,
    required VoidCallback onTap,
  }) {
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final bgColor = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: outlineColor, width: 1.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Icon + Badge + Arrow
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: iconColor.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: iconColor, width: 1.5),
                        ),
                        child: Icon(icon, color: iconColor, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: badgeColor, width: 1.2),
                        ),
                        child: Text(
                          badge,
                          style: GoogleFonts.fredoka(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isDark && badgeColor == AppColors.tealMint
                                ? AppColors.tealMint
                                : (isDark ? badgeColor : AppColors.darkOutline),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Icon(Icons.arrow_forward_rounded, color: textColor, size: 22),
                ],
              ),

              const SizedBox(height: 16),

              // Title
              Text(
                title,
                style: GoogleFonts.fredoka(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 6),

              // Description
              Text(
                description,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: mutedColor,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 16),

              // Stat Footer Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.deepNavy : AppColors.warmCream,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: outlineColor.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Text(
                      statLabel,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                    Text(
                      statValue,
                      style: GoogleFonts.fredoka(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
