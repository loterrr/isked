import type { ScheduleEntry } from '../types/models';
import { durationBetweenMinutes, isoDayOfWeek, timeStringToMinutes, todayAt } from './timeUtils';

export interface FreeTimeSlot {
  startTime: string;
  endTime: string;
  durationMinutes: number;
}

export interface ScheduleConflict {
  eventA: ScheduleEntry;
  eventB: ScheduleEntry;
  overlapMinutes: number;
}

export interface DayStats {
  classCount: number;
  scheduledTimeMinutes: number;
  freeTimeMinutes: number;
}

export interface ScheduleState {
  currentEvent: ScheduleEntry | null;
  nextEvent: ScheduleEntry | null;
  todayEvents: ScheduleEntry[];
  upcomingEvents: ScheduleEntry[];
  completedEvents: ScheduleEntry[];
  freeTimeSlots: FreeTimeSlot[];
  conflicts: ScheduleConflict[];
  dayStats: DayStats;
  nextDayFirstEvent: ScheduleEntry | null;
  nextDayOfWeek: number | null;
  hasEvents: boolean;
  isDoneForToday: boolean;
  hasNoSchedule: boolean;
}

function sortEntriesByStart(entries: ScheduleEntry[]): ScheduleEntry[] {
  return [...entries].sort(
    (a, b) => timeStringToMinutes(a.startTime) - timeStringToMinutes(b.startTime),
  );
}

function calculateFreeTime(sortedEvents: ScheduleEntry[]): FreeTimeSlot[] {
  if (sortedEvents.length < 2) return [];
  const slots: FreeTimeSlot[] = [];
  let maxEndMin = timeStringToMinutes(sortedEvents[0].endTime);
  let maxEndStr = sortedEvents[0].endTime;

  for (let i = 1; i < sortedEvents.length; i++) {
    const next = sortedEvents[i];
    const startNext = timeStringToMinutes(next.startTime);
    const endNext = timeStringToMinutes(next.endTime);

    if (startNext > maxEndMin) {
      slots.push({
        startTime: maxEndStr,
        endTime: next.startTime,
        durationMinutes: startNext - maxEndMin,
      });
    }
    if (endNext > maxEndMin) {
      maxEndMin = endNext;
      maxEndStr = next.endTime;
    }
  }
  return slots;
}

function detectConflictsInDay(sortedEvents: ScheduleEntry[]): ScheduleConflict[] {
  const conflicts: ScheduleConflict[] = [];
  for (let i = 0; i < sortedEvents.length; i++) {
    for (let j = i + 1; j < sortedEvents.length; j++) {
      const aStart = timeStringToMinutes(sortedEvents[i].startTime);
      const aEnd = timeStringToMinutes(sortedEvents[i].endTime);
      const bStart = timeStringToMinutes(sortedEvents[j].startTime);
      const bEnd = timeStringToMinutes(sortedEvents[j].endTime);
      if (aStart < bEnd && bStart < aEnd) {
        const overlapStart = Math.max(aStart, bStart);
        const overlapEnd = Math.min(aEnd, bEnd);
        conflicts.push({
          eventA: sortedEvents[i],
          eventB: sortedEvents[j],
          overlapMinutes: overlapEnd - overlapStart,
        });
      }
    }
  }
  return conflicts;
}

function computeDayStats(sortedEvents: ScheduleEntry[]): DayStats {
  if (sortedEvents.length === 0) {
    return { classCount: 0, scheduledTimeMinutes: 0, freeTimeMinutes: 0 };
  }
  let scheduledTimeMinutes = 0;
  for (const event of sortedEvents) {
    scheduledTimeMinutes += Math.max(0, durationBetweenMinutes(event.startTime, event.endTime));
  }
  const lastEnd = Math.max(...sortedEvents.map((e) => timeStringToMinutes(e.endTime)));
  const freeTimeMinutes = Number.isFinite(lastEnd)
    ? calculateFreeTime(sortedEvents).reduce((sum, slot) => sum + slot.durationMinutes, 0)
    : 0;
  return {
    classCount: sortedEvents.length,
    scheduledTimeMinutes,
    freeTimeMinutes,
  };
}

