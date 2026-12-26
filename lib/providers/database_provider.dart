import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/data/database/daos/schedule_dao.dart';
import 'package:isked/data/database/daos/schedule_entry_dao.dart';
import 'package:isked/data/database/daos/import_dao.dart';
import 'package:isked/data/database/daos/preferences_dao.dart';
import 'package:isked/data/database/daos/attendance_dao.dart';
import 'package:isked/data/database/daos/assignment_dao.dart';
import 'package:isked/data/database/daos/grade_dao.dart';
import 'package:isked/data/database/daos/study_session_dao.dart';
import 'package:isked/data/database/daos/shift_pattern_dao.dart';

/// Singleton database instance.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => AppErrors.background(db.close(), 'close database'));
  return db;
});

/// DAO providers
final scheduleDaoProvider = Provider<ScheduleDao>((ref) {
  return ScheduleDao(ref.watch(databaseProvider));
});

final scheduleEntryDaoProvider = Provider<ScheduleEntryDao>((ref) {
  return ScheduleEntryDao(ref.watch(databaseProvider));
});

final importDaoProvider = Provider<ImportDao>((ref) {
  return ImportDao(ref.watch(databaseProvider));
});

final preferencesDaoProvider = Provider<PreferencesDao>((ref) {
  return PreferencesDao(ref.watch(databaseProvider));
});

final attendanceDaoProvider = Provider<AttendanceDao>((ref) {
  return AttendanceDao(ref.watch(databaseProvider));
});

final assignmentDaoProvider = Provider<AssignmentDao>((ref) {
  return AssignmentDao(ref.watch(databaseProvider));
});

final gradeDaoProvider = Provider<GradeDao>((ref) {
  return GradeDao(ref.watch(databaseProvider));
});

final studySessionDaoProvider = Provider<StudySessionDao>((ref) {
  return StudySessionDao(ref.watch(databaseProvider));
});

final shiftPatternDaoProvider = Provider<ShiftPatternDao>((ref) {
  return ShiftPatternDao(ref.watch(databaseProvider));
});
