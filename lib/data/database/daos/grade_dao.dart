import 'package:drift/drift.dart';
import '../app_database.dart';

part 'grade_dao.g.dart';

/// Data access for [Grades] table.
@DriftAccessor(tables: [Grades])
class GradeDao extends DatabaseAccessor<AppDatabase> with _$GradeDaoMixin {
  GradeDao(super.db);

  /// Watch all recorded course grades.
  Stream<List<Grade>> watchAll() {
    return (select(
      grades,
    )..orderBy([(t) => OrderingTerm.asc(t.subjectTitle)])).watch();
  }

  /// Watch grades for a specific schedule.
  Stream<List<Grade>> watchBySchedule(String scheduleId) {
    return (select(grades)
          ..where((t) => t.scheduleId.equals(scheduleId))
          ..orderBy([(t) => OrderingTerm.asc(t.subjectTitle)]))
        .watch();
  }

  /// Watch grades for a specific term/semester.
  Stream<List<Grade>> watchByTerm(String term) {
    return (select(grades)
          ..where((t) => t.term.equals(term))
          ..orderBy([(t) => OrderingTerm.asc(t.subjectTitle)]))
        .watch();
  }

  /// Get all grades as a Future.
  Future<List<Grade>> getAll() {
    return (select(
      grades,
    )..orderBy([(t) => OrderingTerm.asc(t.subjectTitle)])).get();
  }

  /// Insert a new grade.
  Future<void> insertGrade(GradesCompanion item) {
    return into(grades).insert(item);
  }

  /// Update an existing grade.
  Future<bool> updateGrade(GradesCompanion item) {
    return (update(grades)..where((t) => t.id.equals(item.id.value)))
        .write(item)
        .then((rows) => rows > 0);
  }

  /// Delete a grade.
  Future<int> deleteGrade(String id) {
    return (delete(grades)..where((t) => t.id.equals(id))).go();
  }

  /// Delete all grades for a schedule.
  Future<int> deleteBySchedule(String scheduleId) {
    return (delete(grades)..where((t) => t.scheduleId.equals(scheduleId))).go();
  }
}
