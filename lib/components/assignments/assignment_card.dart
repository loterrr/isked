import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/data/models/assignment_model.dart';
import 'package:isked/components/neo_brutalist/neo_badge.dart';

class AssignmentCard extends StatelessWidget {
  final AssignmentItem item;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onDelete;

  const AssignmentCard({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  NeoBadgeColor get _badgeColor {
    switch (item.type) {
      case AssignmentType.exam:
        return NeoBadgeColor.coral;
      case AssignmentType.quiz:
        return NeoBadgeColor.purple;
      case AssignmentType.project:
        return NeoBadgeColor.mint;
      case AssignmentType.assignment:
        return NeoBadgeColor.yellow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final borderColor = isDark ? AppColors.warmCream : AppColors.darkOutline;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    final dueDateStr = DateFormat('MMM d, h:mm a').format(item.dueDate);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: borderColor, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: borderColor,
            offset: const Offset(3.0, 3.0),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          // Checkbox
          Checkbox(
            value: item.isCompleted,
            onChanged: onToggle,
            activeColor: AppColors.coralOrange,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),

          // Title & Due Date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: GoogleFonts.fredoka(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                    decoration: item.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.event_outlined, size: 12, color: mutedColor),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Due $dueDateStr',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color:
                              item.dueDate.isBefore(DateTime.now()) &&
                                  !item.isCompleted
                              ? AppColors.danger
                              : mutedColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (item.subjectTitle != null &&
                        item.subjectTitle!.isNotEmpty) ...[
                      Text(
                        ' · ',
                        style: TextStyle(color: mutedColor, fontSize: 12),
                      ),
                      Flexible(
                        child: Text(
                          item.subjectTitle!,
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

          // Type Tag
          NeoBadge(label: item.type.name.toUpperCase(), color: _badgeColor),

          IconButton(
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: mutedColor,
            ),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
