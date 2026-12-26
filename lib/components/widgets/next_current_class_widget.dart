import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/domain/engine/schedule_engine.dart';
import 'package:isked/domain/engine/time_utils.dart';
import 'package:isked/components/neo_brutalist/neo_badge.dart';

/// Standalone next/current class ticker widget block.
class NextCurrentClassWidget extends StatelessWidget {
  final ScheduleState scheduleState;
  final bool use24h;
  final VoidCallback? onTap;

  const NextCurrentClassWidget({
    super.key,
    required this.scheduleState,
    this.use24h = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCurrent = scheduleState.currentEvent != null;
    final event =
        scheduleState.currentEvent ??
        scheduleState.nextEvent ??
        scheduleState.nextDayFirstEvent;

    if (event == null) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: isDark ? AppColors.deepNavySurface : AppColors.creamSurface,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(
              color: isDark ? AppColors.warmCream : AppColors.darkOutline,
              width: 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? AppColors.warmCream : AppColors.darkOutline,
                offset: const Offset(3.5, 3.5),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                color: AppColors.tealMint,
                size: 28,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No scheduled classes',
                      style: GoogleFonts.fredoka(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.textDark : AppColors.text,
                      ),
                    ),
                    Text(
                      'Add or activate a schedule.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.textMutedDark
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final cardBg = isCurrent
        ? AppColors.coralOrange
        : (isDark ? AppColors.deepNavySurface : AppColors.brightYellow);
    final borderColor = isDark ? AppColors.warmCream : AppColors.darkOutline;
    final textColor = isCurrent
        ? Colors.white
        : isDark
        ? AppColors.textDark
        : AppColors.text;
    final mutedTextColor = isCurrent
        ? Colors.white.withValues(alpha: 0.85)
        : (isDark ? AppColors.textMutedDark : AppColors.textMuted);
    final timeStr = TimeUtils.formatTimeRange(
      event.startTime,
      event.endTime,
      use24h: use24h,
    );

    final now = DateTime.now();
    String timeBadge = '';
    if (isCurrent) {
      final endAt = TimeUtils.todayAt(event.endTime, now);
      final diff = endAt.difference(now);
      final m = diff.inMinutes > 0 ? diff.inMinutes : 1;
      timeBadge = diff.inHours > 0
          ? '${diff.inHours}h ${diff.inMinutes % 60}m left'
          : '${m}m left';
    } else {
      var startAt = TimeUtils.todayAt(event.startTime, now);
      if (scheduleState.nextEvent == null) {
        var days = (event.dayOfWeek - now.weekday + 7) % 7;
        if (days == 0) days = 7;
        startAt = DateTime(
          now.year,
          now.month,
          now.day + days,
          startAt.hour,
          startAt.minute,
        );
      }
      final diff = startAt.difference(now);
      if (diff.inDays > 0) {
        timeBadge =
            '${TimeUtils.dayName(event.dayOfWeek)} · ${TimeUtils.formatTimeDisplay(event.startTime, use24h: use24h)}';
      } else if (diff.inHours > 0) {
        timeBadge = 'Starts in ${diff.inHours}h ${diff.inMinutes % 60}m';
      } else {
        timeBadge = 'Starts in ${diff.inMinutes < 1 ? 1 : diff.inMinutes}m';
      }
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: cardBg,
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
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              runSpacing: 6,
              children: [
                NeoBadge(
                  label: isCurrent ? '🔴 LIVE CLASS' : 'NEXT CLASS',
                  color: isCurrent ? NeoBadgeColor.yellow : NeoBadgeColor.coral,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? Colors.white.withValues(alpha: 0.2)
                        : AppColors.darkOutline.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    timeBadge,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            Text(
              event.title,
              style: GoogleFonts.fredoka(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            const SizedBox(height: 4),

            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  timeStr,
                  style: TextStyle(fontSize: 14, color: mutedTextColor),
                ),
                if (event.location?.trim().isNotEmpty == true)
                  Text(
                    event.location!,
                    style: TextStyle(fontSize: 13, color: mutedTextColor),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
