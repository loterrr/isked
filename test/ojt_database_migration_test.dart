import 'dart:convert';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/data/database/daos/schedule_dao.dart';
import 'package:isked/data/database/daos/shift_pattern_dao.dart';

void main() {
  test(
    'v5 database migrates cleanly to v6 with OJT columns and shiftPatterns table',
    () async {
      final db = AppDatabase.forTesting(
        NativeDatabase.memory(
          setup: (rawDb) {
            rawDb.execute('''
              CREATE TABLE schedules (
                id TEXT NOT NULL PRIMARY KEY,
                title TEXT NOT NULL,
                description TEXT,
                academic_year TEXT,
                term TEXT,
                start_date INTEGER,
                end_date INTEGER,
                is_active INTEGER NOT NULL DEFAULT 1,
                created_at INTEGER NOT NULL DEFAULT 0,
                updated_at INTEGER NOT NULL DEFAULT 0
              );
            ''');
            rawDb.execute('''
              INSERT INTO schedules (id, title, is_active)
              VALUES ('legacy-1', 'Legacy Class Schedule', 1);
            ''');
            rawDb.execute('PRAGMA user_version = 5;');
          },
        ),
      );
      addTearDown(db.close);

      final migratedSchedules = await db.select(db.schedules).get();
      expect(migratedSchedules.single.id, 'legacy-1');
      expect(migratedSchedules.single.scheduleType, 'class');
      expect(migratedSchedules.single.ojtCompany, isNull);

      await ShiftPatternDao(db).upsertPattern(
        ShiftPatternsCompanion.insert(
          id: 'sp-migrated',
          title: '8-Day Rotation',
          startDate: '2026-09-01',
          endDate: '2026-11-30',
          legendJson: jsonEncode([]),
          patternJson: jsonEncode([]),
        ),
      );
      final patterns = await db.select(db.shiftPatterns).get();
      expect(patterns.single.id, 'sp-migrated');
    },
  );

  test(
    'ScheduleDao enforces Exclusive Mode, logs shift attendance, and cascades linked shift pattern deletion',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final scheduleDao = ScheduleDao(db);
      final patternDao = ShiftPatternDao(db);

      await scheduleDao.insertSchedule(
        SchedulesCompanion.insert(id: 'class-1', title: 'Fall Classes'),
      );

      await patternDao.upsertPattern(
        ShiftPatternsCompanion.insert(
          id: 'sp-standalone',
          title: 'Personal Shift',
          startDate: '2026-09-01',
          endDate: '2026-10-01',
          legendJson: jsonEncode([]),
          patternJson: jsonEncode(['D', 'X']),
        ),
      );

      await scheduleDao.createOjtScheduleWithSetup(
        schedule: SchedulesCompanion.insert(
          id: 'ojt-1',
          title: 'GridTech OJT',
          scheduleType: const Value('ojt'),
          ojtCompany: const Value('GridTech'),
          ojtRequiredMinutes: const Value(486 * 60),
          ojtDutyMode: const Value('rotating'),
          ojtShiftPatternId: const Value('sp-ojt'),
        ),
        shiftPattern: ShiftPatternsCompanion.insert(
          id: 'sp-ojt',
          title: 'GridTech OJT',
          startDate: '2026-09-01',
          endDate: '2026-12-01',
          legendJson: jsonEncode([]),
          patternJson: jsonEncode(['D', 'D', 'X', 'X']),
        ),
      );

      // Class paused, standalone pattern paused, linked pattern active.
      expect((await scheduleDao.getById('class-1'))!.isActive, isFalse);
      expect((await scheduleDao.getById('ojt-1'))!.isActive, isTrue);
      expect((await patternDao.getById('sp-standalone'))!.isActive, isFalse);
      expect((await patternDao.getById('sp-ojt'))!.isActive, isTrue);

      await patternDao.logAttendance('sp-ojt', '2026-09-05', 'attended');
      final spRow = await patternDao.getById('sp-ojt');
      expect(jsonDecode(spRow!.attendanceLogsJson), {'2026-09-05': 'attended'});

      // Activating class pauses OJT & linked shift pattern.
      await scheduleDao.toggleActive('class-1', true);
      expect((await scheduleDao.getById('class-1'))!.isActive, isTrue);
      expect((await scheduleDao.getById('ojt-1'))!.isActive, isFalse);
      expect((await patternDao.getById('sp-ojt'))!.isActive, isFalse);

      // Deleting OJT schedule deletes its linked shift pattern.
      await scheduleDao.deleteSchedule('ojt-1');
      expect(await scheduleDao.getById('ojt-1'), isNull);
      expect(await patternDao.getById('sp-ojt'), isNull);
    },
  );
}
