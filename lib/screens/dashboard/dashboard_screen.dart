import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_typography.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/components/next_class_card.dart';
import 'package:isked/components/schedule_event_card.dart';
import 'package:isked/components/free_time_card.dart';
import 'package:isked/components/conflict_banner.dart';
import 'package:isked/components/day_stats_card.dart';
import 'package:isked/components/dashboard/ojt_dashboard_section.dart';
import 'package:isked/components/schedule/schedule_setup_sheet.dart';
import 'package:isked/domain/engine/ojt_engine.dart';
import 'package:isked/domain/engine/schedule_engine.dart';
import 'package:isked/domain/engine/shift_pattern_engine.dart';
import 'package:isked/domain/engine/time_utils.dart';
import 'package:isked/components/empty_state.dart';
import 'package:isked/providers/attendance_provider.dart';
import 'package:isked/providers/engine_providers.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'package:isked/providers/assignment_provider.dart';
import 'package:isked/providers/schedule_providers.dart';
import 'package:isked/services/widget_service.dart';
import 'package:isked/services/notification_service.dart';
import 'package:isked/services/auto_mute_service.dart';
import 'package:isked/components/assignments/assignment_card.dart';
import 'package:isked/components/assignments/add_assignment_modal.dart';
import 'package:isked/components/neo_brutalist/isked_logo.dart';
import 'package:isked/components/attendance/attendance_stats_card.dart';
import 'package:isked/components/neo_brutalist/neo_coach_mark.dart';
import 'package:isked/components/neo_brutalist/skeleton_loader.dart';
import 'package:isked/services/onboarding_service.dart';

