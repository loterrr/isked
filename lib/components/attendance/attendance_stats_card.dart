import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/providers/attendance_provider.dart';

/// Card showing overall attendance stats (Rate %, Attended count, Absent count, Cancelled count).
class AttendanceStatsCard extends ConsumerWidget {
  final String? entryId; // null = overall stats across all classes

  const AttendanceStatsCard({super.key, this.entryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = entryId == null
        ? ref.watch(attendanceStatsProvider)
        : ref.watch(entryAttendanceStatsProvider(entryId!));

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final bgColor = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final borderColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    if (statsAsync.isLoading)
      return const Padding(
        padding: EdgeInsets.all(16),
        child: LinearProgressIndicator(),
      );
    if (statsAsync.hasError)
      return ListTile(
        title: const Text('Could not load attendance'),
        trailing: TextButton(
          child: const Text('Retry'),
          onPressed: () {
            if (entryId == null) {
              ref.invalidate(attendanceStatsProvider);
            } else {
              ref.invalidate(entryAttendanceStatsProvider(entryId!));
            }
          },
        ),
      );

    final stats = statsAsync.valueOrNull;
    final attended = stats?.attended ?? 0;
    final absent = stats?.absent ?? 0;
    final cancelled = stats?.cancelled ?? 0;
    final rate = stats?.attendanceRate ?? 100.0;
    final totalLogged = stats?.totalLogged ?? 0;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.how_to_reg_rounded,
                    color: AppColors.coralOrange,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Attendance Tracker',
                    style: GoogleFonts.fredoka(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: rate >= 80
                      ? AppColors.tealMint.withValues(alpha: 0.2)
                      : (rate >= 60
                            ? AppColors.brightYellow.withValues(alpha: 0.3)
                            : AppColors.danger.withValues(alpha: 0.2)),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: rate >= 80
                        ? AppColors.tealMint
                        : (rate >= 60
                              ? AppColors.brightYellow
                              : AppColors.danger),
                  ),
                ),
                child: Text(
                  '${rate.toStringAsFixed(0)}% Rate',
                  style: GoogleFonts.fredoka(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: rate >= 80
                        ? (isDark ? AppColors.tealMint : AppColors.tealMint)
                        : (rate >= 60 ? AppColors.text : AppColors.danger),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Stat Pills Row
          Row(
            children: [
              Expanded(
                child: _buildStatTile(
                  icon: Icons.check_circle_rounded,
                  count: attended,
                  label: 'Present',
                  color: AppColors.tealMint,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _buildStatTile(
                  icon: Icons.cancel_rounded,
                  count: absent,
                  label: 'Absent',
                  color: AppColors.danger,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _buildStatTile(
                  icon: Icons.block_rounded,
                  count: cancelled,
                  label: 'No Class',
                  color: AppColors.coralOrange,
                  isDark: isDark,
                ),
              ),
            ],
          ),

          if (totalLogged == 0) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'No attendance logged yet. Tap Present, Absent, or No Class on any class card to log attendance.',
              style: TextStyle(fontSize: 12, color: mutedColor),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatTile({
    required IconData icon,
    required int count,
    required String label,
    required Color color,
    required bool isDark,
  }) {
    final textColor = isDark ? AppColors.textDark : AppColors.text;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                '$count',
                style: GoogleFonts.fredoka(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
