import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/domain/engine/schedule_engine.dart';
import 'package:isked/domain/engine/time_utils.dart';

/// Tactile Neo-Brutalist card showing free time gaps.
class FreeTimeCard extends StatelessWidget {
  final FreeTimeSlot? currentFreeTime;
  final Duration? timeUntilNextClass;
  final bool use24h;

  const FreeTimeCard({
    super.key,
    this.currentFreeTime,
    this.timeUntilNextClass,
    this.use24h = false,
  });

  @override
  Widget build(BuildContext context) {
    if (currentFreeTime == null && timeUntilNextClass == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark
        ? AppColors.tealMint.withValues(alpha: 0.2)
        : AppColors.tealMint;
    final borderColor = isDark ? AppColors.warmCream : AppColors.darkOutline;
    final textColor = isDark ? AppColors.textDark : AppColors.text;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: borderColor, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: borderColor,
            offset: const Offset(3.5, 3.5),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 1.5),
            ),
            child: const Icon(
              Icons.coffee_rounded,
              size: 20,
              color: AppColors.text,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentFreeTime != null ? 'Free Time Right Now' : 'Next Break',
                  style: GoogleFonts.fredoka(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _message(),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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

  String _message() {
    if (timeUntilNextClass != null) {
      return '${TimeUtils.formatDurationHm(timeUntilNextClass!)} until your next class';
    }
    if (currentFreeTime != null) {
      return '${TimeUtils.formatDurationHm(currentFreeTime!.duration)} free';
    }
    return 'Free time';
  }
}
