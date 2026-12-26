import 'package:drift/drift.dart';
import '../app_database.dart';

part 'schedule_entry_dao.g.dart';

/// Data access for [ScheduleEntries] table.
@DriftAccessor(tables: [ScheduleEntries])
class ScheduleEntryDao extends DatabaseAccessor<AppDatabase>
    with _$ScheduleEntryDaoMixin {
  ScheduleEntryDao(super.db);

  /// Watch all entries for a specific schedule.
  Stream<List<ScheduleEntry>> watchBySchedule(String scheduleId) {
    return (select(scheduleEntries)
          ..where((t) => t.scheduleId.equals(scheduleId))
          ..orderBy([
            (t) => OrderingTerm.asc(t.dayOfWeek),
            (t) => OrderingTerm.asc(t.startTime),
          ]))
        .watch();
  }

  /// Get all entries for a specific schedule as a Future.
  Future<List<ScheduleEntry>> getBySchedule(String scheduleId) {
    return (select(
      scheduleEntries,
    )..where((t) => t.scheduleId.equals(scheduleId))).get();
  }

  /// Watch all entries from all active schedules.
  Stream<List<ScheduleEntry>> watchAllActive() {
    final query =
        select(scheduleEntries).join([
            innerJoin(
              db.schedules,
              db.schedules.id.equalsExp(scheduleEntries.scheduleId),
            ),
          ])
          ..where(db.schedules.isActive.equals(true))
          ..orderBy([
            OrderingTerm.asc(scheduleEntries.dayOfWeek),
            OrderingTerm.asc(scheduleEntries.startTime),
          ]);

    return query.watch().map((rows) {
      return rows.map((row) => row.readTable(scheduleEntries)).toList();
    });
  }

  /// Get entries for a specific day of week (1=Mon..7=Sun).
  Stream<List<ScheduleEntry>> watchByDay(int dayOfWeek) {
    final query =
        select(scheduleEntries).join([
            innerJoin(
              db.schedules,
              db.schedules.id.equalsExp(scheduleEntries.scheduleId),
            ),
          ])
          ..where(
            db.schedules.isActive.equals(true) &
                scheduleEntries.dayOfWeek.equals(dayOfWeek),
          )
          ..orderBy([OrderingTerm.asc(scheduleEntries.startTime)]);

    return query.watch().map((rows) {
      return rows.map((row) => row.readTable(scheduleEntries)).toList();
    });
  }

  /// Get a single entry by ID.
  Future<ScheduleEntry?> getById(String id) {
    return (select(
      scheduleEntries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Insert a new entry.
  Future<void> insertEntry(ScheduleEntriesCompanion entry) {
    return into(scheduleEntries).insert(entry);
  }

  /// Insert multiple entries at once (batch import).
  Future<void> insertEntries(List<ScheduleEntriesCompanion> entries) {
    return batch((batch) {
      batch.insertAll(scheduleEntries, entries);
    });
  }

  /// Update an existing entry.
  Future<bool> updateEntry(ScheduleEntriesCompanion entry) {
    return (update(scheduleEntries)..where((t) => t.id.equals(entry.id.value)))
        .write(entry)
        .then((rows) => rows > 0);
  }

  /// Delete an entry.
  Future<int> deleteEntry(String id) {
    return transaction(() async {
      await (delete(
        db.attendanceLogs,
      )..where((t) => t.entryId.equals(id))).go();
      await (update(db.studySessions)
            ..where((t) => t.scheduleEntryId.equals(id)))
          .write(const StudySessionsCompanion(scheduleEntryId: Value(null)));
      return (delete(scheduleEntries)..where((t) => t.id.equals(id))).go();
    });
  }

  /// Delete all entries for a schedule.
  Future<int> deleteBySchedule(String scheduleId) {
    return transaction(() async {
      final entries = await getBySchedule(scheduleId);
      final ids = entries.map((e) => e.id).toList();
      if (ids.isNotEmpty) {
        await (delete(
          db.attendanceLogs,
        )..where((t) => t.entryId.isIn(ids))).go();
        await (update(db.studySessions)
              ..where((t) => t.scheduleEntryId.isIn(ids)))
            .write(const StudySessionsCompanion(scheduleEntryId: Value(null)));
      }
      return (delete(
        scheduleEntries,
      )..where((t) => t.scheduleId.equals(scheduleId))).go();
    });
  }

  /// Count entries for a schedule.
  Future<int> countBySchedule(String scheduleId) async {
    final count = scheduleEntries.id.count();
    final query = selectOnly(scheduleEntries)
      ..addColumns([count])
      ..where(scheduleEntries.scheduleId.equals(scheduleId));
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }
}
