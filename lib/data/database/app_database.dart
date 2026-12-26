import 'package:drift/drift.dart';

import 'connection/connection.dart';

part 'app_database.g.dart';

// ── Tables ─────────────────────────────────────────────────

/// A collection of schedule entries (e.g., "Fall 2026 Classes").
class Schedules extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().nullable()();
  TextColumn get academicYear => text().nullable()(); // e.g. "2026-2027"
  TextColumn get term =>
      text().nullable()(); // e.g. "1st Semester", "2nd Semester", "Summer"
  DateTimeColumn get startDate => dateTime().nullable()();
  DateTimeColumn get endDate => dateTime().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get scheduleType =>
      text().withDefault(const Constant('class'))();
  TextColumn get ojtCompany => text().nullable()();
  TextColumn get ojtRole => text().nullable()();
  TextColumn get ojtSupervisor => text().nullable()();
  IntColumn get ojtRequiredMinutes => integer().nullable()();
  IntColumn get ojtCompletedOffsetMinutes => integer().nullable()();
  IntColumn get ojtBreakMinutes => integer().nullable()();
  TextColumn get ojtDutyMode => text().nullable()();
  TextColumn get ojtShiftPatternId => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// A single event in a schedule (e.g., "Database Systems, Mon 7–9").
class ScheduleEntries extends Table {
  TextColumn get id => text()();
  TextColumn get scheduleId => text().references(Schedules, #id)();
  TextColumn get title => text().withLength(min: 1, max: 300)();
  TextColumn get description => text().nullable()();
  IntColumn get dayOfWeek => integer()(); // 1=Mon..7=Sun
  TextColumn get startTime => text()(); // "HH:mm"
  TextColumn get endTime => text()(); // "HH:mm"
  TextColumn get location => text().nullable()();
  TextColumn get instructor => text().nullable()();
  TextColumn get category => text().withDefault(const Constant('class'))();
  IntColumn get color => integer().withDefault(const Constant(0xFF2947C7))();
  TextColumn get recurrenceRule => text().nullable()();
  BoolColumn get isAllDay => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Record of an import operation (camera, image upload, etc.).
class Imports extends Table {
  TextColumn get id => text()();
  TextColumn get scheduleId => text().nullable().references(Schedules, #id)();
  TextColumn get fileName => text()();
  TextColumn get sourceType =>
      text()(); // camera, image, pdf, xlsx, csv, manual
  TextColumn get processingStatus =>
      text().withDefault(const Constant('pending'))();
  TextColumn get rawText => text().nullable()();
  RealColumn get confidence => real().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// User preferences (singleton row).
class UserPreferences extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get themeMode =>
      text().withDefault(const Constant('light'))(); // light, dark, system
  TextColumn get timeFormat =>
      text().withDefault(const Constant('12h'))(); // 12h, 24h
  BoolColumn get weekStartsMonday =>
      boolean().withDefault(const Constant(true))();
  TextColumn get defaultScheduleView =>
      text().withDefault(const Constant('week'))(); // day, week, list
  BoolColumn get notify30Min => boolean().withDefault(const Constant(true))();
  BoolColumn get notify15Min => boolean().withDefault(const Constant(false))();
  BoolColumn get notify10Min => boolean().withDefault(const Constant(true))();
  BoolColumn get notify5Min => boolean().withDefault(const Constant(false))();
  BoolColumn get notifyAtStart =>
      boolean().withDefault(const Constant(false))();
}

/// Attendance records per date ("YYYY-MM-DD") for a schedule entry.
class AttendanceLogs extends Table {
  TextColumn get id => text()();
  TextColumn get entryId => text().references(ScheduleEntries, #id)();
  TextColumn get date => text()(); // "YYYY-MM-DD"
  TextColumn get status => text()(); // 'attended', 'absent', 'cancelled'
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Student tasks, assignments, exams, quizzes, and projects.
class Assignments extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 300)();
  TextColumn get subjectTitle => text().nullable()();
  DateTimeColumn get dueDate => dateTime()();
  TextColumn get type => text().withDefault(
    const Constant('assignment'),
  )(); // assignment, exam, quiz, project
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  TextColumn get scheduleId => text().nullable().references(Schedules, #id)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Course grades and credit units for running GPA computation.
class Grades extends Table {
  TextColumn get id => text()();
  TextColumn get scheduleId => text().nullable().references(Schedules, #id)();
  TextColumn get subjectTitle => text().withLength(min: 1, max: 200)();
  TextColumn get courseCode => text().nullable()();
  RealColumn get grade =>
      real()(); // Numeric grade value (e.g. 1.25, 3.5, 92.0)
  RealColumn get units =>
      real().withDefault(const Constant(3.0))(); // Credit units (e.g. 3.0, 1.5)
  TextColumn get term => text().nullable()(); // Semester/Term name
  BoolColumn get isPassed => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Study & Pomodoro sessions linked to subjects/courses.
class StudySessions extends Table {
  TextColumn get id => text()();
  TextColumn get subjectTitle => text().withLength(min: 1, max: 200)();
  TextColumn get courseCode => text().nullable()();
  TextColumn get scheduleEntryId =>
      text().nullable().references(ScheduleEntries, #id)();
  IntColumn get durationMinutes => integer()(); // Duration of focus in minutes
  TextColumn get sessionType => text().withDefault(
    const Constant('pomodoro'),
  )(); // pomodoro, stopwatch, break
  TextColumn get notes => text().nullable()();
  DateTimeColumn get completedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Repeating N-day rotating shift patterns and OJT duty sheets.
class ShiftPatterns extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get startDate => text()();
  TextColumn get endDate => text()();
  BoolColumn get weekStartsSunday =>
      boolean().withDefault(const Constant(true))();
  TextColumn get legendJson => text()();
  TextColumn get patternJson => text()();
  TextColumn get fixedOffDaysJson => text().nullable()();
  TextColumn get fixedWeekdayShiftsJson => text().nullable()();
  TextColumn get overridesJson => text().withDefault(const Constant('{}'))();
  TextColumn get attendanceLogsJson =>
      text().withDefault(const Constant('{}'))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// ── Database ───────────────────────────────────────────────

@DriftDatabase(
  tables: [
    Schedules,
    ScheduleEntries,
    Imports,
    UserPreferences,
    AttendanceLogs,
    Assignments,
    Grades,
    StudySessions,
    ShiftPatterns,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openDatabaseConnection());

  /// For testing with an in-memory database.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 6;

  Future<void> consolidateAttendance() async {
    await customStatement(
      'CREATE TABLE IF NOT EXISTS attendance_log_duplicates AS '
      'SELECT * FROM attendance_logs WHERE 0',
    );
    const olderRows =
        'SELECT old.rowid FROM attendance_logs old WHERE EXISTS ('
        'SELECT 1 FROM attendance_logs newer '
        'WHERE newer.entry_id = old.entry_id AND newer.date = old.date '
        'AND (newer.created_at > old.created_at OR '
        '(newer.created_at = old.created_at AND newer.rowid > old.rowid)))';
    // Keep superseded records available for recovery instead of discarding them.
    await customStatement(
      'INSERT INTO attendance_log_duplicates SELECT * FROM attendance_logs '
      'WHERE rowid IN ($olderRows)',
    );
    await customStatement(
      'DELETE FROM attendance_logs WHERE rowid IN ($olderRows)',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS attendance_entry_date ON attendance_logs (entry_id, date)',
    );
  }

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        await consolidateAttendance();
        // Insert default preferences row
        await into(userPreferences).insert(UserPreferencesCompanion.insert());
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.createTable(attendanceLogs);
        }
        if (from < 3) {
          await m.addColumn(schedules, schedules.academicYear);
          await m.addColumn(schedules, schedules.term);
          await m.createTable(assignments);
          await m.createTable(grades);
        }
        if (from < 4) {
          await m.createTable(studySessions);
        }
        if (from < 5) {
          await consolidateAttendance();
        }
        if (from < 6) {
          final scheduleCols = await customSelect(
            "PRAGMA table_info('schedules')",
          ).get();
          final colNames = scheduleCols
              .map((row) => row.read<String>('name'))
              .toSet();
          final missingColumns = <GeneratedColumn>[
            if (!colNames.contains('schedule_type')) schedules.scheduleType,
            if (!colNames.contains('ojt_company')) schedules.ojtCompany,
            if (!colNames.contains('ojt_role')) schedules.ojtRole,
            if (!colNames.contains('ojt_supervisor')) schedules.ojtSupervisor,
            if (!colNames.contains('ojt_required_minutes'))
              schedules.ojtRequiredMinutes,
            if (!colNames.contains('ojt_completed_offset_minutes'))
              schedules.ojtCompletedOffsetMinutes,
            if (!colNames.contains('ojt_break_minutes'))
              schedules.ojtBreakMinutes,
            if (!colNames.contains('ojt_duty_mode')) schedules.ojtDutyMode,
            if (!colNames.contains('ojt_shift_pattern_id'))
              schedules.ojtShiftPatternId,
          ];
          for (final col in missingColumns) {
            await m.addColumn(schedules, col);
          }
          final existingShiftTable = await customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'shift_patterns'",
          ).get();
          if (existingShiftTable.isEmpty) {
            await m.createTable(shiftPatterns);
          }
        }
      },
    );
  }
}
