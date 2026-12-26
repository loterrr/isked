import 'package:isked/components/error_state.dart';
import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' show Value;
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/ojt_engine.dart';
import 'package:isked/domain/engine/time_utils.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'package:isked/providers/schedule_providers.dart';

/// Screen to view, edit title, and manage entries of a specific schedule.
class ScheduleDetailScreen extends ConsumerWidget {
  final String scheduleId;

  const ScheduleDetailScreen({super.key, required this.scheduleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final use24h = ref.watch(use24hProvider);
    final schedulesAsync = ref.watch(allSchedulesProvider);
    final entriesAsync = ref.watch(scheduleEntriesProvider(scheduleId));

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final bgColor = isDark ? AppColors.surfaceDark : AppColors.surface;
    final borderColor = isDark ? AppColors.borderDark : AppColors.border;

    if (schedulesAsync.hasError)
      return Scaffold(
        appBar: AppBar(title: const Text('Schedule')),
        body: AppErrorState(
          message: 'Could not load this schedule.',
          onRetry: () => ref.invalidate(allSchedulesProvider),
        ),
      );
    if (!schedulesAsync.hasValue)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final schedule = schedulesAsync.value!
        .where((s) => s.id == scheduleId)
        .firstOrNull;
    if (schedule == null)
      return Scaffold(
        appBar: AppBar(title: const Text('Schedule')),
        body: const Center(child: Text('This schedule no longer exists.')),
      );

    final isOjt = OjtEngine.isOjtSchedule(schedule);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          schedule.title,
          style: TextStyle(color: textColor, fontWeight: FontWeight.w700),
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
        actions: [
          IconButton(
            icon: Icon(Icons.edit_rounded, color: textColor),
            onPressed: () => _renameSchedule(context, ref, schedule),
            tooltip: 'Rename Schedule',
          ),
          IconButton(
            icon: Icon(
              Icons.delete_outline_rounded,
              color: isDark ? AppColors.dangerDark : AppColors.danger,
            ),
            onPressed: () => _confirmDeleteSchedule(context, ref, schedule),
            tooltip: 'Delete Schedule',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/event/new/$scheduleId'),
        backgroundColor: isDark ? AppColors.primaryDark : AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          isOjt ? 'Add Duty' : 'Add Class',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card with info & toggle
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPaddingH),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  schedule.title,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: textColor,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                onPressed: () =>
                                    _renameSchedule(context, ref, schedule),
                                tooltip: 'Rename',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            isOjt
                                ? [
                                    if (schedule.ojtCompany != null)
                                      schedule.ojtCompany,
                                    if (schedule.ojtRequiredMinutes != null)
                                      '${OjtEngine.formatMinutesAsHours(schedule.ojtRequiredMinutes!)} goal',
                                    '${entriesAsync.valueOrNull?.length ?? 0} shifts',
                                  ].join(' · ')
                                : '${entriesAsync.valueOrNull?.length ?? 0} classes in this schedule',
                            style: TextStyle(fontSize: 13, color: mutedColor),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Column(
                      children: [
                        Text(
                          schedule.isActive ? 'Active' : 'Inactive',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: schedule.isActive
                                ? AppColors.tealMint
                                : mutedColor,
                          ),
                        ),
                        Switch(
                          value: schedule.isActive,
                          onChanged: (val) async {
                            await AppErrors.run(
                              context,
                              'save changes',
                              () async {
                                await ref
                                    .read(scheduleDaoProvider)
                                    .toggleActive(scheduleId, val);
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPaddingH,
              ),
              child: Text(
                isOjt ? 'DUTY SHIFTS' : 'CLASSES & EVENTS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: mutedColor,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            Expanded(
              child: entriesAsync.when(
                data: (entries) {
                  if (entries.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.event_note_rounded,
                            size: 56,
                            color: mutedColor.withValues(alpha: 0.4),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'No classes in this schedule',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Tap "+ Add Class" to add classes manually',
                            style: TextStyle(fontSize: 14, color: mutedColor),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPaddingH,
                      vertical: AppSpacing.sm,
                    ),
                    itemCount: entries.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return _EntryListItem(
                        entry: entry,
                        use24h: use24h,
                        isDark: isDark,
                        onTap: () => context.push('/event/${entry.id}/edit'),
                        onDelete: () =>
                            _confirmDeleteEntry(context, ref, entry),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => AppErrorState(
                  message: 'Could not load schedules.',
                  onRetry: () =>
                      ref.invalidate(scheduleEntriesProvider(scheduleId)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _renameSchedule(BuildContext context, WidgetRef ref, Schedule schedule) {
    final isOjt = OjtEngine.isOjtSchedule(schedule);
    final controller = TextEditingController(text: schedule.title);
    final companyController = TextEditingController(
      text: schedule.ojtCompany ?? '',
    );
    final roleController = TextEditingController(text: schedule.ojtRole ?? '');
    final supervisorController = TextEditingController(
      text: schedule.ojtSupervisor ?? '',
    );
    final reqHoursController = TextEditingController(
      text: schedule.ojtRequiredMinutes != null
          ? (schedule.ojtRequiredMinutes! / 60).toStringAsFixed(0)
          : '486',
    );
    final offsetHoursController = TextEditingController(
      text: schedule.ojtCompletedOffsetMinutes != null
          ? (schedule.ojtCompletedOffsetMinutes! / 60).toStringAsFixed(0)
          : '0',
    );
    final breakMinutesController = TextEditingController(
      text: (schedule.ojtBreakMinutes ?? 60).toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isOjt ? 'Edit OJT Schedule' : 'Rename Schedule'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: const InputDecoration(labelText: 'Schedule title'),
                autofocus: true,
                textCapitalization: TextCapitalization.words,
              ),
              if (isOjt) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: companyController,
                  decoration: const InputDecoration(labelText: 'Company / Site'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: roleController,
                  decoration: const InputDecoration(labelText: 'Role / Position'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: supervisorController,
                  decoration: const InputDecoration(labelText: 'Supervisor'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: reqHoursController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Required Hours',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: offsetHoursController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Hours Already Done',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: breakMinutesController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Lunch / Break Time (minutes)',
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await AppErrors.run(context, 'save changes', () async {
                final newTitle = controller.text.trim();
                if (newTitle.isEmpty) return;
                final reqMins = isOjt
                    ? ((double.tryParse(reqHoursController.text.trim()) ?? 486) *
                              60)
                          .round()
                          .clamp(60, 1000000)
                    : schedule.ojtRequiredMinutes;
                final offMins = isOjt
                    ? ((double.tryParse(offsetHoursController.text.trim()) ??
                                  0) *
                              60)
                          .round()
                          .clamp(0, 1000000)
                    : schedule.ojtCompletedOffsetMinutes;
                final breakMins = isOjt
                    ? (int.tryParse(breakMinutesController.text.trim()) ?? 60)
                          .clamp(0, 240)
                    : schedule.ojtBreakMinutes;

                await ref
                    .read(scheduleDaoProvider)
                    .updateSchedule(
                      SchedulesCompanion(
                        id: Value(schedule.id),
                        title: Value(newTitle),
                        ojtCompany: Value(
                          isOjt
                              ? (companyController.text.trim().isEmpty
                                    ? null
                                    : companyController.text.trim())
                              : schedule.ojtCompany,
                        ),
                        ojtRole: Value(
                          isOjt
                              ? (roleController.text.trim().isEmpty
                                    ? null
                                    : roleController.text.trim())
                              : schedule.ojtRole,
                        ),
                        ojtSupervisor: Value(
                          isOjt
                              ? (supervisorController.text.trim().isEmpty
                                    ? null
                                    : supervisorController.text.trim())
                              : schedule.ojtSupervisor,
                        ),
                        ojtRequiredMinutes: Value(reqMins),
                        ojtCompletedOffsetMinutes: Value(offMins),
                        ojtBreakMinutes: Value(breakMins),
                        updatedAt: Value(DateTime.now()),
                      ),
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              });
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteEntry(
    BuildContext context,
    WidgetRef ref,
    ScheduleEntry entry,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Class'),
        content: Text('Delete "${entry.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(scheduleEntryDaoProvider).deleteEntry(entry.id);
                ref.invalidate(allActiveEntriesProvider);
                ref.invalidate(scheduleEntriesProvider(scheduleId));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Deleted "${entry.title}"')),
                  );
                }
              } catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Could not delete class: $error')),
                  );
                }
              }
            },
            child: Text(
              'Delete Class',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteSchedule(
    BuildContext context,
    WidgetRef ref,
    Schedule schedule,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Schedule'),
        content: Text(
          'Delete "${schedule.title}" and all its classes? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ref.read(scheduleDaoProvider).deleteSchedule(schedule.id);
                ref.invalidate(allActiveEntriesProvider);
                ref.invalidate(allSchedulesProvider);
                ref.invalidate(activeSchedulesProvider);
                if (context.mounted) {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/schedule');
                  }
                }
              } catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Could not delete schedule: $error'),
                    ),
                  );
                }
              }
            },
            child: Text(
              'Delete Schedule',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryListItem extends StatelessWidget {
  final ScheduleEntry entry;
  final bool use24h;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _EntryListItem({
    required this.entry,
    required this.use24h,
    required this.isDark,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final bgColor = isDark ? AppColors.surfaceDark : AppColors.surface;
    final borderColor = isDark ? AppColors.borderDark : AppColors.border;
    final eventColor = Color(entry.color);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            // Color strip indicator
            Container(
              width: 4,
              height: 44,
              decoration: BoxDecoration(
                color: eventColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: AppSpacing.md),

            // Main details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: eventColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusFull,
                          ),
                        ),
                        child: Text(
                          entry.category.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.primaryDark
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${TimeUtils.dayNameShort(entry.dayOfWeek)} · ${TimeUtils.formatTimeRange(entry.startTime, entry.endTime, use24h: use24h)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                  if (entry.location != null && entry.location!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      entry.location!,
                      style: TextStyle(fontSize: 12, color: mutedColor),
                    ),
                  ],
                ],
              ),
            ),

            // Action buttons
            IconButton(
              icon: Icon(Icons.edit_outlined, size: 20, color: mutedColor),
              onPressed: onTap,
              tooltip: 'Edit Class',
            ),
            IconButton(
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: isDark ? AppColors.dangerDark : AppColors.danger,
              ),
              onPressed: onDelete,
              tooltip: 'Delete Class',
            ),
          ],
        ),
      ),
    );
  }
}