function findNextDayEvent(
  allEntries: ScheduleEntry[],
  currentDow: number,
): { event: ScheduleEntry; dayOfWeek: number } | null {
  for (let offset = 1; offset <= 7; offset++) {
    const targetDow = ((currentDow - 1 + offset) % 7) + 1;
    const dayEntries = sortEntriesByStart(allEntries.filter((e) => e.dayOfWeek === targetDow));
    if (dayEntries.length > 0) {
      return { event: dayEntries[0], dayOfWeek: targetDow };
    }
  }
  return null;
}

export function computeScheduleState(now: Date, allEntries: ScheduleEntry[]): ScheduleState {
  const todayDow = isoDayOfWeek(now);
  const nowMinutes = now.getHours() * 60 + now.getMinutes();

  const todayEvents = sortEntriesByStart(allEntries.filter((e) => e.dayOfWeek === todayDow));

  let currentEvent: ScheduleEntry | null = null;
  const completedEvents: ScheduleEntry[] = [];
  const upcomingEvents: ScheduleEntry[] = [];

  for (const event of todayEvents) {
    const startMin = timeStringToMinutes(event.startTime);
    const endMin = timeStringToMinutes(event.endTime);
    if (nowMinutes >= startMin && nowMinutes < endMin) {
      currentEvent = event;
    } else if (nowMinutes >= endMin) {
      completedEvents.push(event);
    } else {
      upcomingEvents.push(event);
    }
  }

  const nextEvent = upcomingEvents.length > 0 ? upcomingEvents[0] : null;
  const freeTimeSlots = calculateFreeTime(todayEvents);
  const conflicts = detectConflictsInDay(todayEvents);
  const dayStats = computeDayStats(todayEvents);

  let nextDayFirstEvent: ScheduleEntry | null = null;
  let nextDayOfWeek: number | null = null;
  if (!currentEvent && !nextEvent) {
    const next = findNextDayEvent(allEntries, todayDow);
    if (next) {
      nextDayFirstEvent = next.event;
      nextDayOfWeek = next.dayOfWeek;
    }
  }

  const hasEvents = todayEvents.length > 0;
  return {
    currentEvent,
    nextEvent,
    todayEvents,
    upcomingEvents,
    completedEvents,
    freeTimeSlots,
    conflicts,
    dayStats,
    nextDayFirstEvent,
    nextDayOfWeek,
    hasEvents,
    isDoneForToday: currentEvent === null && nextEvent === null && hasEvents,
    hasNoSchedule: todayEvents.length === 0 && nextDayFirstEvent === null,
  };
}

export function detectAllConflicts(entries: ScheduleEntry[]): ScheduleConflict[] {
  const byDay = new Map<number, ScheduleEntry[]>();
  for (const entry of entries) {
    const list = byDay.get(entry.dayOfWeek) ?? [];
    list.push(entry);
    byDay.set(entry.dayOfWeek, list);
  }
  const conflicts: ScheduleConflict[] = [];
  for (const dayEntries of byDay.values()) {
    conflicts.push(...detectConflictsInDay(sortEntriesByStart(dayEntries)));
  }
  return conflicts;
}

export function getCurrentFreeTime(now: Date, entries: ScheduleEntry[]): FreeTimeSlot | null {
  const todayDow = isoDayOfWeek(now);
  const nowMinutes = now.getHours() * 60 + now.getMinutes();
  const todayEvents = sortEntriesByStart(entries.filter((e) => e.dayOfWeek === todayDow));
  const freeSlots = calculateFreeTime(todayEvents);
  for (const slot of freeSlots) {
    const start = timeStringToMinutes(slot.startTime);
    const end = timeStringToMinutes(slot.endTime);
    if (nowMinutes >= start && nowMinutes < end) {
      return slot;
    }
  }
  return null;
}

export function timeUntilNextMs(now: Date, nextEvent: ScheduleEntry | null): number | null {
  if (!nextEvent) return null;
  return todayAt(nextEvent.startTime, now).getTime() - now.getTime();
}

export function timeUntilEndMs(now: Date, currentEvent: ScheduleEntry | null): number | null {
  if (!currentEvent) return null;
  return todayAt(currentEvent.endTime, now).getTime() - now.getTime();
}
