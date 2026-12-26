import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_typography.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/time_utils.dart';
import 'package:isked/providers/schedule_providers.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'package:intl/intl.dart';
import 'package:isked/components/empty_state.dart';
import 'package:isked/components/export/export_schedule_modal.dart';
import 'package:isked/components/widgets/weekly_calendar_widget.dart';
import 'package:isked/components/attendance/attendance_selector.dart';

import 'package:isked/components/schedule/weekly_timetable_grid.dart';
import 'package:isked/components/neo_brutalist/neo_coach_mark.dart';
import 'package:isked/components/neo_brutalist/skeleton_loader.dart';
import 'package:isked/services/onboarding_service.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  late int _selectedDay; // 1=Mon..7=Sun
  bool _isGridView = false;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now().weekday;
    _selectedDay = today;
  }

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(allActiveEntriesProvider);
    final use24h = ref.watch(use24hProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;
    final allEntries = entriesAsync.valueOrNull ?? [];
    final activeSchedules = ref.watch(activeSchedulesProvider).valueOrNull;
    final isOjtMode = ref.watch(isOjtModeProvider);
    final exportTitle = activeSchedules?.length == 1
        ? activeSchedules!.single.title
        : (isOjtMode ? 'My OJT Schedule' : 'My Schedule');

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/event/new'),
        backgroundColor: isDark ? AppColors.primaryDark : AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          isOjtMode ? 'Add Duty' : 'Add Class',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPaddingH,
                AppSpacing.lg,
                AppSpacing.screenPaddingH,
                AppSpacing.sm,
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Text(
                    isOjtMode ? 'Duty Timetable' : 'Schedule',
                    style: AppTypography.tabTitle(color: textColor),
                  ),
                  Row(
                    children: [
                      // View Mode Toggle (List ↔ Grid)
                      Container(
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.deepNavySurface
                              : AppColors.creamSurface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: outlineColor, width: 1.5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: () => setState(() => _isGridView = false),
                              borderRadius: const BorderRadius.horizontal(
                                left: Radius.circular(8),
                              ),
                              child: Container(
                                constraints: const BoxConstraints(
                                  minWidth: 44,
                                  minHeight: 44,
                                ),
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: !_isGridView
                                      ? AppColors.coralOrange
                                      : Colors.transparent,
                                  borderRadius: const BorderRadius.horizontal(
                                    left: Radius.circular(8),
                                  ),
                                ),
                                child: Icon(
                                  Icons.view_agenda_outlined,
                                  size: 18,
                                  color: !_isGridView
                                      ? Colors.white
                                      : mutedColor,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => setState(() => _isGridView = true),
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(8),
                              ),
                              child: Container(
                                constraints: const BoxConstraints(
                                  minWidth: 44,
                                  minHeight: 44,
                                ),
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _isGridView
                                      ? AppColors.coralOrange
                                      : Colors.transparent,
                                  borderRadius: const BorderRadius.horizontal(
                                    right: Radius.circular(8),
                                  ),
                                ),
                                child: Icon(
                                  Icons.grid_view_rounded,
                                  size: 18,
                                  color: _isGridView
                                      ? Colors.white
                                      : mutedColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      PopupMenuButton<String>(
                        icon: Icon(Icons.more_horiz, color: mutedColor),
                        tooltip: 'More',
                        onSelected: (value) {
                          switch (value) {
                            case 'export':
                              if (allEntries.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'No active schedule entries to export',
                                    ),
                                  ),
                                );
                                return;
                              }
                              ExportScheduleModal.show(
                                context,
                                entries: allEntries,
                                scheduleTitle: exportTitle,
                                use24h: use24h,
                              );
                            case 'manage':
                              context.push('/schedules/manage');
                            case 'patterns':
                              context.push('/schedule/patterns');
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'export',
                            child: ListTile(
                              leading: Icon(Icons.file_download_outlined),
                              title: Text('Save as Image'),
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'manage',
                            child: ListTile(
                              leading: Icon(Icons.swap_horiz_rounded),
                              title: Text('Switch Schedule'),
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'patterns',
                            child: ListTile(
                              leading: Icon(Icons.repeat_rounded),
                              title: Text('Rotating Work Shifts'),
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (_isGridView) ...[
              // Full Traditional Weekly Timetable Matrix View
              Expanded(
                child: WeeklyTimetableGrid(entries: allEntries, use24h: use24h),
              ),
            ] else ...[
              // Contextual Hint: Matrix Grid & Export
              if (allEntries.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPaddingH,
                    0,
                    AppSpacing.screenPaddingH,
                    AppSpacing.xs,
                  ),
                  child: const NeoCoachMark(
                    hintKey: OnboardingService.hintTimetableGrid,
                    title: 'Weekly Grid & Image Export',
                    message:
                        'Switch to the full weekly grid view, or save your schedule as a printable image.',
                    badgeText: 'VIEW & SAVE',
                    badgeIcon: Icons.grid_view_rounded,
                    accentColor: AppColors.tealMint,
                    arrowPosition: CoachMarkArrowPosition.top,
                    arrowOffset: 240.0,
                  ),
                ),

              const SizedBox(height: AppSpacing.sm),

              // Weekly Calendar Strip Widget
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPaddingH,
                ),
                child: WeeklyCalendarWidget(
                  selectedDayOfWeek: _selectedDay,
                  daysWithClasses: allEntries.map((e) => e.dayOfWeek).toSet(),
                  onDaySelected: (day) {
                    setState(() {
                      _selectedDay = day;
                    });
                  },
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Content List
              Expanded(
                child: entriesAsync.when(
                  data: (entries) => _buildDayTimeline(entries, use24h, isDark),
                  loading: () => ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPaddingH,
                    ),
                    children: const [
                      NeoSkeletonCard(height: 95),
                      SizedBox(height: AppSpacing.md),
                      NeoSkeletonCard(height: 95),
                      SizedBox(height: AppSpacing.md),
                      NeoSkeletonCard(height: 95),
                    ],
                  ),
                  error: (e, _) => Center(
                    child: EmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'Could Not Load Schedule',
                      subtitle:
                          'An error occurred while retrieving schedule entries.',
                      actionLabel: 'Retry',
                      isError: true,
                      onAction: () => ref.invalidate(allActiveEntriesProvider),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDayTimeline(
    List<ScheduleEntry> allEntries,
    bool use24h,
    bool isDark,
  ) {
    final dayEntries =
        allEntries.where((e) => e.dayOfWeek == _selectedDay).toList()..sort(
          (a, b) => TimeUtils.timeStringToMinutes(
            a.startTime,
          ).compareTo(TimeUtils.timeStringToMinutes(b.startTime)),
        );

    if (dayEntries.isEmpty) {
      if (allEntries.isEmpty) {
        return EmptyState(
          icon: Icons.calendar_today_outlined,
          title: 'No Active Schedules',
          subtitle:
              'Scan a photo of your schedule or add your classes manually to get started.',
          badgeText: 'GET STARTED',
          accentColor: AppColors.coralOrange,
          actionLabel: 'Scan or Import Schedule',
          onAction: () => context.go('/import'),
          secondaryActionLabel: '+ Add Class Manually',
          onSecondaryAction: () => context.push('/event/new'),
        );
      }
      return EmptyState(
        icon: Icons.event_busy_rounded,
        title: 'No Classes on ${TimeUtils.dayName(_selectedDay)}',
        subtitle:
            'You have no classes scheduled for today. Enjoy your study or free time!',
        badgeText: 'FREE DAY ✦',
        accentColor: AppColors.tealMint,
        actionLabel: '+ Add Class for ${TimeUtils.dayName(_selectedDay)}',
        onAction: () => context.push('/event/new'),
      );
    }

    final textColor = isDark ? AppColors.textDark : AppColors.text;

    // Calculate total scheduled time
    int totalMinutes = 0;
    for (var e in dayEntries) {
      totalMinutes +=
          TimeUtils.timeStringToMinutes(e.endTime) -
          TimeUtils.timeStringToMinutes(e.startTime);
    }
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    final timeStr = hours > 0 ? '${hours}h ${mins}m' : '${mins}m';

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPaddingH,
      ),
      children: [
        // Today Summary
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: Text(
            '${TimeUtils.dayName(_selectedDay)} · ${dayEntries.length} classes · $timeStr scheduled',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),

        // Timeline
        ...dayEntries.map(
          (event) => _buildTimelineEvent(event, use24h, isDark),
        ),

        const SizedBox(height: AppSpacing.massive),
      ],
    );
  }

  Widget _buildTimelineEvent(ScheduleEntry event, bool use24h, bool isDark) {
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final bgColor = isDark ? AppColors.surfaceDark : AppColors.surface;
    final borderColor = isDark ? AppColors.borderDark : AppColors.border;

    final now = DateTime.now();
    final isToday = now.weekday == _selectedDay;
    final endMinutes = TimeUtils.timeStringToMinutes(event.endTime);
    final currentMinutes = now.hour * 60 + now.minute;
    final isPast = isToday && (endMinutes < currentMinutes);
    final isCurrent =
        isToday &&
        (TimeUtils.timeStringToMinutes(event.startTime) <= currentMinutes) &&
        (endMinutes >= currentMinutes);

    // Calculate target date for selected day
    final currentMonday = now.subtract(Duration(days: now.weekday - 1));
    final targetDate = currentMonday.add(Duration(days: _selectedDay - 1));
    final dateStr = DateFormat('yyyy-MM-dd').format(targetDate);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time Column
          SizedBox(
            width: 56,
            child: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                TimeUtils.formatTimeDisplay(event.startTime, use24h: use24h),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isPast ? mutedColor : textColor,
                ),
              ),
            ),
          ),

          // Event Card
          Expanded(
            child: GestureDetector(
              onTap: () => context.push('/event/${event.id}'),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.cardPadding),
                decoration: BoxDecoration(
                  color: isPast
                      ? (isDark
                            ? AppColors.primarySoftDark.withValues(alpha: 0.5)
                            : AppColors.primarySoft)
                      : bgColor,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(
                    color: isCurrent
                        ? AppColors.primary
                        : (isPast ? Colors.transparent : borderColor),
                    width: isCurrent ? 2 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            event.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isPast ? mutedColor : textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _subtitle(event, use24h),
                      style: TextStyle(fontSize: 14, color: mutedColor),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Align(
                      alignment: Alignment.centerRight,
                      child: AttendanceSelector(
                        entryId: event.id,
                        dateStr: dateStr,
                        compact: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _subtitle(ScheduleEntry event, bool use24h) {
    final time = TimeUtils.formatTimeRange(
      event.startTime,
      event.endTime,
      use24h: use24h,
    );
    if (event.location != null && event.location!.isNotEmpty) {
      return '$time · ${event.location}';
    }
    return time;
  }
}
