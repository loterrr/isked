import 'package:flutter/material.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/domain/engine/schedule_engine.dart';
import 'package:isked/domain/engine/time_utils.dart';

/// Today's statistics: class count, scheduled time, free time.
class DayStatsCard extends StatelessWidget {
  final DayStats stats;

  const DayStatsCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    if (stats.classCount == 0) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final bgColor = isDark ? AppColors.surfaceDark : AppColors.surface;
    final borderColor = isDark ? AppColors.borderDark : AppColors.border;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Today's Summary",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                value: '${stats.classCount}',
                label: stats.classCount == 1 ? 'Class' : 'Classes',
                color: textColor,
                labelColor: mutedColor,
              ),
              Container(width: 1, height: 32, color: borderColor),
              _StatItem(
                value: TimeUtils.formatDurationHm(stats.scheduledTime),
                label: 'Class Time',
                color: textColor,
                labelColor: mutedColor,
              ),
              Container(width: 1, height: 32, color: borderColor),
              _StatItem(
                value: TimeUtils.formatDurationHm(stats.freeTime),
                label: 'Breaks',
                color: textColor,
                labelColor: mutedColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final Color labelColor;

  const _StatItem({
    required this.value,
    required this.label,
    required this.color,
    required this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 11, color: labelColor)),
      ],
    );
  }
}
