import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/data/models/assignment_model.dart';
import 'package:isked/components/neo_brutalist/neo_badge.dart';

/// Standalone deadlines and exams summary widget.
class DeadlinesSummaryWidget extends StatelessWidget {
  final List<AssignmentItem> assignments;
  final VoidCallback? onAddPressed;
  final bool use24h;

  const DeadlinesSummaryWidget({
    super.key,
    required this.assignments,
    this.onAddPressed,
    this.use24h = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final borderColor = isDark ? AppColors.warmCream : AppColors.darkOutline;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    final pendingTasks = assignments.where((a) => !a.isCompleted).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'Deadlines',
                    style: GoogleFonts.fredoka(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(width: 6),
                  NeoBadge(
                    label: '${pendingTasks.length}',
                    color: NeoBadgeColor.coral,
                  ),
                ],
              ),
              if (onAddPressed != null)
                IconButton(
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 22),
                  color: AppColors.coralOrange,
                  tooltip: 'Add deadline',
                  onPressed: onAddPressed,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          if (pendingTasks.isEmpty)
            Text(
              'No pending deadlines',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: mutedColor,
              ),
            )
          else
            Column(
              children: pendingTasks.take(3).map((item) {
                final overdue = item.dueDate.isBefore(DateTime.now());
                final dateStr =
                    '${overdue ? 'Overdue · ' : ''}${DateFormat(use24h ? 'MMM d, HH:mm' : 'MMM d, h:mm a').format(item.dueDate)}';
                return Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.deepNavy : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.type == AssignmentType.exam
                            ? Icons.warning_amber_rounded
                            : Icons.assignment_outlined,
                        size: 16,
                        color: item.type == AssignmentType.exam
                            ? AppColors.coralOrange
                            : AppColors.softBlue,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.title,
                          style: GoogleFonts.fredoka(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          dateStr,
                          textAlign: TextAlign.end,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: overdue ? AppColors.coralOrange : mutedColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
