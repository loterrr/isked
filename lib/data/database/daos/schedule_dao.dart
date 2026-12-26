import 'schedule_entry_dao.dart';
import 'package:drift/drift.dart';
import '../app_database.dart';

part 'schedule_dao.g.dart';

/// Data access for [Schedules] table.
@DriftAccessor(tables: [Schedules])
class ScheduleDao extends DatabaseAccessor<AppDatabase>
    with _$ScheduleDaoMixin {
  ScheduleDao(super.db);

  /// Watch all schedules ordered by creation date.
  Stream<List<Schedule>> watchAll() {
    return (select(
      schedules,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
  }

  /// Watch only active schedules.
  Stream<List<Schedule>> watchActive() {
    return (select(schedules)
          ..where((t) => t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// Get a single schedule by ID.
  Future<Schedule?> getById(String id) {
    return (select(schedules)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> _enforceExclusiveActivation({
    required String activeScheduleId,
    required String activeType,
    String? linkedShiftPatternId,
    required DateTime now,
  }) async {
    final all = await select(schedules).get();
    final linkedOjtPatterns = <String>{};
    for (final s in all) {
      if (s.id == activeScheduleId || !s.isActive) continue;
      if (activeType == 'ojt' || s.scheduleType == 'ojt') {
        await (update(schedules)..where((t) => t.id.equals(s.id))).write(
          SchedulesCompanion(
            isActive: const Value(false),
            updatedAt: Value(now),
          ),
        );
        if (s.ojtShiftPatternId != null) {
          linkedOjtPatterns.add(s.ojtShiftPatternId!);
        }
      }
    }
    if (activeType == 'ojt') {
      final patterns = await select(db.shiftPatterns).get();
      for (final p in patterns) {
        final shouldBeActive =
            linkedShiftPatternId != null && p.id == linkedShiftPatternId;
        if (p.isActive != shouldBeActive) {
          await (update(
            db.shiftPatterns,
          )..where((t) => t.id.equals(p.id))).write(
            ShiftPatternsCompanion(
              isActive: Value(shouldBeActive),
              updatedAt: Value(now),
            ),
          );
        }
      }
    } else if (linkedOjtPatterns.isNotEmpty) {
      for (final pid in linkedOjtPatterns) {
        await (update(db.shiftPatterns)..where((t) => t.id.equals(pid))).write(
          ShiftPatternsCompanion(
            isActive: const Value(false),
            updatedAt: Value(now),
          ),
        );
      }
    }
  }

  /// Insert a new schedule, enforcing exclusive activation when active.
  Future<void> insertSchedule(SchedulesCompanion schedule) {
    return transaction(() async {
      final isActive = schedule.isActive.present ? schedule.isActive.value : true;
      final type = schedule.scheduleType.present
          ? schedule.scheduleType.value
          : 'class';
      final patternId = schedule.ojtShiftPatternId.present
          ? schedule.ojtShiftPatternId.value
          : null;
      if (isActive) {
        await _enforceExclusiveActivation(
          activeScheduleId: schedule.id.value,
          activeType: type,
          linkedShiftPatternId: patternId,
          now: DateTime.now(),
        );
      }
      await into(schedules).insert(schedule);
    });
  }

  /// Create an OJT schedule with optional fixed weekly entries or rotating shift pattern.
  Future<void> createOjtScheduleWithSetup({
    required SchedulesCompanion schedule,
    List<ScheduleEntriesCompanion> entries = const [],
    ShiftPatternsCompanion? shiftPattern,
  }) {
    return transaction(() async {
      final now = DateTime.now();
      final isActive = schedule.isActive.present ? schedule.isActive.value : true;
      final patternId = schedule.ojtShiftPatternId.present
          ? schedule.ojtShiftPatternId.value
          : null;
      if (isActive) {
        await _enforceExclusiveActivation(
          activeScheduleId: schedule.id.value,
          activeType: 'ojt',
          linkedShiftPatternId: patternId,
          now: now,
        );
      }
      if (shiftPattern != null) {
        await into(db.shiftPatterns).insertOnConflictUpdate(shiftPattern);
      }
      await into(schedules).insert(schedule);
      if (entries.isNotEmpty) {
        await ScheduleEntryDao(db).insertEntries(entries);
      }
    });
  }

  /// Update an existing schedule.
  Future<bool> updateSchedule(SchedulesCompanion schedule) {
    return (update(schedules)..where((t) => t.id.equals(schedule.id.value)))
        .write(schedule)
        .then((rows) => rows > 0);
  }

  /// Delete a schedule and linked class/attendance/shift-pattern data atomically.
  Future<int> deleteSchedule(String id) {
    return transaction(() async {
      final target = await getById(id);
      await ScheduleEntryDao(db).deleteBySchedule(id);
      await (update(db.imports)..where((t) => t.scheduleId.equals(id))).write(
        const ImportsCompanion(scheduleId: Value(null)),
      );
      await (update(db.assignments)..where((t) => t.scheduleId.equals(id)))
          .write(const AssignmentsCompanion(scheduleId: Value(null)));
      await (update(db.grades)..where((t) => t.scheduleId.equals(id))).write(
        const GradesCompanion(scheduleId: Value(null)),
      );
      if (target?.ojtShiftPatternId != null) {
        await (delete(
          db.shiftPatterns,
        )..where((t) => t.id.equals(target!.ojtShiftPatternId!))).go();
      }
      return (delete(schedules)..where((t) => t.id.equals(id))).go();
    });
  }

  /// Toggle active status while enforcing Academic vs OJT Exclusive Mode.
  Future<void> toggleActive(String id, bool isActive) {
    return transaction(() async {
      final target = await getById(id);
      if (target == null) return;
      final now = DateTime.now();
      if (isActive) {
        await _enforceExclusiveActivation(
          activeScheduleId: id,
          activeType: target.scheduleType,
          linkedShiftPatternId: target.ojtShiftPatternId,
          now: now,
        );
      } else if (target.ojtShiftPatternId != null) {
        await (update(
          db.shiftPatterns,
        )..where((t) => t.id.equals(target.ojtShiftPatternId!))).write(
          ShiftPatternsCompanion(
            isActive: const Value(false),
            updatedAt: Value(now),
          ),
        );
      }
      await (update(schedules)..where((t) => t.id.equals(id))).write(
        SchedulesCompanion(
          isActive: Value(isActive),
          updatedAt: Value(now),
        ),
      );
    });
  }
}
