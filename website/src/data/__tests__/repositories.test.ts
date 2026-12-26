import { db } from '../db';
import {
  consolidateAttendanceRows,
  createSchedule,
  deleteScheduleCascade,
  insertStudySessionIdempotent,
  logAttendance,
  resetAllLocalData,
  setShiftDayOverride,
  upsertEntry,
  upsertGrade,
  upsertShiftPattern,
} from '../repositories';
import { setGpaScaleSafely } from '../operationalSettings';
import { SHIFT_PATTERN_PRESETS } from '../../domain/shiftPatternEngine';

describe('repositories & data guards', () => {
  beforeEach(async () => {
    localStorage.clear();
    await resetAllLocalData();
  });

  it('toggles and updates attendance atomically per (entryId, date)', async () => {
    await logAttendance('entry-1', '2026-09-14', 'attended');
    let rows = await db.attendanceLogs.where('entryId').equals('entry-1').toArray();
    expect(rows).toHaveLength(1);
    expect(rows[0].status).toBe('attended');

    // Tapping same status removes the log.
    await logAttendance('entry-1', '2026-09-14', 'attended');
    rows = await db.attendanceLogs.where('entryId').equals('entry-1').toArray();
    expect(rows).toHaveLength(0);

    // Inserting then switching to absent updates in place without duplicating.
    await logAttendance('entry-1', '2026-09-14', 'attended');
    await logAttendance('entry-1', '2026-09-14', 'absent');
    rows = await db.attendanceLogs.where('entryId').equals('entry-1').toArray();
    expect(rows).toHaveLength(1);
    expect(rows[0].status).toBe('absent');
  });

  it('consolidates legacy attendance duplicates keeping newest active row', () => {
    const result = consolidateAttendanceRows([
      {
        id: 'old',
        entryId: 'e1',
        date: '2026-09-14',
        status: 'absent',
        notes: null,
        createdAt: '2026-09-14T08:00:00.000Z',
      },
      {
        id: 'newest',
        entryId: 'e1',
        date: '2026-09-14',
        status: 'attended',
        notes: null,
        createdAt: '2026-09-14T09:00:00.000Z',
      },
      {
        id: 'older',
        entryId: 'e1',
        date: '2026-09-14',
        status: 'cancelled',
        notes: null,
        createdAt: '2026-09-14T07:00:00.000Z',
      },
    ]);
    expect(result.active.map((r) => r.id)).toEqual(['newest']);
    expect(result.duplicates.map((r) => r.id).sort()).toEqual(['old', 'older']);
  });

  it('cascades schedule deletion to entries and attendance logs while keeping unlinked grades', async () => {
    const sched = await createSchedule({ title: 'Fall' });
    const entry = await upsertEntry({
      scheduleId: sched.id,
      title: 'Algorithms',
      description: null,
      dayOfWeek: 1,
      startTime: '09:00',
      endTime: '10:00',
      location: null,
      instructor: null,
      category: 'class',
      color: 0xffff5a36,
      recurrenceRule: null,
      isAllDay: false,
    });
    await logAttendance(entry.id, '2026-09-14', 'attended');
    await upsertGrade({
      scheduleId: sched.id,
      subjectTitle: 'Algorithms',
      courseCode: 'CS 201',
      grade: 1.25,
      units: 3,
      term: 'Fall 2026',
      isPassed: true,
    });

    await deleteScheduleCascade(sched.id);

    expect(await db.schedules.count()).toBe(0);
    expect(await db.scheduleEntries.count()).toBe(0);
    expect(await db.attendanceLogs.count()).toBe(0);
    const remainingGrades = await db.grades.toArray();
    expect(remainingGrades).toHaveLength(1);
    expect(remainingGrades[0].scheduleId).toBeNull();
  });

  it('blocks grading scale changes while grades exist and allows idempotent session inserts', async () => {
    await setGpaScaleSafely('us');
    expect(localStorage.getItem('gpa_scale_type')).toBe('us');

    await upsertGrade({
      scheduleId: null,
      subjectTitle: 'Physics',
      courseCode: 'PHYS 1',
      grade: 3.7,
      units: 3,
      term: 'Fall 2026',
      isPassed: true,
    });

    await expect(setGpaScaleSafely('philippine')).rejects.toThrow(/cannot be changed/i);

    await insertStudySessionIdempotent({
      id: 'session-fixed',
      subjectTitle: 'Physics',
      courseCode: 'PHYS 1',
      scheduleEntryId: null,
      durationMinutes: 25,
      sessionType: 'pomodoro25',
      notes: null,
    });
    await insertStudySessionIdempotent({
      id: 'session-fixed',
      subjectTitle: 'Physics',
      courseCode: 'PHYS 1',
      scheduleEntryId: null,
      durationMinutes: 25,
      sessionType: 'pomodoro25',
      notes: null,
    });
    expect(await db.studySessions.count()).toBe(1);
  });

  it('persists and clears single-day shift pattern overrides', async () => {
    const preset = SHIFT_PATTERN_PRESETS.eightDayRotation;
    const saved = await upsertShiftPattern({
      ...preset,
      startDate: '2026-09-13',
      endDate: '2027-02-25',
      overrides: {},
      isActive: true,
    });
    await setShiftDayOverride(saved.id, '2026-09-15', 'X');
    let fetched = await db.shiftPatterns.get(saved.id);
    expect(fetched?.overrides['2026-09-15']).toBe('X');

    await setShiftDayOverride(saved.id, '2026-09-15', null);
    fetched = await db.shiftPatterns.get(saved.id);
    expect(fetched?.overrides['2026-09-15']).toBeUndefined();
  });

  it('clears timer and fired reminder keys from localStorage on resetAllLocalData', async () => {
    localStorage.setItem('isked_active_study_timer', '{"status":"running"}');
    localStorage.setItem('isked_fired_reminders', '["r1"]');

    await resetAllLocalData();

    expect(localStorage.getItem('isked_active_study_timer')).toBeNull();
    expect(localStorage.getItem('isked_fired_reminders')).toBeNull();
  });
});
