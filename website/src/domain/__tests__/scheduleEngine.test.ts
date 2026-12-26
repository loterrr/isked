import { computeScheduleState, detectAllConflicts } from '../scheduleEngine';
import { eventError } from '../scheduleValidation';
import type { ScheduleEntry } from '../../types/models';

const makeEntry = (overrides: Partial<ScheduleEntry>): ScheduleEntry => ({
  id: 'e1',
  scheduleId: 's1',
  title: 'CS 101',
  description: null,
  dayOfWeek: 1,
  startTime: '09:00',
  endTime: '10:30',
  location: 'Room 302',
  instructor: 'Prof. Cruz',
  category: 'class',
  color: 0xffff5a36,
  recurrenceRule: null,
  isAllDay: false,
  createdAt: '2026-09-01T00:00:00.000Z',
  updatedAt: '2026-09-01T00:00:00.000Z',
  ...overrides,
});

describe('scheduleEngine & scheduleValidation', () => {
  it('computes current, completed, upcoming, free slots, and day stats', () => {
    const entries = [
      makeEntry({ id: '1', startTime: '08:00', endTime: '09:00' }),
      makeEntry({ id: '2', startTime: '09:30', endTime: '11:00' }),
      makeEntry({ id: '3', startTime: '13:00', endTime: '14:00' }),
    ];
    // Mon Sep 14 2026 at 10:00 AM
    const state = computeScheduleState(new Date(2026, 8, 14, 10, 0), entries);
    expect(state.completedEvents.map((e) => e.id)).toEqual(['1']);
    expect(state.currentEvent?.id).toBe('2');
    expect(state.nextEvent?.id).toBe('3');
    expect(state.freeTimeSlots).toHaveLength(2);
    expect(state.dayStats.classCount).toBe(3);
    expect(state.dayStats.scheduledTimeMinutes).toBe(210);
    expect(state.dayStats.freeTimeMinutes).toBe(150);
  });

  it('finds next-day event wrapping from Sunday to Monday', () => {
    const entries = [makeEntry({ id: 'mon', dayOfWeek: 1, startTime: '08:00', endTime: '09:00' })];
    // Sun Sep 13 2026 at 20:00
    const state = computeScheduleState(new Date(2026, 8, 13, 20, 0), entries);
    expect(state.currentEvent).toBeNull();
    expect(state.nextEvent).toBeNull();
    expect(state.nextDayFirstEvent?.id).toBe('mon');
    expect(state.nextDayOfWeek).toBe(1);
  });

  it('detects overlap conflicts across days and validates intervals', () => {
    const entries = [
      makeEntry({ id: 'a', dayOfWeek: 2, startTime: '10:00', endTime: '11:30' }),
      makeEntry({ id: 'b', dayOfWeek: 2, startTime: '11:00', endTime: '12:00' }),
    ];
    const conflicts = detectAllConflicts(entries);
    expect(conflicts).toHaveLength(1);
    expect(conflicts[0].overlapMinutes).toBe(30);

    expect(eventError({ title: 'Class', weekday: 1, start: '09:00', end: '10:00' })).toBeTruthy();
    expect(eventError({ title: 'Math 1', weekday: 1, start: '10:00', end: '09:00' })).toBe(
      'End time must be after start time.',
    );
    expect(eventError({ title: 'Math 1', weekday: 1, start: '09:00', end: '10:00' })).toBeNull();
  });

  it('computes free time and day stats accurately when classes overlap', () => {
    const entries = [
      makeEntry({ id: 'a', startTime: '08:00', endTime: '11:00' }), // 180m, ends latest before gap
      makeEntry({ id: 'b', startTime: '09:00', endTime: '10:00' }), // 60m, nested inside a
      makeEntry({ id: 'c', startTime: '12:00', endTime: '13:00' }), // 60m, 11:00-12:00 is 60m free
    ];

    const state = computeScheduleState(new Date(2026, 8, 14, 9, 30), entries);
    expect(state.freeTimeSlots).toEqual([
      { startTime: '11:00', endTime: '12:00', durationMinutes: 60 },
    ]);
    expect(state.dayStats.classCount).toBe(3);
    expect(state.dayStats.scheduledTimeMinutes).toBe(300);
    expect(state.dayStats.freeTimeMinutes).toBe(60);
  });
});
