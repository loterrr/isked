import 'package:flutter_test/flutter_test.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/ojt_engine.dart';
import 'package:isked/domain/engine/shift_pattern_engine.dart';

Schedule _makeOjtSchedule({
  String dutyMode = 'fixed',
  int? requiredMinutes = 24 * 60,
  int? offsetMinutes = 0,
  int? breakMinutes = 60,
  String? shiftPatternId,
}) {
  final now = DateTime(2026, 9, 1);
  return Schedule(
    id: 'ojt-1',
    title: 'Engineering Internship',
    description: null,
    academicYear: null,
    term: null,
    startDate: null,
    endDate: null,
    isActive: true,
    scheduleType: 'ojt',
    ojtCompany: 'Acme Corp',
    ojtRole: 'Backend Intern',
    ojtSupervisor: 'Engr. Reyes',
    ojtRequiredMinutes: requiredMinutes,
    ojtCompletedOffsetMinutes: offsetMinutes,
    ojtBreakMinutes: breakMinutes,
    ojtDutyMode: dutyMode,
    ojtShiftPatternId: shiftPatternId,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  test('computes net shift minutes with break deduction and overnight wrap', () {
    expect(OjtEngine.getShiftNetMinutes('08:00', '17:00', 60), 480);
    expect(OjtEngine.getShiftNetMinutes('22:00', '06:00', 60), 420);
    expect(OjtEngine.getShiftNetMinutes('09:00', '09:30', 60), 0);
    expect(OjtEngine.getShiftNetMinutes('invalid', '17:00', 0), 0);
  });

  test('computes fixed weekly OJT progress from attended logs and offset', () {
    final now = DateTime(2026, 9, 8);
    final schedule = _makeOjtSchedule(
      requiredMinutes: 24 * 60,
      offsetMinutes: 8 * 60,
      breakMinutes: 60,
    );
    final entries = [1, 2, 3, 4, 5].map((dow) {
      return ScheduleEntry(
        id: 'entry-$dow',
        scheduleId: 'ojt-1',
        title: 'Duty Shift',
        description: null,
        dayOfWeek: dow,
        startTime: '08:00',
        endTime: '17:00',
        location: 'Acme Corp',
        instructor: 'Engr. Reyes',
        category: 'ojt',
        color: 0xFF00C9A7,
        recurrenceRule: null,
        isAllDay: false,
        createdAt: now,
        updatedAt: now,
      );
    }).toList();

    final logs = [
      AttendanceLog(
        id: 'log-1',
        entryId: 'entry-1',
        date: '2026-09-07',
        status: 'attended',
        notes: null,
        createdAt: now,
      ),
      AttendanceLog(
        id: 'log-2',
        entryId: 'entry-2',
        date: '2026-09-08',
        status: 'absent',
        notes: null,
        createdAt: now,
      ),
      AttendanceLog(
        id: 'log-unrelated',
        entryId: 'other-entry',
        date: '2026-09-08',
        status: 'attended',
        notes: null,
        createdAt: now,
      ),
    ];

    final summary = OjtEngine.computeOjtProgress(
      schedule: schedule,
      entries: entries,
      attendanceLogs: logs,
      today: now,
    );

    expect(summary.offsetMinutes, 480);
    expect(summary.loggedMinutes, 480);
    expect(summary.completedMinutes, 960);
    expect(summary.remainingMinutes, 480);
    expect(summary.weeklyCapacityMinutes, 2400);
    expect(summary.attendedDaysCount, 1);
    expect(summary.absentDaysCount, 1);
    expect(summary.percentComplete, closeTo((960 / 1440) * 100, 0.01));
    expect(summary.estimatedFinishDate, '2026-09-09');
  });

  test('computes rotating OJT progress from shiftPattern attendanceLogs', () {
    final now = DateTime(2026, 9, 3);
    final schedule = _makeOjtSchedule(
      dutyMode: 'rotating',
      requiredMinutes: 22 * 60,
      offsetMinutes: 0,
      breakMinutes: 60,
      shiftPatternId: 'sp-1',
    );
    const pattern = ShiftPatternModel(
      id: 'sp-1',
      title: 'Plant Rotation',
      startDate: '2026-09-01',
      endDate: '2026-10-31',
      weekStartsSunday: false,
      legend: [
        ShiftTypeDef(
          code: 'D',
          label: 'DAY',
          isOff: false,
          startTime: '07:00',
          endTime: '19:00',
          color: '#BBF7D0',
        ),
        ShiftTypeDef(
          code: 'X',
          label: 'OFF',
          isOff: true,
          startTime: '',
          endTime: '',
          color: '#E2E8F0',
        ),
      ],
      pattern: ['D', 'D', 'X', 'X'],
      attendanceLogs: {
        '2026-09-01': 'attended',
        '2026-09-02': 'attended',
        '2026-09-03': 'attended',
      },
    );

    final summary = OjtEngine.computeOjtProgress(
      schedule: schedule,
      entries: const [],
      attendanceLogs: const [],
      shiftPattern: pattern,
      today: now,
    );

    expect(summary.loggedMinutes, 22 * 60);
    expect(summary.remainingMinutes, 0);
    expect(summary.percentComplete, 100.0);
    expect(summary.estimatedFinishDate, '2026-09-03');
  });
}
