import 'package:isked/components/error_state.dart';
import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/components/schedule/schedule_setup_sheet.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/ojt_engine.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/schedule_providers.dart';

enum ScheduleTabFilter { active, archived, all }

/// Screen to list, activate/deactivate, archive, and delete academic schedules.
class ManageSchedulesScreen extends ConsumerStatefulWidget {
  const ManageSchedulesScreen({super.key});

  @override
  ConsumerState<ManageSchedulesScreen> createState() =>
      _ManageSchedulesScreenState();
}

class _ManageSchedulesScreenState extends ConsumerState<ManageSchedulesScreen> {
  ScheduleTabFilter _currentTab = ScheduleTabFilter.active;

  @override
  Widget build(BuildContext context) {
    final schedulesAsync = ref.watch(allSchedulesProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;
    final cardBg = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;

    return Scaffold(
      backgroundColor: isDark ? AppColors.deepNavy : AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Schedules',
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        iconTheme: IconThemeData(color: textColor),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: textColor),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/schedule');
            }
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createSchedule(context, ref),
        backgroundColor: AppColors.coralOrange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'New schedule',
          style: GoogleFonts.fredoka(fontWeight: FontWeight.w700),
        ),
      ),
      body: schedulesAsync.when(
        data: (schedules) {
          final activeSchedules = schedules.where((s) => s.isActive).toList();
          final archivedSchedules = schedules
              .where((s) => !s.isActive)
              .toList();

          final displayedSchedules = switch (_currentTab) {
            ScheduleTabFilter.active => activeSchedules,
            ScheduleTabFilter.archived => archivedSchedules,
            ScheduleTabFilter.all => schedules,
          };

          return Column(
            children: [
              // Segmented Tab Filter Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPaddingH,
                  vertical: AppSpacing.sm,
                ),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.deepNavySurface : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: outlineColor, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: outlineColor,
                        offset: const Offset(3, 3),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _buildTabButton(
                        label: 'Active (${activeSchedules.length})',
                        tab: ScheduleTabFilter.active,
                        icon: Icons.check_circle_outline_rounded,
                        isDark: isDark,
                        outlineColor: outlineColor,
                      ),
                      _buildTabButton(
                        label: 'Paused (${archivedSchedules.length})',
                        tab: ScheduleTabFilter.archived,
                        icon: Icons.archive_outlined,
                        isDark: isDark,
                        outlineColor: outlineColor,
                      ),
                      _buildTabButton(
                        label: 'All (${schedules.length})',
                        tab: ScheduleTabFilter.all,
                        icon: Icons.folder_open_rounded,
                        isDark: isDark,
                        outlineColor: outlineColor,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              // Content List
              Expanded(
                child: displayedSchedules.isEmpty
                    ? _buildEmptyState(
                        isDark,
                        textColor,
                        mutedColor,
                        outlineColor,
                        cardBg,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(
                          AppSpacing.screenPaddingH,
                        ),
                        itemCount: displayedSchedules.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final schedule = displayedSchedules[index];
                          return _ScheduleListItem(
                            schedule: schedule,
                            isDark: isDark,
                            outlineColor: outlineColor,
                            cardBg: cardBg,
                            onTap: () =>
                                context.push('/schedules/${schedule.id}'),
                            onToggleArchive: () async {
                              await AppErrors.run(
                                context,
                                'save changes',
                                () async {
                                  final willBeActive = !schedule.isActive;
                                  await ref
                                      .read(scheduleDaoProvider)
                                      .toggleActive(schedule.id, willBeActive);
                                  HapticFeedback.mediumImpact();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          willBeActive
                                              ? 'Activated "${schedule.title}"'
                                              : 'Paused "${schedule.title}"',
                                        ),
                                        backgroundColor: willBeActive
                                            ? AppColors.tealMint
                                            : AppColors.deepNavy,
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                            onDelete: () =>
                                _confirmDelete(context, ref, schedule),
                            onAddEvent: () =>
                                context.push('/event/new/${schedule.id}'),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => AppErrorState(
          message: 'Could not load schedules.',
          onRetry: () => ref.invalidate(allSchedulesProvider),
        ),
      ),
    );
  }

  Widget _buildTabButton({
    required String label,
    required ScheduleTabFilter tab,
    required IconData icon,
    required bool isDark,
    required Color outlineColor,
  }) {
    final isSelected = _currentTab == tab;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _currentTab = tab);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (tab == ScheduleTabFilter.active
                      ? AppColors.tealMint
                      : (tab == ScheduleTabFilter.archived
                            ? AppColors.brightYellow
                            : AppColors.pinkRose))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(color: AppColors.darkOutline, width: 1.5)
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected
                    ? AppColors.darkOutline
                    : (isDark ? AppColors.textMutedDark : AppColors.textMuted),
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: GoogleFonts.fredoka(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.darkOutline
                      : (isDark
                            ? AppColors.textMutedDark
                            : AppColors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    bool isDark,
    Color textColor,
    Color mutedColor,
    Color outlineColor,
    Color cardBg,
  ) {
    final String title;
    final String subtitle;
    final IconData icon;

    switch (_currentTab) {
      case ScheduleTabFilter.active:
        title = 'No active schedules';
        subtitle = 'Scan a schedule or activate a saved one.';
        icon = Icons.calendar_today_rounded;
        break;
      case ScheduleTabFilter.archived:
        title = 'No paused schedules';
        subtitle =
            'Paused schedules are kept here. Activate one to show its classes again.';
        icon = Icons.archive_outlined;
        break;
      case ScheduleTabFilter.all:
        title = 'No schedules';
        subtitle = 'Create or scan your first schedule.';
        icon = Icons.folder_open_rounded;
        break;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: outlineColor, width: 2),
            boxShadow: [
              BoxShadow(color: outlineColor, offset: const Offset(3, 3)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: AppColors.coralOrange),
              const SizedBox(height: 12),
              Text(
                title,
                style: GoogleFonts.fredoka(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: mutedColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createSchedule(BuildContext context, WidgetRef ref) async {
    await showScheduleSetupSheet(context);
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Schedule schedule) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Delete schedule',
          style: GoogleFonts.fredoka(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Delete "${schedule.title}" and all its recorded classes?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await AppErrors.run(context, 'delete record', () async {
                Navigator.pop(ctx);
                await ref.read(scheduleDaoProvider).deleteSchedule(schedule.id);

                ref.invalidate(allActiveEntriesProvider);
                ref.invalidate(allSchedulesProvider);
                ref.invalidate(activeSchedulesProvider);

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Deleted "${schedule.title}"')),
                  );
                }
              });
            },
            child: Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}

class _ScheduleListItem extends StatelessWidget {
  final Schedule schedule;
  final bool isDark;
  final Color outlineColor;
  final Color cardBg;
  final VoidCallback onTap;
  final VoidCallback onToggleArchive;
  final VoidCallback onDelete;
  final VoidCallback onAddEvent;

  const _ScheduleListItem({
    required this.schedule,
    required this.isDark,
    required this.outlineColor,
    required this.cardBg,
    required this.onTap,
    required this.onToggleArchive,
    required this.onDelete,
    required this.onAddEvent,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    final isOjt = OjtEngine.isOjtSchedule(schedule);
    final termBadge = isOjt
        ? [
            'OJT',
            if (schedule.ojtCompany != null) schedule.ojtCompany,
            if (schedule.ojtRequiredMinutes != null)
              '${OjtEngine.formatMinutesAsHours(schedule.ojtRequiredMinutes!)} goal',
          ].join(' • ')
        : [
            'Academic',
            schedule.term,
            schedule.academicYear,
          ].where((s) => s != null && s.isNotEmpty).join(' • ');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: outlineColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: outlineColor,
              offset: const Offset(3, 3),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              schedule.title,
                              style: GoogleFonts.fredoka(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: schedule.isActive
                                    ? textColor
                                    : mutedColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: mutedColor,
                          ),
                        ],
                      ),
                      if (termBadge.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: schedule.isActive
                                ? AppColors.tealMint.withValues(alpha: 0.2)
                                : outlineColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: schedule.isActive
                                  ? AppColors.tealMint
                                  : outlineColor.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            termBadge,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: schedule.isActive
                                  ? (isDark
                                        ? AppColors.tealMint
                                        : const Color(0xFF00755E))
                                  : mutedColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Status Badge (Active vs Archived)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: schedule.isActive
                        ? AppColors.tealMint
                        : AppColors.brightYellow,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.darkOutline,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        schedule.isActive
                            ? Icons.check_circle_rounded
                            : Icons.archive_rounded,
                        size: 12,
                        color: AppColors.darkOutline,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        schedule.isActive ? 'ACTIVE' : 'PAUSED',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkOutline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.md),

            // Action Buttons Row
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: onToggleArchive,
                  icon: Icon(
                    schedule.isActive
                        ? Icons.archive_outlined
                        : Icons.unarchive_outlined,
                    size: 16,
                  ),
                  label: Text(schedule.isActive ? 'Pause' : 'Activate'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textColor,
                    side: BorderSide(
                      color: outlineColor.withValues(alpha: 0.5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (schedule.isActive)
                  ElevatedButton.icon(
                    onPressed: onAddEvent,
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: Text(
                      OjtEngine.isOjtSchedule(schedule)
                          ? 'Add Duty'
                          : 'Add Class',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.coralOrange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                  ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: isDark ? AppColors.dangerDark : AppColors.danger,
                  ),
                  onPressed: onDelete,
                  tooltip: 'Delete',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
