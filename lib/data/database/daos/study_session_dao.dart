import 'package:drift/drift.dart';
import '../app_database.dart';

part 'study_session_dao.g.dart';

/// Data access for [StudySessions] table.
@DriftAccessor(tables: [StudySessions])
class StudySessionDao extends DatabaseAccessor<AppDatabase>
    with _$StudySessionDaoMixin {
  StudySessionDao(super.db);

  /// Watch all study sessions ordered by completion date descending.
  Stream<List<StudySession>> watchAll() {
    return (select(
      studySessions,
    )..orderBy([(t) => OrderingTerm.desc(t.completedAt)])).watch();
  }

  /// Watch study sessions for a specific subject title.
  Stream<List<StudySession>> watchBySubject(String subjectTitle) {
    return (select(studySessions)
          ..where((t) => t.subjectTitle.equals(subjectTitle))
          ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]))
        .watch();
  }

  /// Get all sessions as a Future.
  Future<List<StudySession>> getAll() {
    return (select(
      studySessions,
    )..orderBy([(t) => OrderingTerm.desc(t.completedAt)])).get();
  }

  /// Insert a newly completed study session.
  Future<void> insertSession(StudySessionsCompanion item) {
    return into(studySessions).insert(item);
  }

  /// Delete a study session.
  Future<int> deleteSession(String id) {
    return (delete(studySessions)..where((t) => t.id.equals(id))).go();
  }

  /// Delete all study sessions for a subject.
  Future<int> deleteBySubject(String subjectTitle) {
    return (delete(
      studySessions,
    )..where((t) => t.subjectTitle.equals(subjectTitle))).go();
  }
}