/// The main dashboard screen.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(scheduleStateProvider);
    final use24h = ref.watch(use24hProvider);
    final isAutoMute = ref.watch(autoMuteEnabledProvider);
    final now = DateTime.now();

    // Trigger Auto-Mute sound mode transition when class starts or ends
    if (stateAsync.hasValue) {
      AutoMuteService.handleClassTransition(
        isAutoMuteEnabled: isAutoMute,
        currentClass: stateAsync.value!.currentEvent,
      );
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.coralOrange,
          onRefresh: () async {
            try {
              HapticFeedback.lightImpact();
              ref.invalidate(scheduleStateProvider);
              ref.invalidate(allActiveEntriesProvider);
              ref.invalidate(allSchedulesProvider);

              if (!ref.read(assignmentsProvider.notifier).hasLoaded)
                ref.invalidate(assignmentsProvider);
              final entries = await ref.read(allActiveEntriesProvider.future);
              if (!context.mounted) return;
              final engine = ref.read(scheduleEngineProvider);
              final state = engine.computeState(DateTime.now(), entries);

              final notifications = ref.read(notificationServiceProvider);
              await notifications.syncNotifications(state, entries: entries);
              if (ref.read(assignmentsProvider.notifier).hasLoaded) {
                await notifications.syncDeadlineNotifications(
                  ref.read(assignmentsProvider),
                );
              }
              await notifications.scheduleDailyDigest(
                enabled: ref.read(dailyDigestEnabledProvider),
                todayEvents: entries,
              );
              await ref
                  .read(widgetServiceProvider)
                  .syncWidgetState(state, entries: entries, use24h: use24h);
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Could not refresh data or reminders. Try again.',
                    ),
                  ),
                );
              }
              return;
            }

            if (!context.mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Schedule updated!'),
                duration: Duration(milliseconds: 1500),
              ),
            );
          },
          child: stateAsync.when(
            data: (state) => _buildContent(context, ref, state, use24h, now),
            loading: () => ListView(
              padding: const EdgeInsets.all(AppSpacing.screenPaddingH),
              children: const [
                SizedBox(height: AppSpacing.lg),
                NeoSkeletonCard(height: 180, isHero: true),
                SizedBox(height: AppSpacing.lg),
                NeoSkeletonCard(height: 110),
                SizedBox(height: AppSpacing.lg),
                NeoSkeletonCard(height: 90),
              ],
            ),
            error: (e, _) => Center(
              child: EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Unable to Load Dashboard',
                subtitle:
                    'We encountered an issue reading your timetable data.',
                actionLabel: 'Retry',
                isError: true,
                onAction: () => ref.invalidate(allActiveEntriesProvider),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    ScheduleState state,
    bool use24h,
    DateTime now,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;
    final assignments = ref.watch(assignmentsProvider);
    final activeSchedules =
        ref.watch(activeSchedulesProvider).valueOrNull ?? [];
    final allActiveEntries =
        ref.watch(allActiveEntriesProvider).valueOrNull ?? [];
    final allAttendanceLogs =
        ref.watch(allAttendanceLogsProvider).valueOrNull ?? [];
    final allShiftPatterns =
        ref.watch(allShiftPatternsProvider).valueOrNull ?? [];
    final isAutoMute = ref.watch(autoMuteEnabledProvider);
    final activeEntryIds = allActiveEntries.map((e) => e.id).toSet();
    final hasActiveAttendanceLogs = allAttendanceLogs.any(
      (log) => activeEntryIds.contains(log.entryId),
    );

    final currentSchedule = activeSchedules.isNotEmpty
        ? activeSchedules.first
        : null;
    final isOjtMode = OjtEngine.isOjtSchedule(currentSchedule);
    final linkedPatternRow =
        isOjtMode && currentSchedule?.ojtShiftPatternId != null
            ? allShiftPatterns
                .where((p) => p.id == currentSchedule!.ojtShiftPatternId)
                .firstOrNull
            : null;
    final linkedShiftPattern = linkedPatternRow != null
        ? ShiftPatternModel.fromRow(linkedPatternRow)
        : null;
    final semesterBadge = currentSchedule != null && isOjtMode
        ? 'OJT · ${currentSchedule.ojtCompany ?? currentSchedule.title}'
        : (currentSchedule != null &&
                (currentSchedule.term != null ||
                    currentSchedule.academicYear != null)
            ? [
                currentSchedule.term,
                currentSchedule.academicYear,
              ].where((s) => s != null && s.isNotEmpty).join(' · ')
            : (currentSchedule?.title ?? 'Active Schedule'));

    return CustomScrollView(
      slivers: [
        // Header: Greeting + Date + Semester Badge
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPaddingH,
              AppSpacing.xl,
              AppSpacing.screenPaddingH,
              AppSpacing.md,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const IskedCalendarLogo(size: 42),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  TimeUtils.greeting(now),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: mutedColor,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: InkWell(
                                    onTap: () =>
                                        context.push('/schedules/manage'),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.tealMint.withValues(
                                          alpha: isOjtMode ? 0.25 : 0.15,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppColors.tealMint,
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              semesterBadge,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.fredoka(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: isDark
                                                    ? AppColors.tealMint
                                                    : const Color(0xFF00755E),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.swap_horiz_rounded,
                                            size: 13,
                                            color: isDark
                                                ? AppColors.tealMint
                                                : const Color(0xFF00755E),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateFormat('EEEE, MMM d').format(now),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.tabTitle(color: textColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.more_horiz, color: mutedColor, size: 24),
                  onPressed: () => context.push('/schedules/manage'),
                  tooltip: 'Manage Schedules',
                ),
              ],
            ),
          ),
        ),

        // Auto-Mute Active Banner (Academic mode only)
        if (!isOjtMode && isAutoMute && state.currentEvent != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPaddingH,
              ),
              child: Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lavenderPurple.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.lavenderPurple,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.do_not_disturb_on_rounded,
                      size: 18,
                      color: AppColors.lavenderPurple,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Auto-Mute Active — In class: ${state.currentEvent!.title}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.lavenderPurple
                              : const Color(0xFF6B21A8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Conflict Banner (Academic mode)
        if (!isOjtMode && state.conflicts.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPaddingH,
              ),
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: ConflictBanner(conflicts: state.conflicts),
              ),
            ),
          ),

        // Pure OJT Mode Section (Option 3)
        if (isOjtMode && currentSchedule != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPaddingH,
              ),
              child: OjtDashboardSection(
                schedule: currentSchedule,
                entries: allActiveEntries
                    .where((e) => e.scheduleId == currentSchedule.id)
                    .toList(),
                attendanceLogs: allAttendanceLogs,
                shiftPattern: linkedShiftPattern,
              ),
            ),
          )
        else ...[
          // Contextual Hint: First Schedule Creation / AI Scanner
          if (state.hasNoSchedule)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPaddingH,
                  0,
                  AppSpacing.screenPaddingH,
                  AppSpacing.sm,
                ),
                child: const NeoCoachMark(
                  hintKey: OnboardingService.hintDashboardScan,
                  title: 'Set Up Your First Schedule ✦',
                  message: 'Scan your schedule or add classes manually.',
                  badgeText: 'GET STARTED ✦',
                  badgeIcon: Icons.camera_alt_rounded,
                  accentColor: AppColors.coralOrange,
                  arrowPosition: CoachMarkArrowPosition.bottom,
                ),
              ),
            ),

          // Next Class Card (PRIMARY ELEMENT)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPaddingH,
              ),
              child: NextClassCard(
                scheduleState: state,
                use24h: use24h,
                onTap: () {
                  if (state.hasNoSchedule) {
                    _showAddScheduleSheet(context, ref);
                  } else if (state.currentEvent != null) {
                    context.push('/event/${state.currentEvent!.id}');
                  } else if (state.nextEvent != null) {
                    context.push('/event/${state.nextEvent!.id}');
                  } else {
                    _showAddScheduleSheet(context, ref);
                  }
                },
              ),
            ),
          ),

          // Free Time Card
          if (state.currentEvent == null &&
              state.nextEvent != null &&
              state.completedEvents.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPaddingH,
                  AppSpacing.md,
                  AppSpacing.screenPaddingH,
                  0,
                ),
                child: FreeTimeCard(
                  timeUntilNextClass: _timeUntilNext(now, state),
                ),
              ),
            ),
        ],

        // Contextual Hint: First Task / Deadline Creation
        if (!isOjtMode && assignments.isEmpty && !state.hasNoSchedule)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPaddingH,
                AppSpacing.md,
                AppSpacing.screenPaddingH,
                0,
              ),
              child: const NeoCoachMark(
                hintKey: OnboardingService.hintAddTask,
                title: 'Track Exams & Projects ✦',
                message:
                    'Tap "Add Task" to record deadlines and get timely reminder notifications before they are due.',
                badgeText: 'DEADLINES ✦',
                badgeIcon: Icons.assignment_turned_in_rounded,
                accentColor: AppColors.pinkRose,
                arrowPosition: CoachMarkArrowPosition.bottom,
                arrowOffset: 240.0,
              ),
            ),
          ),

        // Deadlines & Tasks Header
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPaddingH,
              AppSpacing.xxl,
              AppSpacing.screenPaddingH,
              AppSpacing.sm,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      isOjtMode ? 'OJT Deliverables' : 'Exams & Deadlines',
                      style: GoogleFonts.fredoka(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    if (assignments.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.coralOrange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${assignments.where((a) => !a.isCompleted).length}',
                          style: GoogleFonts.fredoka(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                TextButton.icon(
                  onPressed: () {
                    AddAssignmentModal.show(
                      context,
                      onSave: (item) => ref
                          .read(assignmentsProvider.notifier)
                          .addAssignment(item),
                    );
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Task'),
                ),
              ],
            ),
          ),
        ),

        // Deadlines & Tasks List
        if (assignments.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPaddingH,
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.deepNavySurface
                      : AppColors.creamSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(color: outlineColor, width: 2),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.assignment_outlined,
                      size: 20,
                      color: AppColors.coralOrange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        ref.read(assignmentsProvider.notifier).loadError ??
                            (ref.read(assignmentsProvider.notifier).hasLoaded
                                ? 'No upcoming exams or deadlines. Tap Add Task to add one!'
                                : 'Loading tasks…'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: mutedColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPaddingH,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = assignments[index];
                return AssignmentCard(
                  item: item,
                  onToggle: (_) {
                    AppErrors.run(
                      context,
                      'update task',
                      () => ref
                          .read(assignmentsProvider.notifier)
                          .toggleComplete(item.id),
                    );
                  },
                  onDelete: () async {
                    final notifier = ref.read(assignmentsProvider.notifier);
                    final deletedItem = item;
                    final deleted = await AppErrors.run(
                      context,
                      'delete task',
                      () => notifier.deleteAssignment(item.id),
                    );
                    if (!deleted || !context.mounted) return;
                    HapticFeedback.mediumImpact();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Deleted "${deletedItem.title}"'),
                        action: SnackBarAction(
                          label: 'UNDO',
                          textColor: AppColors.brightYellow,
                          onPressed: () {
                            AppErrors.run(
                              context,
                              'restore task',
                              () => notifier.restoreAssignment(deletedItem),
                            );
                          },
                        ),
                      ),
                    );
                  },
                );
              }, childCount: assignments.length),
            ),
          ),

        // Today's Schedule Header (Academic mode)
        if (!isOjtMode && state.todayEvents.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPaddingH,
                AppSpacing.xxl,
                AppSpacing.screenPaddingH,
                AppSpacing.md,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Today',
                    style: GoogleFonts.fredoka(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/schedule'),
                    child: const Text('View all'),
                  ),
                ],
              ),
            ),
          ),

        // Today's Events List (Academic mode)
        if (!isOjtMode && state.todayEvents.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPaddingH,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final event = state.todayEvents[index];
                final isCurrent = state.currentEvent?.id == event.id;

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: ScheduleEventCard(
                    event: event,
                    use24h: use24h,
                    isCurrent: isCurrent,
                    dateStr: DateFormat('yyyy-MM-dd').format(now),
                    onTap: () => context.push('/event/${event.id}'),
                  ),
                );
              }, childCount: state.todayEvents.length),
            ),
          ),

        // Attendance Stats Card (Academic mode, only when active schedules have logs)
        if (!isOjtMode && hasActiveAttendanceLogs)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPaddingH,
                AppSpacing.lg,
                AppSpacing.screenPaddingH,
                0,
              ),
              child: const AttendanceStatsCard(),
            ),
          ),

        // Day Stats (Academic mode)
        if (!isOjtMode && state.dayStats.classCount > 0)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPaddingH,
                AppSpacing.lg,
                AppSpacing.screenPaddingH,
                AppSpacing.xxl,
              ),
              child: DayStatsCard(stats: state.dayStats),
            ),
          ),

        // Bottom padding
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.massive)),
      ],
    );
  }

  Duration? _timeUntilNext(DateTime now, ScheduleState state) {
    if (state.nextEvent == null) return null;
    final target = TimeUtils.todayAt(state.nextEvent!.startTime, now);
    final diff = target.difference(now);
    return diff.isNegative ? null : diff;
  }

  void _showAddScheduleSheet(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final bgColor = isDark ? AppColors.deepNavySurface : AppColors.creamSurface;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(AppSpacing.screenPaddingH),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: outlineColor, width: 2.5),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color:
                        (isDark ? AppColors.textMutedDark : AppColors.textMuted)
                            .withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                'Add to Your Schedule',
                style: GoogleFonts.fredoka(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose what you want to add:',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              _buildAddOption(
                ctx,
                icon: Icons.camera_alt_rounded,
                title: 'Scan a Photo',
                subtitle: 'Read classes from a schedule photo or screenshot.',
                color: AppColors.coralOrange,
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/import/scan');
                },
              ),
              const SizedBox(height: 12),
              _buildAddOption(
                ctx,
                icon: Icons.work_rounded,
                title: 'OJT / Internship Setup',
                subtitle: 'Set required hours, break time, and work days.',
                color: AppColors.tealMint,
                onTap: () {
                  Navigator.pop(ctx);
                  showScheduleSetupSheet(context, initialType: 'ojt');
                },
              ),
              const SizedBox(height: 12),
              _buildAddOption(
                ctx,
                icon: Icons.edit_calendar_rounded,
                title: 'Add a Class',
                subtitle: 'Add a single class to your schedule.',
                color: AppColors.tealMint,
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/event/new');
                },
              ),
              const SizedBox(height: 12),
              _buildAddOption(
                ctx,
                icon: Icons.assignment_outlined,
                title: 'Add a Task',
                subtitle: 'Track exams, projects, and homework.',
                color: AppColors.pinkRose,
                onTap: () {
                  Navigator.pop(ctx);
                  AddAssignmentModal.show(
                    context,
                    onSave: (item) => ref
                        .read(assignmentsProvider.notifier)
                        .addAssignment(item),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final outlineColor = isDark ? AppColors.warmCream : AppColors.darkOutline;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.deepNavy : Colors.white,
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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color, width: 1.5),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.fredoka(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: mutedColor),
            ],
          ),
        ),
      ),
    );
  }
}
