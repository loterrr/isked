import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isked/data/database/app_database.dart';
import 'database_provider.dart';

/// Stream of all schedules.
final allSchedulesProvider = StreamProvider<List<Schedule>>((ref) {
  return ref.watch(scheduleDaoProvider).watchAll();
});

/// Stream of active schedules only.
final activeSchedulesProvider = StreamProvider<List<Schedule>>((ref) {
  return ref.watch(scheduleDaoProvider).watchActive();
});

/// Stream of entries for a specific schedule.
final scheduleEntriesProvider =
    StreamProvider.family<List<ScheduleEntry>, String>((ref, scheduleId) {
      return ref.watch(scheduleEntryDaoProvider).watchBySchedule(scheduleId);
    });

/// Stream of ALL entries from active schedules (merged).
final allActiveEntriesProvider = StreamProvider<List<ScheduleEntry>>((ref) {
  return ref.watch(scheduleEntryDaoProvider).watchAllActive();
});

/// Stream of entries for a specific day of week.
final dayEntriesProvider = StreamProvider.family<List<ScheduleEntry>, int>((
  ref,
  dayOfWeek,
) {
  return ref.watch(scheduleEntryDaoProvider).watchByDay(dayOfWeek);
});

/// Stream of all rotating shift patterns.
final allShiftPatternsProvider = StreamProvider<List<ShiftPattern>>((ref) {
  return ref.watch(shiftPatternDaoProvider).watchAll();
});

/// Stream of active rotating shift patterns only.
final activeShiftPatternsProvider = StreamProvider<List<ShiftPattern>>((ref) {
  return ref.watch(shiftPatternDaoProvider).watchActive();
});

/// True when any active schedule is in OJT / Internship mode.
final isOjtModeProvider = Provider<bool>((ref) {
  final active = ref.watch(activeSchedulesProvider).valueOrNull ?? const [];
  return active.any((s) => s.scheduleType == 'ojt');
});
