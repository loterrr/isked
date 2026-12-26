import {
  SHIFT_PATTERN_PRESETS,
  expandPatternEntriesForWeek,
  generateWeekSlices,
  resolveActiveShiftAt,
  resolveShiftForDate,
  validateShiftPattern,
} from '../shiftPatternEngine';
import type { ShiftPatternSchedule } from '../../types/models';

function buildEightDaySchedule(): ShiftPatternSchedule {
  const preset = SHIFT_PATTERN_PRESETS.eightDayRotation;
  return {
    id: 'shift-1',
    ...preset,
    startDate: '2026-09-13',
    endDate: '2027-02-25',
    overrides: {},
    isActive: true,
    createdAt: '2026-09-01T00:00:00.000Z',
    updatedAt: '2026-09-01T00:00:00.000Z',
  };
}

describe('shiftPatternEngine', () => {
  it('matches exact 8-day X-X-D-D-S-S-N-N rotation from Sep 13 2026 through Feb 25 2027 across DST', () => {
    const schedule = buildEightDaySchedule();
    expect(resolveShiftForDate(schedule, '2026-09-12')).toBeNull();
    expect(resolveShiftForDate(schedule, '2026-09-13')?.shift.code).toBe('X');
    expect(resolveShiftForDate(schedule, '2026-09-15')?.shift.code).toBe('D');
    expect(resolveShiftForDate(schedule, '2026-10-01')?.shift.code).toBe('D');
    expect(resolveShiftForDate(schedule, '2026-11-01')?.shift.code).toBe('X');
    expect(resolveShiftForDate(schedule, '2026-12-01')?.shift.code).toBe('N');
    expect(resolveShiftForDate(schedule, '2027-01-01')?.shift.code).toBe('N');
    expect(resolveShiftForDate(schedule, '2027-02-01')?.shift.code).toBe('S');
    expect(resolveShiftForDate(schedule, '2027-02-25')?.shift.code).toBe('S');
    expect(resolveShiftForDate(schedule, '2027-02-26')).toBeNull();
  });

  it('detects overnight carry-over shift at 02:00 AM next day', () => {
    const schedule = buildEightDaySchedule();
    // Sep 19 2026 is N (22:00 - 06:00), so at 02:00 on Sep 20 it is still active.
    const status = resolveActiveShiftAt(new Date(2026, 8, 20, 2, 0), [schedule]);
    expect(status?.current?.shift.code).toBe('N');
    expect(status?.current?.date).toBe('2026-09-19');
  });

  it('applies single-day override without shifting surrounding pattern days', () => {
    const schedule = buildEightDaySchedule();
    schedule.overrides = { '2026-09-15': 'X' };
    expect(resolveShiftForDate(schedule, '2026-09-15')?.shift.code).toBe('X');
    expect(resolveShiftForDate(schedule, '2026-09-15')?.isOverride).toBe(true);
    expect(resolveShiftForDate(schedule, '2026-09-16')?.shift.code).toBe('D');
    expect(resolveShiftForDate(schedule, '2026-09-16')?.isOverride).toBe(false);
  });

  it('validates date ranges, legend references, and fixed weekday rules', () => {
    const schedule = buildEightDaySchedule();
    expect(validateShiftPattern(schedule)).toBeNull();
    expect(validateShiftPattern({ ...schedule, startDate: '2027-03-01' })).toBeTruthy();
    expect(validateShiftPattern({ ...schedule, pattern: ['Z'] })).toBeTruthy();
    expect(validateShiftPattern({ ...schedule, fixedOffDays: [8] })).toBeTruthy();
    expect(validateShiftPattern({ ...schedule, fixedWeekdayShifts: { '0': 'X' } })).toBeTruthy();
    expect(validateShiftPattern({ ...schedule, fixedWeekdayShifts: { '3': 'Z' } })).toBeTruthy();
  });

  it('supports fixedWeekdayShifts (e.g. Wednesday=OFF, Monday=DAY) alongside legacy fixedOffDays', () => {
    const schedule = {
      ...buildEightDaySchedule(),
      fixedWeekdayShifts: { '3': 'X', '1': 'D' },
    };

    // Sep 14 (Mon, normally pattern X) -> pinned D.
    const mon = resolveShiftForDate(schedule, '2026-09-14');
    expect(mon?.shift.code).toBe('D');
    expect(mon?.isFixedWeekdayRule).toBe(true);
    expect(mon?.isFixedWeeklyOff).toBe(false);

    // Sep 15 (Tue) -> stays pattern D; Sep 16 (Wed) -> pinned X.
    expect(resolveShiftForDate(schedule, '2026-09-15')?.shift.code).toBe('D');
    const wed = resolveShiftForDate(schedule, '2026-09-16');
    expect(wed?.shift.code).toBe('X');
    expect(wed?.isFixedWeekdayRule).toBe(true);
    expect(wed?.isFixedWeeklyOff).toBe(true);
  });

  it('replaces fixed weekly off weekdays without shifting surrounding pattern days', () => {
    const schedule = { ...buildEightDaySchedule(), fixedOffDays: [3] }; // Every Wednesday

    // Sep 15 (Tue) stays D, Sep 16 (Wed, normally 2nd D) becomes OFF, Sep 17 (Thu) stays S.
    expect(resolveShiftForDate(schedule, '2026-09-15')?.shift.code).toBe('D');
    const wed = resolveShiftForDate(schedule, '2026-09-16');
    expect(wed?.shift.code).toBe('X');
    expect(wed?.isFixedWeeklyOff).toBe(true);
    expect(wed?.isOverride).toBe(false);
    expect(resolveShiftForDate(schedule, '2026-09-17')?.shift.code).toBe('S');

    // Explicit per-date override beats fixed weekly off.
    const overridden = { ...schedule, overrides: { '2026-09-16': 'D' } };
    const wedOverridden = resolveShiftForDate(overridden, '2026-09-16');
    expect(wedOverridden?.shift.code).toBe('D');
    expect(wedOverridden?.isOverride).toBe(true);
    expect(wedOverridden?.isFixedWeeklyOff).toBe(false);

    // Weekly virtual entries exclude fixed-off Wednesday.
    const weekKeys = [
      '2026-09-14',
      '2026-09-15',
      '2026-09-16',
      '2026-09-17',
      '2026-09-18',
      '2026-09-19',
      '2026-09-20',
    ];
    const entries = expandPatternEntriesForWeek([schedule], weekKeys);
    expect(entries.some((e) => e.dayOfWeek === 3)).toBe(false);
    expect(entries.some((e) => e.dayOfWeek === 2)).toBe(true);
    expect(entries.some((e) => e.dayOfWeek === 4)).toBe(true);
  });

  it('generates weekly slices across full date range', () => {
    const schedule = buildEightDaySchedule();
    const weeks = generateWeekSlices(schedule);
    expect(weeks).toHaveLength(24);
    expect(weeks[0].startDate).toBe('2026-09-13');
    expect(weeks[0].days[0].resolved?.shift.code).toBe('X');
    expect(weeks[23].endDate).toBe('2027-02-27');
    expect(weeks[23].days.find((d) => d.date === '2027-02-25')?.resolved?.shift.code).toBe('S');
    expect(weeks[23].days.find((d) => d.date === '2027-02-26')?.resolved).toBeNull();
  });
});
