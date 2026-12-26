import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:drift/drift.dart' as drift;
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/schedule_providers.dart';
import 'package:isked/providers/study_timer_provider.dart';
import 'package:isked/components/neo_brutalist/neo_coach_mark.dart';
import 'package:isked/services/onboarding_service.dart';

/// Full-screen Neo-Brutalist Study Timer & Pomodoro Focus Screen.
class StudyTimerScreen extends ConsumerWidget {
  const StudyTimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(studyTimerProvider);
    final timerNotifier = ref.read(studyTimerProvider.notifier);
    final activeEntries = ref.watch(allActiveEntriesProvider).valueOrNull ?? [];
    final sessionsAsync = ref.watch(allStudySessionsProvider);

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final bgColor = isDark ? AppColors.deepNavy : AppColors.warmCream;
    final cardBg = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    final sessions = sessionsAsync.valueOrNull ?? [];
    final totalMinutes = sessions.fold<int>(
      0,
      (sum, s) => sum + s.durationMinutes,
    );
    final totalHours = (totalMinutes / 60.0).toStringAsFixed(1);

    // Collect unique subject titles
    final subjectOptions = <String>{'General Study'};
    for (final e in activeEntries) {
      subjectOptions.add(e.title);
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Study Timer',
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        iconTheme: IconThemeData(color: textColor),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_outlined),
            color: textColor,
            tooltip: 'Test Device Alarm Sound',
            onPressed: () {
              timerNotifier.testDeviceAlarmSound();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Testing device default alarm & vibration alert.',
                  ),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: textColor),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPaddingH,
          ),
          children: [
            if (sessionsAsync.hasError)
              ListTile(
                title: const Text('Could not load focus history.'),
                trailing: TextButton(
                  onPressed: () => ref.invalidate(allStudySessionsProvider),
                  child: const Text('Retry'),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),

            // Contextual Hint: Subject Tagging
            const NeoCoachMark(
              hintKey: OnboardingService.hintFocusSubjectTag,
              title: 'What are you studying?',
              message:
                  'Select which class or subject you are studying to automatically log focus hours against your courses.',
              badgeText: 'SUBJECT',
              badgeIcon: Icons.menu_book_rounded,
              accentColor: AppColors.tealMint,
              arrowPosition: CoachMarkArrowPosition.bottom,
              arrowOffset: 30.0,
            ),
            const SizedBox(height: AppSpacing.xs),

            // Subject Selector Section
            _buildSubjectSelector(
              context,
              timerState,
              timerNotifier,
              subjectOptions.toList(),
              isDark,
              textColor,
              mutedColor,
              outlineColor,
            ),

            const SizedBox(height: AppSpacing.lg),

            // Timer Mode Selector Pills (including Custom Duration)
            _buildModeSelector(
              context,
              timerState,
              timerNotifier,
              isDark,
              outlineColor,
            ),

            const SizedBox(height: AppSpacing.xl),

            // Hero Circular Timer Display (Tapping jumps directly into Focus Session)
            InkWell(
              onTap: () {
                if (timerState.status == StudyTimerStatus.running) {
                  context.push('/study-timer/focus');
                }
              },
              borderRadius: BorderRadius.circular(32),
              child: _buildHeroTimerDisplay(
                timerState,
                isDark,
                textColor,
                mutedColor,
                outlineColor,
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Main Tactile Control Buttons
            _buildActionButtons(
              context,
              timerState,
              timerNotifier,
              isDark,
              outlineColor,
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Study Stats Summary Row
            _buildStatsSummary(
              totalHours: totalHours,
              totalSessions: sessions.length,
              isDark: isDark,
              cardBg: cardBg,
              textColor: textColor,
              mutedColor: mutedColor,
              outlineColor: outlineColor,
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Recent Sessions Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Focus Logs (${sessions.length})',
                  style: GoogleFonts.fredoka(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                if (sessions.isNotEmpty)
                  Text(
                    'Swipe to delete',
                    style: TextStyle(fontSize: 12, color: mutedColor),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Sessions List
            if (sessions.isEmpty)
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
                      Icons.timer_outlined,
                      size: 42,
                      color: AppColors.coralOrange,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No study sessions logged yet',
                      style: GoogleFonts.fredoka(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pick a subject and start your first 25-minute focus block!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...sessions.take(10).map((session) {
                return _buildSessionCard(
                  context,
                  ref,
                  session,
                  isDark,
                  cardBg,
                  textColor,
                  mutedColor,
                  outlineColor,
                );
              }),

            const SizedBox(height: AppSpacing.massive),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectSelector(
    BuildContext context,
    StudyTimerState state,
    StudyTimerNotifier notifier,
    List<String> subjects,
    bool isDark,
    Color textColor,
    Color mutedColor,
    Color outlineColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'WHAT ARE YOU STUDYING?',
          style: GoogleFonts.fredoka(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: mutedColor,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: subjects.map((subj) {
              final isSelected = state.selectedSubject == subj;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    subj,
                    style: GoogleFonts.fredoka(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : textColor,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: AppColors.coralOrange,
                  backgroundColor: isDark
                      ? AppColors.deepNavySurface
                      : AppColors.creamSurface,
                  side: BorderSide(
                    color: isSelected ? AppColors.coralOrange : outlineColor,
                    width: 1.5,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      if (!_canConfigureTimer(context, state)) return;
                      notifier.selectSubject(subj);
                    }
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildModeSelector(
    BuildContext context,
    StudyTimerState state,
    StudyTimerNotifier notifier,
    bool isDark,
    Color outlineColor,
  ) {
    final customMins = (state.targetSeconds / 60).round();
    final customLabel = state.mode == StudyTimerMode.custom
        ? '$customMins-Min Custom'
        : 'Custom';

    final modes = [
      (mode: StudyTimerMode.pomodoro25, label: '25-Min Focus'),
      (mode: StudyTimerMode.deepFocus50, label: '50-Min Focus'),
      (mode: StudyTimerMode.custom, label: customLabel),
      (mode: StudyTimerMode.shortBreak5, label: '5-Min Break'),
      (mode: StudyTimerMode.longBreak15, label: '15-Min Break'),
      (mode: StudyTimerMode.stopwatch, label: 'Stopwatch'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: modes.map((m) {
          final isSelected = state.mode == m.mode;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              onTap: () {
                if (!_canConfigureTimer(context, state)) return;
                if (m.mode == StudyTimerMode.custom) {
                  _showCustomTimeDialog(context, state, notifier, customMins);
                } else {
                  notifier.setMode(m.mode);
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.brightYellow
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? outlineColor
                        : outlineColor.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (m.mode == StudyTimerMode.custom) ...[
                      Icon(
                        Icons.tune_rounded,
                        size: 13,
                        color: isSelected
                            ? AppColors.darkOutline
                            : outlineColor,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      m.label,
                      style: GoogleFonts.fredoka(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? AppColors.darkOutline
                            : outlineColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  bool _canConfigureTimer(BuildContext context, StudyTimerState state) {
    if (state.status == StudyTimerStatus.running ||
        state.status == StudyTimerStatus.paused ||
        state.isSavingSession ||
        state.sessionSaveFailed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Finish or reset the current session before changing its settings.',
          ),
        ),
      );
      return false;
    }
    return true;
  }

  Future<void> _showCustomTimeDialog(
    BuildContext context,
    StudyTimerState state,
    StudyTimerNotifier notifier,
    int currentMins,
  ) async {
    final controller = TextEditingController(
      text: currentMins.clamp(1, 180).toString(),
    );
    final formKey = GlobalKey<FormState>();
    try {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Focus duration'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: controller,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Minutes',
                      helperText: '1–180 minutes',
                    ),
                    validator: (value) {
                      final minutes = int.tryParse(value?.trim() ?? '');
                      return minutes == null || minutes < 1 || minutes > 180
                          ? 'Enter 1–180 minutes.'
                          : null;
                    },
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final minutes in [15, 30, 45, 60, 90, 120])
                        ActionChip(
                          label: Text('${minutes}m'),
                          onPressed: () => controller.text = '$minutes',
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate() ||
                    !_canConfigureTimer(ctx, state)) {
                  return;
                }
                notifier.setCustomMinutes(int.parse(controller.text.trim()));
                Navigator.pop(ctx);
              },
              child: const Text('Set duration'),
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Widget _buildHeroTimerDisplay(
    StudyTimerState state,
    bool isDark,
    Color textColor,
    Color mutedColor,
    Color outlineColor,
  ) {
    final statusColor = state.status == StudyTimerStatus.running
        ? AppColors.tealMint
        : (state.status == StudyTimerStatus.paused
              ? AppColors.brightYellow
              : AppColors.coralOrange);

    final statusText = state.status == StudyTimerStatus.running
        ? 'FOCUS IN PROGRESS (TAP TO EXPAND)'
        : (state.status == StudyTimerStatus.paused
              ? 'PAUSED'
              : (state.status == StudyTimerStatus.completed
                    ? 'SESSION COMPLETED'
                    : 'READY TO FOCUS'));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.deepNavySurface : AppColors.creamSurface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: outlineColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: outlineColor,
            offset: const Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          // Status Badge with Legit Icon
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: statusColor, width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  state.status == StudyTimerStatus.running
                      ? Icons.bolt_rounded
                      : (state.status == StudyTimerStatus.paused
                            ? Icons.pause_rounded
                            : (state.status == StudyTimerStatus.completed
                                  ? Icons.check_circle_rounded
                                  : Icons.play_arrow_rounded)),
                  size: 14,
                  color: isDark && statusColor == AppColors.tealMint
                      ? AppColors.tealMint
                      : (isDark ? statusColor : AppColors.darkOutline),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    statusText,
                    style: GoogleFonts.fredoka(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isDark && statusColor == AppColors.tealMint
                          ? AppColors.tealMint
                          : (isDark ? statusColor : AppColors.darkOutline),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Main Countdown Digits
          Text(
            state.formattedTime,
            style: GoogleFonts.fredoka(
              fontSize: 68,
              fontWeight: FontWeight.w700,
              color: AppColors.coralOrange,
              letterSpacing: -2.0,
            ),
          ),
          const SizedBox(height: 12),

          // Progress Bar
          SizedBox(
            width: 220,
            height: 10,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: state.progress,
                backgroundColor: outlineColor.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation<Color>(
                  state.mode == StudyTimerMode.shortBreak5 ||
                          state.mode == StudyTimerMode.longBreak15
                      ? AppColors.tealMint
                      : AppColors.coralOrange,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Subject Name
          Text(
            state.selectedSubject,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: mutedColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    StudyTimerState state,
    StudyTimerNotifier notifier,
    bool isDark,
    Color outlineColor,
  ) {
    final hasProgress = state.mode == StudyTimerMode.stopwatch
        ? state.elapsedSeconds > 0
        : state.remainingSeconds < state.targetSeconds;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: state.isSavingSession
                ? null
                : () {
                    if (state.sessionSaveFailed &&
                        state.status != StudyTimerStatus.completed) {
                      AppErrors.run(
                        context,
                        'save study session',
                        notifier.endEarlyAndSave,
                      );
                      return;
                    }
                    if (!state.sessionSaveFailed &&
                        state.status != StudyTimerStatus.running)
                      notifier.start();
                    context.push('/study-timer/focus');
                  },
            icon: const Icon(Icons.timer_outlined),
            label: Text(
              state.isSavingSession
                  ? 'Saving…'
                  : state.sessionSaveFailed
                  ? 'Retry save'
                  : state.status == StudyTimerStatus.running
                  ? 'Distraction-Free Mode'
                  : state.status == StudyTimerStatus.paused
                  ? 'Resume'
                  : 'Start focus',
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            if (hasProgress && state.status != StudyTimerStatus.completed)
              TextButton(
                onPressed: state.isSavingSession
                    ? null
                    : () => AppErrors.run(
                        context,
                        'save study session',
                        notifier.endEarlyAndSave,
                      ),
                child: const Text('Save & end'),
              ),
            TextButton(
              onPressed: state.isSavingSession || state.sessionSaveFailed
                  ? null
                  : notifier.reset,
              child: const Text('Reset'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsSummary({
    required String totalHours,
    required int totalSessions,
    required bool isDark,
    required Color cardBg,
    required Color textColor,
    required Color mutedColor,
    required Color outlineColor,
  }) {
    return Row(
      children: [
        Expanded(
          child: Container(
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
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.tealMint.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.access_time_filled_rounded,
                    color: AppColors.tealMint,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Study',
                        style: TextStyle(fontSize: 11, color: mutedColor),
                      ),
                      Text(
                        '$totalHours hrs',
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
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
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
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.brightYellow.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: AppColors.brightYellow,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Focus Blocks',
                        style: TextStyle(fontSize: 11, color: mutedColor),
                      ),
                      Text(
                        '$totalSessions sessions',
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
          ),
        ),
      ],
    );
  }

  Widget _buildSessionCard(
    BuildContext context,
    WidgetRef ref,
    StudySession session,
    bool isDark,
    Color cardBg,
    Color textColor,
    Color mutedColor,
    Color outlineColor,
  ) {
    return Dismissible(
      key: Key(session.id),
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
        await ref.read(studySessionDaoProvider).deleteSession(session.id);
      }),
      onDismissed: (_) {
        final dao = ref.read(studySessionDaoProvider);
        HapticFeedback.mediumImpact();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Deleted ${session.durationMinutes}m focus log'),
              action: SnackBarAction(
                label: 'UNDO',
                textColor: AppColors.brightYellow,
                onPressed: () async {
                  await AppErrors.run(context, 'restore record', () async {
                    await dao.insertSession(
                      StudySessionsCompanion(
                        id: drift.Value(session.id),
                        subjectTitle: drift.Value(session.subjectTitle),
                        courseCode: drift.Value(session.courseCode),
                        scheduleEntryId: drift.Value(session.scheduleEntryId),
                        durationMinutes: drift.Value(session.durationMinutes),
                        sessionType: drift.Value(session.sessionType),
                        notes: drift.Value(session.notes),
                        completedAt: drift.Value(session.completedAt),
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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: outlineColor, width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.coralOrange.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.coralOrange, width: 1.5),
              ),
              child: Text(
                '${session.durationMinutes}m',
                style: GoogleFonts.fredoka(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.coralOrange,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.subjectTitle,
                    style: GoogleFonts.fredoka(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('MMM d, h:mm a').format(session.completedAt),
                    style: TextStyle(fontSize: 11, color: mutedColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
