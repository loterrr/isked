import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/data/database/daos/schedule_entry_dao.dart';
import 'package:isked/data/database/daos/schedule_dao.dart';

void main() {
  late AppDatabase db;
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db
        .into(db.schedules)
        .insert(SchedulesCompanion.insert(id: 's', title: 'Schedule'));
    for (final id in ['first', 'second']) {
      await db
          .into(db.scheduleEntries)
          .insert(
            ScheduleEntriesCompanion.insert(
              id: id,
              scheduleId: 's',
              title: id,
              dayOfWeek: 1,
              startTime: '08:00',
              endTime: '09:00',
            ),
          );
      await db
          .into(db.attendanceLogs)
          .insert(
            AttendanceLogsCompanion.insert(
              id: id,
              entryId: id,
              date: '2026-10-05',
              status: 'present',
            ),
          );
    }
  });
  tearDown(() => db.close());
  test('entry deletion removes only its attendance', () async {
    await ScheduleEntryDao(db).deleteEntry('first');
    final logs = await db.select(db.attendanceLogs).get();
    expect(logs.single.entryId, 'second');
    expect(await ScheduleEntryDao(db).getById('first'), isNull);
  });
  test(
    'schedule deletion removes child entries and attendance together',
    () async {
      await ScheduleDao(db).deleteSchedule('s');
      expect(await db.select(db.schedules).get(), isEmpty);
      expect(await db.select(db.scheduleEntries).get(), isEmpty);
      expect(await db.select(db.attendanceLogs).get(), isEmpty);
    },
  );
}
