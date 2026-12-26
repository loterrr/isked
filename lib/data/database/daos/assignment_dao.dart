import 'package:drift/drift.dart';
import '../app_database.dart';

part 'assignment_dao.g.dart';

/// Data access for [Assignments] table.
@DriftAccessor(tables: [Assignments])
class AssignmentDao extends DatabaseAccessor<AppDatabase>
    with _$AssignmentDaoMixin {
  AssignmentDao(super.db);

  /// Watch all assignments ordered by due date.
  Stream<List<Assignment>> watchAll() {
    return (select(
      assignments,
    )..orderBy([(t) => OrderingTerm.asc(t.dueDate)])).watch();
  }

  /// Watch pending (incomplete) assignments.
  Stream<List<Assignment>> watchPending() {
    return (select(assignments)
          ..where((t) => t.isCompleted.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]))
        .watch();
  }

  /// Watch completed assignments.
  Stream<List<Assignment>> watchCompleted() {
    return (select(assignments)
          ..where((t) => t.isCompleted.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.dueDate)]))
        .watch();
  }

  /// Get all assignments as a Future.
  Future<List<Assignment>> getAll() {
    return (select(
      assignments,
    )..orderBy([(t) => OrderingTerm.asc(t.dueDate)])).get();
  }

  /// Insert a single assignment.
  Future<void> insertAssignment(AssignmentsCompanion item) {
    return into(assignments).insert(item);
  }

  /// Insert multiple assignments (batch).
  Future<void> insertAssignments(List<AssignmentsCompanion> items) {
    return batch((batch) {
      batch.insertAll(assignments, items);
    });
  }

  /// Update an existing assignment.
  Future<bool> updateAssignment(AssignmentsCompanion item) {
    return (update(assignments)..where((t) => t.id.equals(item.id.value)))
        .write(item)
        .then((rows) => rows > 0);
  }

  /// Toggle completed status.
  Future<void> toggleCompleted(String id, bool isCompleted) {
    return (update(assignments)..where((t) => t.id.equals(id))).write(
      AssignmentsCompanion(
        isCompleted: Value(isCompleted),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Delete an assignment.
  Future<int> deleteAssignment(String id) {
    return (delete(assignments)..where((t) => t.id.equals(id))).go();
  }

  /// Delete all assignments for a specific schedule.
  Future<int> deleteBySchedule(String scheduleId) {
    return (delete(
      assignments,
    )..where((t) => t.scheduleId.equals(scheduleId))).go();
  }
}
