import { db } from '../db';
import {
  createOjtScheduleWithSetup,
  createSchedule,
  deleteScheduleCascade,
  deleteShiftPattern,
  logShiftAttendance,
  resetAllLocalData,
  toggleScheduleActive,
  toggleShiftPatternActive,
  upsertShiftPattern,
} from '../repositories';
import { SHIFT_PATTERN_PRESETS } from '../../domain/shiftPatternEngine';

describe('repositories OJT & exclusive mode', () => {
  beforeEach(async () => {
    localStorage.clear();
    await resetAllLocalData();
  });

  it('enforces Exclusive Mode between Class and OJT schedules including linked shiftPatterns', async () => {
    const classSched = await createSchedule({
      title: '1st Sem Classes',
      scheduleType: 'class',
      isActive: true,
    });
    const standalonePattern = await upsertShiftPattern({
      ...SHIFT_PATTERN_PRESETS.eightDayRotation,
      startDate: '2026-09-01',
      endDate: '2026-10-31',
      overrides: {},
      isActive: true,
    });

    const ojtSetup = await createOjtScheduleWithSetup({
      title: 'Plant OJT',
      ojtCompany: 'GridTech Corp',
      ojtRole: 'ECE Intern',
      ojtRequiredMinutes: 300 * 60,
      dutyMode: 'rotating',
      rotatingConfig: {
        startDate: '2026-09-01',
        endDate: '2026-12-01',
        weekStartsSunday: false,
        legend: SHIFT_PATTERN_PRESETS.fourOnFourOff.legend,
        pattern: SHIFT_PATTERN_PRESETS.fourOnFourOff.pattern,
      },
    });

    // Activating OJT pauses Class schedules and unrelated shiftPatterns, keeping linked pattern active.
    expect((await db.schedules.get(classSched.id))?.isActive).toBe(false);
    expect((await db.schedules.get(ojtSetup.schedule.id))?.isActive).toBe(true);
    expect((await db.shiftPatterns.get(standalonePattern.id))?.isActive).toBe(false);
    expect((await db.shiftPatterns.get(ojtSetup.shiftPattern!.id))?.isActive).toBe(true);

    // Re-activating Class pauses OJT and its linked shift pattern.
    await toggleScheduleActive(classSched.id, true);
    expect((await db.schedules.get(classSched.id))?.isActive).toBe(true);
    expect((await db.schedules.get(ojtSetup.schedule.id))?.isActive).toBe(false);
    expect((await db.shiftPatterns.get(ojtSetup.shiftPattern!.id))?.isActive).toBe(false);

    // Re-activating OJT pauses Class again and wakes linked shift pattern.
    await toggleScheduleActive(ojtSetup.schedule.id, true);
    expect((await db.schedules.get(classSched.id))?.isActive).toBe(false);
    expect((await db.schedules.get(ojtSetup.schedule.id))?.isActive).toBe(true);
    expect((await db.shiftPatterns.get(ojtSetup.shiftPattern!.id))?.isActive).toBe(true);
  });

  it('creates fixed weekly OJT entries, logs shift attendance, and cascades deletion', async () => {
    const fixedSetup = await createOjtScheduleWithSetup({
      title: 'Web Dev Internship',
      ojtCompany: 'Acme Co',
      ojtRole: 'Frontend Intern',
      ojtRequiredMinutes: 486 * 60,
      ojtBreakMinutes: 60,
      dutyMode: 'fixed',
      fixedConfig: {
        daysOfWeek: [1, 2, 3, 4, 5],
        startTime: '08:00',
        endTime: '17:00',
      },
    });

    expect(fixedSetup.entries).toHaveLength(5);
    expect(fixedSetup.entries.every((e) => e.category === 'ojt')).toBe(true);

    const rotatingSetup = await createOjtScheduleWithSetup({
      title: 'Hospital Rotation',
      ojtCompany: 'City General',
      ojtRole: 'Nursing Intern',
      ojtRequiredMinutes: 240 * 60,
      dutyMode: 'rotating',
      rotatingConfig: {
        startDate: '2026-09-01',
        endDate: '2026-11-30',
        weekStartsSunday: true,
        legend: SHIFT_PATTERN_PRESETS.eightDayRotation.legend,
        pattern: SHIFT_PATTERN_PRESETS.eightDayRotation.pattern,
      },
    });
    const patId = rotatingSetup.shiftPattern!.id;

    await logShiftAttendance(patId, '2026-09-03', 'attended');
    expect((await db.shiftPatterns.get(patId))?.attendanceLogs?.['2026-09-03']).toBe('attended');

    await logShiftAttendance(patId, '2026-09-03', null);
    expect((await db.shiftPatterns.get(patId))?.attendanceLogs?.['2026-09-03']).toBeUndefined();

    await deleteScheduleCascade(rotatingSetup.schedule.id);
    expect(await db.schedules.get(rotatingSetup.schedule.id)).toBeUndefined();
    expect(await db.shiftPatterns.get(patId)).toBeUndefined();
  });

  it('clears ojtShiftPatternId on deleteShiftPattern and enforces Exclusive Mode on toggle/upsert', async () => {
    const classSched = await createSchedule({
      title: 'Class Schedule',
      scheduleType: 'class',
      isActive: true,
    });
    const ojtSetup = await createOjtScheduleWithSetup({
      title: 'Plant OJT',
      ojtCompany: 'GridTech Corp',
      ojtRole: 'ECE Intern',
      ojtRequiredMinutes: 200 * 60,
      dutyMode: 'rotating',
      rotatingConfig: {
        startDate: '2026-09-01',
        endDate: '2026-12-01',
        weekStartsSunday: false,
        legend: SHIFT_PATTERN_PRESETS.fourOnFourOff.legend,
        pattern: SHIFT_PATTERN_PRESETS.fourOnFourOff.pattern,
      },
    });
    const linkedPatId = ojtSetup.shiftPattern!.id;

    // Deactivating linked pattern also deactivates its linked OJT schedule.
    await toggleShiftPatternActive(linkedPatId, false);
    expect((await db.shiftPatterns.get(linkedPatId))?.isActive).toBe(false);
    expect((await db.schedules.get(ojtSetup.schedule.id))?.isActive).toBe(false);

    // Re-activating Class, then activating linked pattern enforces Exclusive Mode and wakes OJT.
    await toggleScheduleActive(classSched.id, true);
    await toggleShiftPatternActive(linkedPatId, true);
    expect((await db.shiftPatterns.get(linkedPatId))?.isActive).toBe(true);
    expect((await db.schedules.get(ojtSetup.schedule.id))?.isActive).toBe(true);
    expect((await db.schedules.get(classSched.id))?.isActive).toBe(false);

    // Upserting an active standalone pattern pauses active OJT schedules and their linked patterns.
    const standalone = await upsertShiftPattern({
      ...SHIFT_PATTERN_PRESETS.eightDayRotation,
      startDate: '2026-09-01',
      endDate: '2026-10-31',
      overrides: {},
      isActive: true,
    });
    expect((await db.shiftPatterns.get(standalone.id))?.isActive).toBe(true);
    expect((await db.schedules.get(ojtSetup.schedule.id))?.isActive).toBe(false);
    expect((await db.shiftPatterns.get(linkedPatId))?.isActive).toBe(false);

    // Toggling standalone pattern back on after OJT is active pauses OJT + linked pattern.
    await toggleScheduleActive(ojtSetup.schedule.id, true);
    await toggleShiftPatternActive(standalone.id, true);
    expect((await db.shiftPatterns.get(standalone.id))?.isActive).toBe(true);
    expect((await db.schedules.get(ojtSetup.schedule.id))?.isActive).toBe(false);
    expect((await db.shiftPatterns.get(linkedPatId))?.isActive).toBe(false);

    // Deleting a linked shift pattern clears ojtShiftPatternId without deleting the schedule.
    await deleteShiftPattern(linkedPatId);
    expect(await db.shiftPatterns.get(linkedPatId)).toBeUndefined();
    const updatedOjt = await db.schedules.get(ojtSetup.schedule.id);
    expect(updatedOjt).toBeDefined();
    expect(updatedOjt?.ojtShiftPatternId).toBeNull();
  });

  it('rejects reversed dates and invalid rotating shift patterns in createOjtScheduleWithSetup', async () => {
    await expect(
      createOjtScheduleWithSetup({
        title: 'Bad Dates OJT',
        ojtCompany: 'Acme',
        ojtRole: 'Intern',
        ojtRequiredMinutes: 600,
        startDate: '2026-12-01',
        endDate: '2026-09-01',
        dutyMode: 'fixed',
        fixedConfig: {
          daysOfWeek: [1, 2],
          startTime: '08:00',
          endTime: '17:00',
        },
      }),
    ).rejects.toThrow();

    await expect(
      createOjtScheduleWithSetup({
        title: 'Bad Pattern OJT',
        ojtCompany: 'Acme',
        ojtRole: 'Intern',
        ojtRequiredMinutes: 600,
        dutyMode: 'rotating',
        rotatingConfig: {
          startDate: '2026-09-01',
          endDate: '2026-12-01',
          weekStartsSunday: false,
          legend: SHIFT_PATTERN_PRESETS.fourOnFourOff.legend,
          pattern: [],
        },
      }),
    ).rejects.toThrow();
  });
});
