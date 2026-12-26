import { describe, expect, it } from 'vitest';
import type { AttendanceLog, Schedule, ScheduleEntry, ShiftPatternSchedule } from '../../types/models';
import {
  computeOjtProgress,
  computeWeeklyCapacityMinutes,
  formatMinutesAsHours,
  getScheduleType,
  getShiftNetMinutes,
} from '../ojtEngine';

function makeOjtSchedule(overrides: Partial<Schedule> = {}): Schedule {
  return {
    id: 'ojt-1',
    title: 'Software Engineering Intern',
    description: null,
    academicYear: null,
    term: null,
    startDate: '2026-09-01',
    endDate: '2026-12-15',
    isActive: true,
    scheduleType: 'ojt',
    ojtCompany: 'Acme Corp',
    ojtRole: 'Backend Intern',
    ojtSupervisor: 'Engr. Cruz',
    ojtRequiredMinutes: 486 * 60,
    ojtCompletedOffsetMinutes: 0,
    ojtBreakMinutes: 60,
    ojtDutyMode: 'fixed',
    ojtShiftPatternId: null,
    createdAt: '2026-09-01T00:00:00Z',
    updatedAt: '2026-09-01T00:00:00Z',
    ...overrides,
  };
}

describe('ojtEngine', () => {
  it('defaults undefined scheduleType to class', () => {
    expect(getScheduleType({ scheduleType: undefined })).toBe('class');
    expect(getScheduleType({ scheduleType: 'ojt' })).toBe('ojt');
  });

  it('computes net shift minutes with break deduction and overnight wrap', () => {
    expect(getShiftNetMinutes('08:00', '17:00', 60)).toBe(480);
    expect(getShiftNetMinutes('22:00', '06:00', 60)).toBe(420);
    expect(getShiftNetMinutes('09:00', '09:30', 60)).toBe(0);
    expect(getShiftNetMinutes('bad', '17:00', 0)).toBe(0);
  });

  it('formats minutes as hours and minutes', () => {
    expect(formatMinutesAsHours(480)).toBe('8h');
    expect(formatMinutesAsHours(510)).toBe('8h 30m');
  });

  it('computes fixed weekly OJT progress from attended logs and prior offset', () => {
    const schedule = makeOjtSchedule({
      ojtRequiredMinutes: 24 * 60,
      ojtCompletedOffsetMinutes: 8 * 60,
      ojtBreakMinutes: 60,
    });
    const entries: ScheduleEntry[] = [1, 2, 3, 4, 5].map((day) => ({
      id: `entry-${day}`,
      scheduleId: 'ojt-1',
      title: 'Duty Shift',
      description: null,
      dayOfWeek: day,
      startTime: '08:00',
      endTime: '17:00',
      location: 'Acme Corp',
      instructor: 'Engr. Cruz',
      category: 'ojt',
      color: 0xff00c9a7,
      recurrenceRule: null,
      isAllDay: false,
      createdAt: '2026-09-01T00:00:00Z',
      updatedAt: '2026-09-01T00:00:00Z',
    }));
    const logs: AttendanceLog[] = [
      {
        id: 'log-1',
        entryId: 'entry-1',
        date: '2026-09-07',
        status: 'attended',
        notes: null,
        createdAt: '2026-09-07T08:00:00Z',
      },
      {
        id: 'log-2',
        entryId: 'entry-2',
        date: '2026-09-08',
        status: 'absent',
        notes: null,
        createdAt: '2026-09-08T08:00:00Z',
      },
      {
        id: 'log-other',
        entryId: 'unrelated-entry',
        date: '2026-09-08',
        status: 'attended',
        notes: null,
        createdAt: '2026-09-08T08:00:00Z',
      },
    ];

    const summary = computeOjtProgress({
      schedule,
      entries,
      attendanceLogs: logs,
      today: new Date(2026, 8, 8),
    });

    expect(summary.offsetMinutes).toBe(480);
    expect(summary.loggedMinutes).toBe(480);
    expect(summary.completedMinutes).toBe(960);
    expect(summary.remainingMinutes).toBe(480);
    expect(summary.weeklyCapacityMinutes).toBe(2400);
    expect(summary.attendedDaysCount).toBe(1);
    expect(summary.absentDaysCount).toBe(1);
    expect(summary.percentComplete).toBeCloseTo((960 / 1440) * 100, 4);
    expect(summary.estimatedFinishDate).toBe('2026-09-09');
  });

  it('computes rotating OJT progress from shift pattern attendanceLogs', () => {
    const schedule = makeOjtSchedule({
      ojtRequiredMinutes: 22 * 60,
      ojtCompletedOffsetMinutes: 0,
      ojtBreakMinutes: 60,
      ojtDutyMode: 'rotating',
      ojtShiftPatternId: 'sp-1',
    });
    const shiftPattern: ShiftPatternSchedule = {
      id: 'sp-1',
      title: 'Plant Duty',
      startDate: '2026-09-01',
      endDate: '2026-10-31',
      weekStartsSunday: false,
      legend: [
        { code: 'D', label: 'DAY', isOff: false, startTime: '07:00', endTime: '19:00', color: '#BBF7D0' },
        { code: 'X', label: 'OFF', isOff: true, startTime: '', endTime: '', color: '#E2E8F0' },
      ],
      pattern: ['D', 'D', 'X', 'X'],
      overrides: {},
      attendanceLogs: {
        '2026-09-01': 'attended',
        '2026-09-02': 'attended',
        '2026-09-03': 'attended', // OFF day -> 0 net minutes
      },
      isActive: true,
      createdAt: '2026-09-01T00:00:00Z',
      updatedAt: '2026-09-01T00:00:00Z',
    };

    const summary = computeOjtProgress({
      schedule,
      entries: [],
      attendanceLogs: [],
      shiftPattern,
      today: new Date(2026, 8, 3),
    });

    // Two 12h shifts minus 1h break each = 22h = completed!
    expect(summary.loggedMinutes).toBe(22 * 60);
    expect(summary.remainingMinutes).toBe(0);
    expect(summary.percentComplete).toBe(100);
    expect(summary.estimatedFinishDate).toBe('2026-09-03');
  });

  it('respects weekday-pinned OFF days in rotating weekly capacity', () => {
    const schedule = makeOjtSchedule({
      ojtBreakMinutes: 60,
      ojtDutyMode: 'rotating',
      ojtShiftPatternId: 'sp-pin',
    });
    const shiftPattern: ShiftPatternSchedule = {
      id: 'sp-pin',
      title: 'Daily Work Except Sunday',
      startDate: '2026-09-07', // Monday
      endDate: '2026-12-31',
      weekStartsSunday: false,
      legend: [
        { code: 'D', label: 'DAY', isOff: false, startTime: '08:00', endTime: '17:00', color: '#BBF7D0' },
        { code: 'X', label: 'OFF', isOff: true, startTime: '', endTime: '', color: '#E2E8F0' },
      ],
      pattern: ['D'],
      fixedOffDays: [7], // Sunday pinned OFF
      overrides: {},
      attendanceLogs: {},
      isActive: true,
      createdAt: '2026-09-01T00:00:00Z',
      updatedAt: '2026-09-01T00:00:00Z',
    };

    // 6 working days * 8h = 48h = 2880m per week
    expect(
      computeWeeklyCapacityMinutes({
        schedule,
        entries: [],
        shiftPattern,
      }),
    ).toBe(6 * 480);
  });

  it('starts projection at future schedule.startDate', () => {
    const schedule = makeOjtSchedule({
      startDate: '2026-09-14', // Monday
      ojtRequiredMinutes: 16 * 60,
      ojtCompletedOffsetMinutes: 0,
      ojtBreakMinutes: 60,
    });
    const entries: ScheduleEntry[] = [1, 2, 3, 4, 5].map((day) => ({
      id: `entry-${day}`,
      scheduleId: 'ojt-1',
      title: 'Duty Shift',
      description: null,
      dayOfWeek: day,
      startTime: '08:00',
      endTime: '17:00',
      location: 'Acme Corp',
      instructor: 'Engr. Cruz',
      category: 'ojt',
      color: 0xff00c9a7,
      recurrenceRule: null,
      isAllDay: false,
      createdAt: '2026-09-01T00:00:00Z',
      updatedAt: '2026-09-01T00:00:00Z',
    }));

    const summary = computeOjtProgress({
      schedule,
      entries,
      attendanceLogs: [],
      today: new Date(2026, 8, 8), // 2026-09-08
    });

    // Starts on 2026-09-14 (8h) and finishes on 2026-09-15 (8h)
    expect(summary.estimatedFinishDate).toBe('2026-09-15');
  });

  it('includes unlogged today in finish date projection for fixed and rotating modes', () => {
    const fixedSchedule = makeOjtSchedule({
      startDate: '2026-09-01',
      ojtRequiredMinutes: 8 * 60,
      ojtCompletedOffsetMinutes: 0,
      ojtBreakMinutes: 60,
    });
    const entries: ScheduleEntry[] = [
      {
        id: 'entry-tue',
        scheduleId: 'ojt-1',
        title: 'Duty Shift',
        description: null,
        dayOfWeek: 2, // Tuesday
        startTime: '08:00',
        endTime: '17:00',
        location: 'Acme Corp',
        instructor: 'Engr. Cruz',
        category: 'ojt',
        color: 0xff00c9a7,
        recurrenceRule: null,
        isAllDay: false,
        createdAt: '2026-09-01T00:00:00Z',
        updatedAt: '2026-09-01T00:00:00Z',
      },
    ];

    const fixedSummary = computeOjtProgress({
      schedule: fixedSchedule,
      entries,
      attendanceLogs: [],
      today: new Date(2026, 8, 8), // Tuesday 2026-09-08, unlogged
    });
    expect(fixedSummary.estimatedFinishDate).toBe('2026-09-08');

    const rotatingSchedule = makeOjtSchedule({
      startDate: '2026-09-01',
      ojtRequiredMinutes: 11 * 60,
      ojtCompletedOffsetMinutes: 0,
      ojtBreakMinutes: 60,
      ojtDutyMode: 'rotating',
      ojtShiftPatternId: 'sp-rot',
    });
    const shiftPattern: ShiftPatternSchedule = {
      id: 'sp-rot',
      title: 'Rotating Duty',
      startDate: '2026-09-01',
      endDate: '2026-10-31',
      weekStartsSunday: false,
      legend: [
        { code: 'D', label: 'DAY', isOff: false, startTime: '07:00', endTime: '19:00', color: '#BBF7D0' },
        { code: 'X', label: 'OFF', isOff: true, startTime: '', endTime: '', color: '#E2E8F0' },
      ],
      pattern: ['D', 'X'],
      overrides: {},
      attendanceLogs: {},
      isActive: true,
      createdAt: '2026-09-01T00:00:00Z',
      updatedAt: '2026-09-01T00:00:00Z',
    };

    const rotatingSummary = computeOjtProgress({
      schedule: rotatingSchedule,
      entries: [],
      attendanceLogs: [],
      shiftPattern,
      today: new Date(2026, 8, 3), // 2026-09-03 is a 'D' shift, unlogged
    });
    expect(rotatingSummary.estimatedFinishDate).toBe('2026-09-03');
  });
});
