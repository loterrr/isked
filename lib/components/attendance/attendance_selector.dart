import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/providers/attendance_provider.dart';
import 'package:isked/providers/database_provider.dart';

/// 3-option toggle button component for marking class attendance (Attended, Absent, Cancelled).
class AttendanceSelector extends ConsumerWidget {
  final String entryId;
  final String dateStr; // "YYYY-MM-DD"
  final bool compact;

  const AttendanceSelector({
    super.key,
    required this.entryId,
    required this.dateStr,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(attendanceForDateProvider(dateStr));
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (logsAsync.isLoading)
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    if (logsAsync.hasError)
      return TextButton.icon(
        onPressed: () => ref.invalidate(attendanceForDateProvider(dateStr)),
        icon: const Icon(Icons.refresh, size: 18),
        label: const Text('Retry attendance'),
      );

    final logs = logsAsync.valueOrNull ?? [];
    final currentLog = logs.cast<dynamic>().firstWhere(
      (l) => l.entryId == entryId,
      orElse: () => null,
    );
    final currentStatus = currentLog?.status;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 4 : 6,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withValues(alpha: 0.2)
            : AppColors.textMuted.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildChip(
            context: context,
            ref: ref,
            statusKey: 'attended',
            label: 'Present',
            shortLabel: 'Present',
            icon: Icons.check_circle_rounded,
            activeColor: AppColors.tealMint,
            isSelected: currentStatus == 'attended',
            isDark: isDark,
          ),
          SizedBox(width: compact ? 2 : 6),
          _buildChip(
            context: context,
            ref: ref,
            statusKey: 'absent',
            label: 'Absent',
            shortLabel: 'Absent',
            icon: Icons.cancel_rounded,
            activeColor: AppColors.danger,
            isSelected: currentStatus == 'absent',
            isDark: isDark,
          ),
          SizedBox(width: compact ? 2 : 6),
          _buildChip(
            context: context,
            ref: ref,
            statusKey: 'cancelled',
            label: 'No Class',
            shortLabel: 'No Class',
            icon: Icons.block_rounded,
            activeColor: AppColors.coralOrange,
            isSelected: currentStatus == 'cancelled',
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required BuildContext context,
    required WidgetRef ref,
    required String statusKey,
    required String label,
    required String shortLabel,
    required IconData icon,
    required Color activeColor,
    required bool isSelected,
    required bool isDark,
  }) {
    final textColor = isSelected
        ? Colors.white
        : (isDark ? AppColors.textMutedDark : AppColors.textMuted);

    return InkWell(
      onTap: () async {
        await AppErrors.run(context, 'save changes', () async {
          await ref
              .read(attendanceDaoProvider)
              .logAttendance(entryId, dateStr, statusKey);
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 12,
          vertical: compact ? 4 : 6,
        ),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: compact ? 12 : 15, color: textColor),
            const SizedBox(width: 3),
            Text(
              compact ? shortLabel : label,
              style: TextStyle(
                fontSize: compact ? 10.5 : 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
