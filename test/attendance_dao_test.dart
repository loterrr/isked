import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/data/database/daos/attendance_dao.dart';

void main() {
  Future<void> seed(AppDatabase db) async {
    await db
        .into(db.schedules)
        .insert(
          SchedulesCompanion.insert(
            id: 'schedule',
            title: 'Synthetic schedule',
          ),
        );
    await db
        .into(db.scheduleEntries)
        .insert(
          ScheduleEntriesCompanion.insert(
            id: 'entry',
            scheduleId: 'schedule',
            title: 'Synthetic class',
            dayOfWeek: 1,
            startTime: '08:00',
            endTime: '09:00',
          ),
        );
  }

  test('concurrent identical toggles return attendance to unmarked', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await seed(db);
    final dao = AttendanceDao(db);
    await Future.wait([
      dao.logAttendance('entry', '2026-11-02', 'attended'),
      dao.logAttendance('entry', '2026-11-02', 'attended'),
    ]);
    expect(await dao.getByEntryAndDate('entry', '2026-11-02'), isNull);
  });

  test(
    'database rejects duplicate class and date regardless of record ID',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await seed(db);
      await AttendanceDao(db).logAttendance('entry', '2026-11-02', 'attended');
      await expectLater(
        db
            .into(db.attendanceLogs)
            .insert(
              AttendanceLogsCompanion.insert(
                id: 'duplicate',
                entryId: 'entry',
                date: '2026-11-02',
                status: 'absent',
              ),
            ),
        throwsA(anything),
      );
    },
  );

  test(
    'schema 4 upgrade keeps latest attendance and archives older rows',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'isked-migration-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/synthetic.sqlite');
      final old = AppDatabase.forTesting(NativeDatabase(file));
      await seed(old);
      await old.customStatement('DROP INDEX IF EXISTS attendance_entry_date');
      await old.customStatement(
        "INSERT INTO attendance_logs (id, entry_id, date, status, notes, created_at) VALUES ('older', 'entry', '2026-11-02', 'absent', 'original note', 100), ('newer', 'entry', '2026-11-02', 'attended', 'latest note', 200)",
      );
      await old.close();
      final upgraded = AppDatabase.forTesting(
        NativeDatabase(
          file,
          setup: (raw) => raw.execute('PRAGMA user_version = 4'),
        ),
      );
      addTearDown(upgraded.close);
      final rows = await upgraded.select(upgraded.attendanceLogs).get();
      expect(rows.single.id, 'newer');
      final recovery = await upgraded
          .customSelect('SELECT * FROM attendance_log_duplicates')
          .get();
      expect(recovery.single.read<String>('id'), 'older');
      expect(recovery.single.read<String>('notes'), 'original note');
      expect(
        (await upgraded.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        upgraded.schemaVersion,
      );
    },
  );
}
