import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/data/database/daos/attendance_dao.dart';
import 'database_provider.dart';

/// Stream of all attendance logs.
final allAttendanceLogsProvider = StreamProvider<List<AttendanceLog>>((ref) {
  return ref.watch(attendanceDaoProvider).watchAll();
});

/// Stream of attendance logs for a specific date ("YYYY-MM-DD").
final attendanceForDateProvider =
    StreamProvider.family<List<AttendanceLog>, String>((ref, dateStr) {
      return ref.watch(attendanceDaoProvider).watchByDate(dateStr);
    });

/// Stream of attendance logs for a specific schedule entry.
final attendanceForEntryProvider =
    StreamProvider.family<List<AttendanceLog>, String>((ref, entryId) {
      return ref.watch(attendanceDaoProvider).watchByEntry(entryId);
    });

/// Stream of overall attendance statistics.
final attendanceStatsProvider = StreamProvider<AttendanceStats>((ref) {
  return ref.watch(attendanceDaoProvider).watchStats();
});

/// Stream of attendance statistics for a specific entry.
final entryAttendanceStatsProvider =
    StreamProvider.family<AttendanceStats, String>((ref, entryId) {
      return ref.watch(attendanceDaoProvider).watchStats(entryId: entryId);
    });
