import 'package:isked/core/errors/app_errors.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/providers/study_timer_provider.dart';

/// Distraction-Free Full-Screen Zen Focus Screen.
class FocusSessionScreen extends ConsumerStatefulWidget {
  const FocusSessionScreen({super.key});

  @override
  ConsumerState<FocusSessionScreen> createState() => _FocusSessionScreenState();
}

class _FocusSessionScreenState extends ConsumerState<FocusSessionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  static const List<String> _motivationalMottos = [
    'Deep focus in progress. Keep your momentum going.',
    'One concept at a time. Quality over speed.',
    'Eliminate distractions. Stay in the zone.',
    'Great achievements are built one focus block at a time.',
    'Master the material. Your future self will thank you.',
  ];

  late String _randomMotto;
  bool _completionDialogOpen = false;

  @override
  void initState() {
    super.initState();
    _randomMotto =
        _motivationalMottos[Random().nextInt(_motivationalMottos.length)];

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timerState = ref.watch(studyTimerProvider);
    final timerNotifier = ref.read(studyTimerProvider.notifier);

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0D1524) : const Color(0xFFFAF6EE);
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    final isRunning = timerState.status == StudyTimerStatus.running;
    final isBreak =
        timerState.mode == StudyTimerMode.shortBreak5 ||
        timerState.mode == StudyTimerMode.longBreak15;
    final accentColor = isBreak ? AppColors.tealMint : AppColors.coralOrange;

    if (timerState.status == StudyTimerStatus.completed &&
        !timerState.isSavingSession &&
        !_completionDialogOpen) {
      _completionDialogOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            ref.read(studyTimerProvider).status == StudyTimerStatus.completed) {
          _showCompletionDialog(context, ref, timerState);
        } else {
          _completionDialogOpen = false;
        }
      });
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        _confirmExit(context, timerNotifier, timerState);
      },
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Column(
              children: [
                // Top Header: Minimize / Back Button & Subject Tag
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: textColor,
                      tooltip: 'Exit Distraction-Free Mode',
                      onPressed: () =>
                          _confirmExit(context, timerNotifier, timerState),
                    ),

                    // Subject Badge
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.deepNavySurface
                              : AppColors.creamSurface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: outlineColor, width: 1.5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.menu_book_rounded,
                              size: 14,
                              color: textColor,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                timerState.selectedSubject.toUpperCase(),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.fredoka(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Mode Tag
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: accentColor, width: 1.5),
                      ),
                      child: Text(
                        _modeLabel(timerState.mode),
                        style: GoogleFonts.fredoka(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isDark && accentColor == AppColors.tealMint
                              ? AppColors.tealMint
                              : (isDark ? accentColor : AppColors.darkOutline),
                        ),
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                // Center Circular Hero Display with Breathing Aura
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    final scale = isRunning ? _pulseAnimation.value : 1.0;
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: Container(
                    width: 270,
                    height: 270,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark
                          ? AppColors.deepNavySurface
                          : AppColors.creamSurface,
                      border: Border.all(color: outlineColor, width: 3.5),
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withValues(
                            alpha: isRunning ? 0.35 : 0.15,
                          ),
                          blurRadius: isRunning ? 30 : 10,
                          spreadRadius: isRunning ? 4 : 0,
                        ),
                        BoxShadow(
                          color: outlineColor,
                          offset: const Offset(4, 4),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Circular Progress Indicator Arc
                        SizedBox(
                          width: 230,
                          height: 230,
                          child: CircularProgressIndicator(
                            value: timerState.progress,
                            strokeWidth: 10,
                            strokeCap: StrokeCap.round,
                            backgroundColor: outlineColor.withValues(
                              alpha: 0.12,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              accentColor,
                            ),
                          ),
                        ),

                        // Time & Status Inside Ring
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Status Pill
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    (isRunning
                                            ? AppColors.tealMint
                                            : AppColors.brightYellow)
                                        .withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isRunning
                                        ? Icons.bolt_rounded
                                        : (timerState.status ==
                                                  StudyTimerStatus.paused
                                              ? Icons.pause_rounded
                                              : Icons.play_arrow_rounded),
                                    size: 13,
                                    color: isRunning
                                        ? AppColors.tealMint
                                        : AppColors.coralOrange,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isRunning
                                        ? 'FOCUSING'
                                        : (timerState.status ==
                                                  StudyTimerStatus.paused
                                              ? 'PAUSED'
                                              : 'READY'),
                                    style: GoogleFonts.fredoka(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: isRunning
                                          ? AppColors.tealMint
                                          : AppColors.coralOrange,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Main Countdown Digits
                            Text(
                              timerState.formattedTime,
                              style: GoogleFonts.fredoka(
                                fontSize: 62,
                                fontWeight: FontWeight.w700,
                                color: accentColor,
                                letterSpacing: -2.0,
                              ),
                            ),
                            const SizedBox(height: 4),

                            Text(
                              isBreak
                                  ? 'Take a breath & stretch'
                                  : 'No distractions',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: mutedColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Motivational Motto
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    '"$_randomMotto"',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: mutedColor,
                      height: 1.4,
                    ),
                  ),
                ),

                const Spacer(),

                // Bottom Tactile Action Buttons (Zero Distraction Controls)
                Row(
                  children: [
                    // +5 Min Extender Button
                    OutlinedButton.icon(
                      onPressed:
                          timerState.isSavingSession ||
                              timerState.sessionSaveFailed ||
                              timerState.status == StudyTimerStatus.completed ||
                              timerState.mode == StudyTimerMode.stopwatch
                          ? null
                          : () => timerNotifier.addMinutes(5),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        '+5m',
                        style: GoogleFonts.fredoka(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 16,
                        ),
                        side: BorderSide(color: outlineColor, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        foregroundColor: textColor,
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Pause / Resume Main Button
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed:
                            timerState.isSavingSession ||
                                timerState.sessionSaveFailed ||
                                timerState.status == StudyTimerStatus.completed
                            ? null
                            : () {
                                if (isRunning) {
                                  timerNotifier.pause();
                                } else {
                                  timerNotifier.start();
                                }
                              },
                        icon: Icon(
                          isRunning
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 24,
                        ),
                        label: Text(
                          isRunning ? 'Pause' : 'Resume',
                          style: GoogleFonts.fredoka(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isRunning
                              ? AppColors.brightYellow
                              : AppColors.coralOrange,
                          foregroundColor: isRunning
                              ? AppColors.darkOutline
                              : Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(color: outlineColor, width: 2),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // End Session Early Button
                    OutlinedButton(
                      onPressed: () =>
                          _confirmEndSession(context, timerNotifier),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 16,
                        ),
                        side: BorderSide(
                          color: isDark
                              ? AppColors.dangerDark
                              : AppColors.danger,
                          width: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        foregroundColor: isDark
                            ? AppColors.dangerDark
                            : AppColors.danger,
                      ),
                      child: const Icon(Icons.stop_rounded, size: 24),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _modeLabel(StudyTimerMode mode) {
    switch (mode) {
      case StudyTimerMode.pomodoro25:
        return '25-Min Focus';
      case StudyTimerMode.deepFocus50:
        return '50-Min Focus';
      case StudyTimerMode.custom:
        return 'Custom';
      case StudyTimerMode.shortBreak5:
        return '5-Min Break';
      case StudyTimerMode.longBreak15:
        return '15-Min Break';
      case StudyTimerMode.stopwatch:
        return 'Stopwatch';
    }
  }

  void _confirmExit(
    BuildContext context,
    StudyTimerNotifier notifier,
    StudyTimerState state,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Exit Distraction-Free Mode?',
          style: GoogleFonts.fredoka(fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'Your session stays available. You can return from Student Tools.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Stay'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/tools');
              }
            },
            child: const Text('Exit to App'),
          ),
        ],
      ),
    );
  }

  void _confirmEndSession(BuildContext context, StudyTimerNotifier notifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'End Focus Session?',
          style: GoogleFonts.fredoka(fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'Do you want to save the minutes you have studied so far into your focus history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await AppErrors.run(context, 'save study session', () async {
                Navigator.pop(ctx);
                await notifier.endEarlyAndSave();
                if (context.mounted) {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/tools');
                  }
                }
              });
            },
            child: const Text('Save & End'),
          ),
        ],
      ),
    );
  }

  Future<void> _showCompletionDialog(
    BuildContext context,
    WidgetRef ref,
    StudyTimerState state,
  ) async {
    final minutes = (state.targetSeconds / 60).round();
    final isBreak =
        state.mode == StudyTimerMode.shortBreak5 ||
        state.mode == StudyTimerMode.longBreak15;
    final notifier = ref.read(studyTimerProvider.notifier);
    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => Consumer(
          builder: (context, ref, _) {
            final current = ref.watch(studyTimerProvider);
            final blocked =
                current.isSavingSession || current.sessionSaveFailed;
            return PopScope(
              canPop: false,
              child: AlertDialog(
                title: Text(isBreak ? 'Break finished' : 'Focus completed'),
                content: Text(
                  current.isSavingSession
                      ? 'Saving your session…'
                      : current.sessionSaveFailed
                      ? 'Your session could not be saved. Retry before starting another timer.'
                      : isBreak
                      ? 'Ready to study again?'
                      : 'Saved $minutes minutes for ${state.selectedSubject}.',
                ),
                actions: [
                  if (current.sessionSaveFailed && !current.isSavingSession)
                    TextButton(
                      onPressed: () => AppErrors.run(
                        context,
                        'save study session',
                        notifier.retryCompletedSession,
                      ),
                      child: const Text('Retry save'),
                    ),
                  if (!isBreak)
                    TextButton(
                      onPressed: blocked
                          ? null
                          : () {
                              notifier.stopAlarm();
                              notifier.setMode(StudyTimerMode.shortBreak5);
                              notifier.start();
                              Navigator.pop(ctx);
                            },
                      child: const Text('5-minute break'),
                    ),
                  FilledButton(
                    onPressed: blocked
                        ? null
                        : () {
                            notifier.stopAlarm();
                            notifier.reset();
                            Navigator.pop(ctx);
                            if (mounted) {
                              if (this.context.canPop()) {
                                this.context.pop();
                              } else {
                                this.context.go('/tools');
                              }
                            }
                          },
                    child: const Text('Done'),
                  ),
                ],
              ),
            );
          },
        ),
      );
    } finally {
      _completionDialogOpen = false;
    }
  }
}
