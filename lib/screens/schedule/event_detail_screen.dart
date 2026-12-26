import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' as drift;
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/core/theme/app_spacing.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/time_utils.dart';
import 'package:intl/intl.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'package:isked/components/attendance/attendance_selector.dart';
import 'package:isked/components/attendance/attendance_stats_card.dart';

/// Detail view for a single schedule event.
class EventDetailScreen extends ConsumerWidget {
  final String eventId;

  const EventDetailScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final use24h = ref.watch(use24hProvider);
    final entryDao = ref.watch(scheduleEntryDaoProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;

    return Scaffold(
      appBar: AppBar(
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
            onPressed: () => context.push('/event/$eventId/edit'),
            tooltip: 'Edit',
          ),
          IconButton(
            icon: Icon(
              Icons.delete_outline_rounded,
              color: isDark ? AppColors.dangerDark : AppColors.danger,
            ),
            onPressed: () => _confirmDelete(context, ref),
            tooltip: 'Delete',
          ),
        ],
      ),
      body: FutureBuilder<ScheduleEntry?>(
        future: entryDao.getById(eventId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final event = snapshot.data;
          if (event == null) {
            return const Center(child: Text('Event not found'));
          }

          final eventColor = Color(event.color);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.screenPaddingH),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category pill tag
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: eventColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                    border: Border.all(
                      color: eventColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    _capitalize(event.category),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.primaryDark : AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Color bar + Title
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 5,
                      height: 32,
                      decoration: BoxDecoration(
                        color: eventColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Hero(
                        tag: 'event-title-${event.id}',
                        child: Material(
                          type: MaterialType.transparency,
                          child: Text(
                            event.title,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xxl),

                // Day
                _DetailRow(
                  icon: Icons.calendar_today_rounded,
                  label: 'Day',
                  value: TimeUtils.dayName(event.dayOfWeek),
                  isDark: isDark,
                ),

                // Time
                _DetailRow(
                  icon: Icons.access_time_rounded,
                  label: 'Time',
                  value: TimeUtils.formatTimeRange(
                    event.startTime,
                    event.endTime,
                    use24h: use24h,
                  ),
                  isDark: isDark,
                ),

                // Location
                if (event.location != null && event.location!.isNotEmpty)
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Location',
                    value: event.location!,
                    isDark: isDark,
                  ),

                // Category
                _DetailRow(
                  icon: Icons.category_outlined,
                  label: 'Category',
                  value: _capitalize(event.category),
                  isDark: isDark,
                ),

                // Instructor
                if (event.instructor != null && event.instructor!.isNotEmpty)
                  _DetailRow(
                    icon: Icons.person_outline_rounded,
                    label: 'Instructor',
                    value: event.instructor!,
                    isDark: isDark,
                  ),

                // Description/Notes
                if (event.description != null &&
                    event.description!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Divider(
                    color: isDark ? AppColors.borderDark : AppColors.border,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Notes',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: mutedColor,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    event.description!,
                    style: TextStyle(
                      fontSize: 14,
                      color: textColor,
                      height: 1.5,
                    ),
                  ),
                ],
                // Class Session Notes Section
                const SizedBox(height: AppSpacing.lg),
                Divider(
                  color: isDark ? AppColors.borderDark : AppColors.border,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'CLASS SESSION NOTES',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: mutedColor,
                        letterSpacing: 1.0,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          _showAddSessionNoteDialog(context, ref, event.id),
                      icon: const Icon(Icons.add_comment_rounded, size: 16),
                      label: const Text('Add Note'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _buildSessionNotesList(
                  context,
                  ref,
                  event.id,
                  isDark,
                  textColor,
                  mutedColor,
                  eventColor,
                ),

                const SizedBox(height: AppSpacing.lg),
                Divider(
                  color: isDark ? AppColors.borderDark : AppColors.border,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  "TODAY'S ATTENDANCE",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: mutedColor,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AttendanceSelector(
                  entryId: event.id,
                  dateStr: DateFormat('yyyy-MM-dd').format(DateTime.now()),
                ),
                const SizedBox(height: AppSpacing.xl),
                AttendanceStatsCard(entryId: event.id),
                const SizedBox(height: AppSpacing.massive),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSessionNotesList(
    BuildContext context,
    WidgetRef ref,
    String entryId,
    bool isDark,
    Color textColor,
    Color mutedColor,
    Color eventColor,
  ) {
    final logsStream = ref.watch(attendanceDaoProvider).watchByEntry(entryId);

    return StreamBuilder<List<AttendanceLog>>(
      stream: logsStream,
      builder: (context, snapshot) {
        final logs = (snapshot.data ?? [])
            .where((l) => l.notes != null && l.notes!.trim().isNotEmpty)
            .toList();

        if (logs.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.deepNavySurface
                  : AppColors.creamSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.notes_rounded, size: 18, color: mutedColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No session notes yet. Tap "Add Note" to record key takeaways from your class.',
                    style: TextStyle(fontSize: 12, color: mutedColor),
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: logs.map((log) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.deepNavySurface
                    : AppColors.creamSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: eventColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          log.date,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.primaryDark
                                : AppColors.primary,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => _showAddSessionNoteDialog(
                          context,
                          ref,
                          entryId,
                          existingDate: log.date,
                          existingNote: log.notes,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    log.notes!,
                    style: TextStyle(
                      fontSize: 13,
                      color: textColor,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  void _showAddSessionNoteDialog(
    BuildContext context,
    WidgetRef ref,
    String entryId, {
    String? existingDate,
    String? existingNote,
  }) {
    final noteController = TextEditingController(text: existingNote ?? '');
    String selectedDate =
        existingDate ?? DateFormat('yyyy-MM-dd').format(DateTime.now());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          existingNote != null ? 'Edit Session Note' : 'Add Session Note',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Date: $selectedDate',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText:
                    'e.g. Chapter 5 slides covered, quiz next week on sorting algorithms...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await AppErrors.run(context, 'save changes', () async {
                final text = noteController.text.trim();
                final dao = ref.read(attendanceDaoProvider);
                final existingLog = await dao.getByEntryAndDate(
                  entryId,
                  selectedDate,
                );
                final status = existingLog?.status ?? 'attended';

                await dao.logAttendance(
                  entryId,
                  selectedDate,
                  status,
                  notes: text.isEmpty ? null : text,
                );

                if (ctx.mounted) Navigator.pop(ctx);
              });
            },
            child: const Text('Save Note'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Event'),
        content: const Text('Are you sure you want to delete this event?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await AppErrors.run(context, 'delete record', () async {
                Navigator.pop(ctx);
                final dao = ref.read(scheduleEntryDaoProvider);
                final event = await dao.getById(eventId);
                if (event == null) return;

                await dao.deleteEntry(eventId);

                if (context.mounted) {
                  final messenger = ScaffoldMessenger.of(context);
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/schedule');
                  }
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('Deleted "${event.title}"'),
                      action: SnackBarAction(
                        label: 'UNDO',
                        textColor: AppColors.brightYellow,
                        onPressed: () async {
                          await AppErrors.run(
                            context,
                            'restore record',
                            () async {
                              await dao.insertEntry(
                                ScheduleEntriesCompanion(
                                  id: drift.Value(event.id),
                                  scheduleId: drift.Value(event.scheduleId),
                                  title: drift.Value(event.title),
                                  description: drift.Value(event.description),
                                  dayOfWeek: drift.Value(event.dayOfWeek),
                                  startTime: drift.Value(event.startTime),
                                  endTime: drift.Value(event.endTime),
                                  location: drift.Value(event.location),
                                  instructor: drift.Value(event.instructor),
                                  category: drift.Value(event.category),
                                  color: drift.Value(event.color),
                                  recurrenceRule: drift.Value(
                                    event.recurrenceRule,
                                  ),
                                  isAllDay: drift.Value(event.isAllDay),
                                  createdAt: drift.Value(event.createdAt),
                                  updatedAt: drift.Value(DateTime.now()),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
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

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isDark;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final textColor = isDark ? AppColors.textDark : AppColors.text;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: mutedColor),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: mutedColor)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
