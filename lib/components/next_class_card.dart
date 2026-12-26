import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/schedule_engine.dart';
import 'package:isked/domain/engine/time_utils.dart';

/// The primary UI element of the dashboard.
///
/// Shows the current or next class with a live countdown timer.
/// Transitions between states: upcoming → current → completed → next day.
class NextClassCard extends StatefulWidget {
  final ScheduleState scheduleState;
  final bool use24h;
  final VoidCallback? onTap;

  const NextClassCard({
    super.key,
    required this.scheduleState,
    this.use24h = false,
    this.onTap,
  });

  @override
  State<NextClassCard> createState() => _NextClassCardState();
}

class _NextClassCardState extends State<NextClassCard> {
  Timer? _timer;
  Duration _countdown = Duration.zero;
  late _CardState _cardState;

  @override
  void initState() {
    super.initState();
    _computeCardState();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant NextClassCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _computeCardState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _computeCardState() {
    final state = widget.scheduleState;

    if (state.hasNoSchedule) {
      _cardState = _CardState.noSchedule;
    } else if (state.currentEvent != null) {
      _cardState = _CardState.current;
      _updateCountdown();
    } else if (state.nextEvent != null) {
      _cardState = _CardState.upcoming;
      _updateCountdown();
    } else if (state.isDoneForToday) {
      _cardState = _CardState.finished;
    } else {
      _cardState = _CardState.noSchedule;
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        _updateCountdown();
        setState(() {});
      }
    });
  }

  void _updateCountdown() {
    final now = DateTime.now();
    final state = widget.scheduleState;

    if (state.currentEvent != null) {
      final endTime = TimeUtils.todayAt(state.currentEvent!.endTime, now);
      _countdown = endTime.difference(now);
    } else if (state.nextEvent != null) {
      final startTime = TimeUtils.todayAt(state.nextEvent!.startTime, now);
      _countdown = startTime.difference(now);
    }

    if (_countdown.isNegative) {
      _countdown = Duration.zero;
    }
  }

  double _classProgress(ScheduleEntry event) {
    final now = DateTime.now();
    final start = TimeUtils.todayAt(event.startTime, now);
    final end = TimeUtils.todayAt(event.endTime, now);
    final total = end.difference(start).inSeconds;
    if (total <= 0) return 1.0;
    final elapsed = now.difference(start).inSeconds;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: _buildCard(context, isDark),
      ),
    );
  }

  Widget _buildCard(BuildContext context, bool isDark) {
    switch (_cardState) {
      case _CardState.upcoming:
        return _buildUpcomingCard(context, isDark);
      case _CardState.current:
        return _buildCurrentCard(context, isDark);
      case _CardState.finished:
        return _buildFinishedCard(context, isDark);
      case _CardState.noSchedule:
        return _buildNoScheduleCard(context, isDark);
    }
  }

  Widget _buildUpcomingCard(BuildContext context, bool isDark) {
    final event = widget.scheduleState.nextEvent!;
    const primary = AppColors.coralOrange;
    const onPrimary = Colors.white;
    final onPrimaryMuted = Colors.white.withValues(alpha: 0.85);
    final borderColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    return Container(
      key: const ValueKey('upcoming'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: borderColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: borderColor,
            offset: const Offset(4.0, 4.0),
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
              _buildLabel('NEXT CLASS', onPrimaryMuted),
              if (event.category.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    event.category.toUpperCase(),
                    style: GoogleFonts.fredoka(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: onPrimary,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _buildTitle(event.id, event.title, color: onPrimary),
          const SizedBox(height: AppSpacing.sm),
          _buildTimeLocation(event, color: onPrimaryMuted),
          const SizedBox(height: AppSpacing.xl),
          _buildCountdown(
            'Starts in',
            onPrimaryMuted,
            countdownColor: onPrimary,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentCard(BuildContext context, bool isDark) {
    final event = widget.scheduleState.currentEvent!;
    const primary = AppColors.coralOrange;
    const onPrimary = Colors.white;
    final onPrimaryMuted = Colors.white.withValues(alpha: 0.85);
    final borderColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    return Container(
      key: const ValueKey('current'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: borderColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: borderColor,
            offset: const Offset(4.0, 4.0),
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
              _buildLabel('CURRENTLY IN CLASS', onPrimaryMuted),
              if (event.category.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    event.category.toUpperCase(),
                    style: GoogleFonts.fredoka(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: onPrimary,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _buildTitle(event.id, event.title, color: onPrimary),
          const SizedBox(height: AppSpacing.sm),
          _buildTimeLocation(event, color: onPrimaryMuted),
          const SizedBox(height: AppSpacing.xl),
          _buildCountdown('Ends in', onPrimaryMuted, countdownColor: onPrimary),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: _classProgress(event),
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              color: Colors.white,
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinishedCard(BuildContext context, bool isDark) {
    final state = widget.scheduleState;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final bgColor = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final borderColor = isDark ? AppColors.warmCream : AppColors.darkOutline;
    final innerBg = isDark ? AppColors.deepNavy : AppColors.warmCream;

    return Container(
      key: const ValueKey('finished'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: borderColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: borderColor,
            offset: const Offset(4.0, 4.0),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Badges Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tealMint.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.tealMint, width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.celebration_rounded,
                      size: 14,
                      color: AppColors.tealMint,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'NO MORE CLASSES',
                      style: GoogleFonts.fredoka(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.tealMint
                            : const Color(0xFF008970),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white10
                      : Colors.black.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.tealMint,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'DONE FOR TODAY',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: mutedColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Main Heading
          Text(
            "You're done for today! 🎉",
            style: GoogleFonts.fredoka(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: textColor,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'All classes completed. Rest up or get a head start on tomorrow.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: mutedColor,
              height: 1.35,
            ),
          ),

          // Next Class Section
          if (state.nextDayFirstEvent != null) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: innerBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor, width: 1.8),
                boxShadow: [
                  BoxShadow(
                    color: borderColor,
                    offset: const Offset(2.0, 2.0),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.coralOrange,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.event_available_rounded,
                              size: 13,
                              color: AppColors.coralOrange,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'NEXT · ${TimeUtils.dayName(state.nextDayOfWeek!).toUpperCase()}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.coralOrange,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          state.nextDayFirstEvent!.title,
                          style: GoogleFonts.fredoka(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 13,
                              color: mutedColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              TimeUtils.formatTimeRange(
                                state.nextDayFirstEvent!.startTime,
                                state.nextDayFirstEvent!.endTime,
                                use24h: widget.use24h,
                              ),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: mutedColor,
                              ),
                            ),
                            if (state.nextDayFirstEvent!.location != null &&
                                state
                                    .nextDayFirstEvent!
                                    .location!
                                    .isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Text('·', style: TextStyle(color: mutedColor)),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.location_on_outlined,
                                size: 13,
                                color: mutedColor,
                              ),
                              const SizedBox(width: 2),
                              Expanded(
                                child: Text(
                                  state.nextDayFirstEvent!.location!,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: mutedColor,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNoScheduleCard(BuildContext context, bool isDark) {
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final bgColor = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final borderColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    return Container(
      key: const ValueKey('no_schedule'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: borderColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: borderColor,
            offset: const Offset(4.0, 4.0),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.brightYellow.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 2),
            ),
            child: const Icon(
              Icons.calendar_today_rounded,
              size: 32,
              color: AppColors.coralOrange,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No schedule yet',
            style: GoogleFonts.fredoka(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Import or scan your schedule to get started',
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: mutedColor),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            onPressed: widget.onTap,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(
              'Add Schedule',
              style: GoogleFonts.fredoka(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.coralOrange,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: borderColor, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Shared builders ─────────────────────────────────────

  Widget _buildLabel(String text, Color color) {
    return Text(
      text,
      style: GoogleFonts.fredoka(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildTitle(String id, String title, {Color? color}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Hero(
      tag: 'event-title-$id',
      child: Material(
        type: MaterialType.transparency,
        child: Text(
          title,
          style: GoogleFonts.fredoka(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: color ?? (isDark ? AppColors.textDark : AppColors.text),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeLocation(ScheduleEntry event, {Color? color}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        color ?? (isDark ? AppColors.textMutedDark : AppColors.textMuted);

    final timeRange = TimeUtils.formatTimeRange(
      event.startTime,
      event.endTime,
      use24h: widget.use24h,
    );

    return Row(
      children: [
        Icon(Icons.access_time_rounded, size: 14, color: textColor),
        const SizedBox(width: 4),
        Text(
          timeRange,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        if (event.location != null && event.location!.isNotEmpty) ...[
          const SizedBox(width: 8),
          Text('·', style: TextStyle(fontSize: 14, color: textColor)),
          const SizedBox(width: 8),
          Icon(Icons.location_on_outlined, size: 14, color: textColor),
          const SizedBox(width: 2),
          Expanded(
            child: Text(
              event.location!,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCountdown(
    String prefix,
    Color labelColor, {
    Color? countdownColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        countdownColor ?? (isDark ? AppColors.textDark : AppColors.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          prefix,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: labelColor,
          ),
        ),
        Text(
          TimeUtils.formatCountdown(_countdown),
          semanticsLabel: 'Countdown: ${TimeUtils.formatCountdown(_countdown)}',
          style: GoogleFonts.fredoka(
            fontSize: 40,
            fontWeight: FontWeight.w700,
            letterSpacing: -1.0,
            color: textColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

enum _CardState { upcoming, current, finished, noSchedule }
