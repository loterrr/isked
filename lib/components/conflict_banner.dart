import 'package:flutter/material.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/domain/engine/schedule_engine.dart';

/// Banner showing schedule conflicts.
class ConflictBanner extends StatelessWidget {
  final List<ScheduleConflict> conflicts;
  final VoidCallback? onTap;

  const ConflictBanner({super.key, required this.conflicts, this.onTap});

  @override
  Widget build(BuildContext context) {
    if (conflicts.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dangerColor = isDark ? AppColors.dangerDark : AppColors.danger;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: dangerColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: dangerColor.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, size: 20, color: dangerColor),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                '${conflicts.length} schedule conflict${conflicts.length > 1 ? 's' : ''} detected',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: dangerColor,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: dangerColor),
          ],
        ),
      ),
    );
  }
}
