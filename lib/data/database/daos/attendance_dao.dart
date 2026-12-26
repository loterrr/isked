import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../app_database.dart';

part 'attendance_dao.g.dart';

class AttendanceStats {
  final int attended;
  final int absent;
  final int cancelled;

  AttendanceStats({
    required this.attended,
    required this.absent,
    required this.cancelled,
  });

  int get totalLogged => attended + absent;
  double get attendanceRate =>
      totalLogged > 0 ? (attended / totalLogged) * 100 : 100.0;
}

/// Data access for [AttendanceLogs] table.
@DriftAccessor(tables: [AttendanceLogs])
class AttendanceDao extends DatabaseAccessor<AppDatabase>
    with _$AttendanceDaoMixin {
  AttendanceDao(super.db);

  /// Watch all attendance logs.
  Stream<List<AttendanceLog>> watchAll() {
    return (select(
      attendanceLogs,
    )..orderBy([(t) => OrderingTerm.desc(t.date)])).watch();
  }

  /// Watch attendance logs for a specific date ("YYYY-MM-DD").
  Stream<List<AttendanceLog>> watchByDate(String date) {
    return (select(attendanceLogs)..where((t) => t.date.equals(date))).watch();
  }

  /// Watch attendance logs for a specific schedule entry.
  Stream<List<AttendanceLog>> watchByEntry(String entryId) {
    return (select(attendanceLogs)
          ..where((t) => t.entryId.equals(entryId))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  /// Get log for a specific entry on a specific date.
  Future<AttendanceLog?> getByEntryAndDate(String entryId, String date) {
    return (select(attendanceLogs)
          ..where((t) => t.entryId.equals(entryId) & t.date.equals(date)))
        .getSingleOrNull();
  }

  /// Log or update attendance status for a class on a date.
  /// Status values: 'attended', 'absent', 'cancelled'
  Future<void> logAttendance(
    String entryId,
    String date,
    String status, {
    String? notes,
  }) => transaction(() async {
    final existing = await getByEntryAndDate(entryId, date);
    if (existing != null) {
      if (existing.status == status) {
        // Tapping same status toggles it back off (removes log)
        await (delete(
          attendanceLogs,
        )..where((t) => t.id.equals(existing.id))).go();
      } else {
        // Update existing log
        await (update(
          attendanceLogs,
        )..where((t) => t.id.equals(existing.id))).write(
          AttendanceLogsCompanion(
            status: Value(status),
            notes: Value(notes ?? existing.notes),
          ),
        );
      }
    } else {
      // Insert new log
      await into(attendanceLogs).insert(
        AttendanceLogsCompanion(
          id: Value(const Uuid().v4()),
          entryId: Value(entryId),
          date: Value(date),
          status: Value(status),
          notes: Value(notes),
          createdAt: Value(DateTime.now()),
        ),
      );
    }
  });

  /// Delete all attendance logs for an entry.
  /// Notification actions set attendance idempotently; they never toggle it off.
  Future<void> markAttended(String entryId, String date) async {
    await transaction(() async {
      final existing = await (select(
        attendanceLogs,
      )..where((t) => t.entryId.equals(entryId) & t.date.equals(date))).get();
      final id = existing.isEmpty ? const Uuid().v4() : existing.first.id;
      await (delete(
        attendanceLogs,
      )..where((t) => t.entryId.equals(entryId) & t.date.equals(date))).go();
      await into(attendanceLogs).insert(
        AttendanceLogsCompanion.insert(
          id: id,
          entryId: entryId,
          date: date,
          status: 'attended',
          notes: const Value('Marked attended from notification'),
        ),
      );
    });
  }

  Future<int> deleteByEntry(String entryId) {
    return (delete(
      attendanceLogs,
    )..where((t) => t.entryId.equals(entryId))).go();
  }

  /// Calculate attendance statistics for a specific entry or across all entries.
  Stream<AttendanceStats> watchStats({String? entryId}) {
    final query = select(attendanceLogs);
    if (entryId != null) {
      query.where((t) => t.entryId.equals(entryId));
    }
    return query.watch().map((logs) {
      int attended = 0;
      int absent = 0;
      int cancelled = 0;
      for (var log in logs) {
        if (log.status == 'attended') attended++;
        if (log.status == 'absent') absent++;
        if (log.status == 'cancelled') cancelled++;
      }
      return AttendanceStats(
        attended: attended,
        absent: absent,
        cancelled: cancelled,
      );
    });
  }
}
