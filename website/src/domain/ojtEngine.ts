import type {
  AttendanceLog,
  OjtDutyMode,
  Schedule,
  ScheduleEntry,
  ScheduleType,
  ShiftPatternSchedule,
} from '../types/models';
import {
  addDaysToYmd,
  getEffectiveWeekdayRules,
  getIsoWeekdayForYmd,
  resolveShiftForDate,
} from './shiftPatternEngine';
import { formatLocalDateKey, isoDayOfWeek, timeStringToMinutes } from './timeUtils';

export const OJT_HOUR_PRESETS = [240, 300, 486, 600] as const;

export interface OjtProgressSummary {
  requiredMinutes: number;
  loggedMinutes: number;
  offsetMinutes: number;
  completedMinutes: number;
  remainingMinutes: number;
  percentComplete: number;
  weeklyCapacityMinutes: number;
  attendedDaysCount: number;
  absentDaysCount: number;
  estimatedFinishDate: string | null;
}

export function getScheduleType(schedule: Pick<Schedule, 'scheduleType'> | null | undefined): ScheduleType {
  return schedule?.scheduleType === 'ojt' ? 'ojt' : 'class';
}

export function getOjtDutyMode(schedule: Pick<Schedule, 'ojtDutyMode'> | null | undefined): OjtDutyMode {
  return schedule?.ojtDutyMode === 'rotating' ? 'rotating' : 'fixed';
}

/**
 * Compute net duty minutes for a shift window after deducting break duration.
 * Supports overnight shifts where endTime is numerically earlier than startTime.
 */
export function getShiftNetMinutes(
  startTime: string,
  endTime: string,
  breakMinutes = 0,
): number {
  if (!/^\d{2}:\d{2}$/.test(startTime) || !/^\d{2}:\d{2}$/.test(endTime)) {
    return 0;
  }
  const start = timeStringToMinutes(startTime);
  const end = timeStringToMinutes(endTime);
  if (Number.isNaN(start) || Number.isNaN(end) || start === end) {
    return 0;
  }
  let raw = end - start;
  if (raw < 0) {
    raw += 1440;
  }
  return Math.max(0, raw - Math.max(0, breakMinutes));
}

export function formatMinutesAsHours(totalMinutes: number): string {
  const safe = Math.max(0, Math.round(totalMinutes));
  const hours = Math.floor(safe / 60);
  const mins = safe % 60;
  return mins > 0 ? `${hours}h ${mins}m` : `${hours}h`;
}

function gcd(a: number, b: number): number {
  let x = Math.abs(a);
  let y = Math.abs(b);
  while (y !== 0) {
    const t = y;
    y = x % y;
    x = t;
  }
  return x || 1;
}

function lcm(a: number, b: number): number {
  return (a / gcd(a, b)) * b;
}

export function computeWeeklyCapacityMinutes(params: {
  schedule: Schedule;
  entries: ScheduleEntry[];
  shiftPattern?: ShiftPatternSchedule | null;
}): number {
  const breakMinutes = Math.max(0, params.schedule.ojtBreakMinutes ?? 0);
  const mode = getOjtDutyMode(params.schedule);

  if (mode === 'rotating' && params.shiftPattern && params.shiftPattern.pattern.length > 0) {
    const { pattern, legend, startDate } = params.shiftPattern;
    const legendMap = new Map(legend.map((item) => [item.code, item]));
    const weekdayRules = getEffectiveWeekdayRules(params.shiftPattern);
    const period = lcm(pattern.length, 7);
    let periodMinutes = 0;

    for (let i = 0; i < period; i++) {
      const ymd = addDaysToYmd(startDate, i);
      const iso = getIsoWeekdayForYmd(ymd);
      const code = weekdayRules[String(iso)] ?? pattern[i % pattern.length];
      const def = legendMap.get(code);
      if (def && !def.isOff) {
        periodMinutes += getShiftNetMinutes(def.startTime, def.endTime, breakMinutes);
      }
    }
    return Math.round((periodMinutes / period) * 7);
  }

  return params.entries.reduce(
    (sum, entry) => sum + getShiftNetMinutes(entry.startTime, entry.endTime, breakMinutes),
    0,
  );
}

/**
 * Compute OJT progress by summing prior completed offset minutes with explicitly
 * attended fixed weekly entries or rotating shift dates, and projecting finish date.
 */
export function computeOjtProgress(params: {
  schedule: Schedule;
  entries: ScheduleEntry[];
  attendanceLogs: AttendanceLog[];
  shiftPattern?: ShiftPatternSchedule | null;
  today?: Date;
}): OjtProgressSummary {
  const breakMinutes = Math.max(0, params.schedule.ojtBreakMinutes ?? 0);
  const requiredMinutes = Math.max(0, params.schedule.ojtRequiredMinutes ?? 0);
  const offsetMinutes = Math.max(0, params.schedule.ojtCompletedOffsetMinutes ?? 0);
  const mode = getOjtDutyMode(params.schedule);

  let loggedMinutes = 0;
  let attendedDaysCount = 0;
  let absentDaysCount = 0;

  if (mode === 'rotating' && params.shiftPattern) {
    const logs = params.shiftPattern.attendanceLogs ?? {};
    for (const [ymd, status] of Object.entries(logs)) {
      if (status === 'attended') {
        const resolved = resolveShiftForDate(params.shiftPattern, ymd);
        if (resolved && !resolved.shift.isOff) {
          loggedMinutes += getShiftNetMinutes(
            resolved.shift.startTime,
            resolved.shift.endTime,
            breakMinutes,
          );
          attendedDaysCount += 1;
        }
      } else if (status === 'absent') {
        absentDaysCount += 1;
      }
    }
  } else {
    const entryMap = new Map(params.entries.map((entry) => [entry.id, entry]));
    const attendedDates = new Set<string>();
    const absentDates = new Set<string>();

    for (const log of params.attendanceLogs) {
      const entry = entryMap.get(log.entryId);
      if (!entry) continue;
      if (log.status === 'attended') {
        loggedMinutes += getShiftNetMinutes(entry.startTime, entry.endTime, breakMinutes);
        attendedDates.add(log.date);
      } else if (log.status === 'absent') {
        absentDates.add(log.date);
      }
    }
    attendedDaysCount = attendedDates.size;
    absentDaysCount = absentDates.size;
  }

  const completedMinutes = offsetMinutes + loggedMinutes;
  const remainingMinutes = Math.max(0, requiredMinutes - completedMinutes);
  const percentComplete =
    requiredMinutes > 0 ? Math.min(100, (completedMinutes / requiredMinutes) * 100) : 0;

  const weeklyCapacityMinutes = computeWeeklyCapacityMinutes({
    schedule: params.schedule,
    entries: params.entries,
    shiftPattern: params.shiftPattern,
  });

  const estimatedFinishDate = estimateFinishDate({
    schedule: params.schedule,
    entries: params.entries,
    attendanceLogs: params.attendanceLogs,
    shiftPattern: params.shiftPattern,
    remainingMinutes,
    today: params.today ?? new Date(),
  });

  return {
    requiredMinutes,
    loggedMinutes,
    offsetMinutes,
    completedMinutes,
    remainingMinutes,
    percentComplete,
    weeklyCapacityMinutes,
    attendedDaysCount,
    absentDaysCount,
    estimatedFinishDate,
  };
}

function estimateFinishDate(params: {
  schedule: Schedule;
  entries: ScheduleEntry[];
  attendanceLogs?: AttendanceLog[];
  shiftPattern?: ShiftPatternSchedule | null;
  remainingMinutes: number;
  today: Date;
}): string | null {
  if (params.remainingMinutes <= 0) {
    return formatLocalDateKey(params.today);
  }
  const breakMinutes = Math.max(0, params.schedule.ojtBreakMinutes ?? 0);
  const mode = getOjtDutyMode(params.schedule);
  const todayYmd = formatLocalDateKey(params.today);

  let startCursor: string;
  if (
    params.schedule.startDate &&
    /^\d{4}-\d{2}-\d{2}$/.test(params.schedule.startDate) &&
    params.schedule.startDate > todayYmd
  ) {
    startCursor = params.schedule.startDate;
  } else if (mode === 'rotating' && params.shiftPattern) {
    const todayResolved = resolveShiftForDate(params.shiftPattern, todayYmd);
    const hasWorkingToday =
      todayResolved !== null &&
      !todayResolved.shift.isOff &&
      getShiftNetMinutes(todayResolved.shift.startTime, todayResolved.shift.endTime, breakMinutes) > 0;
    const todayStatus = params.shiftPattern.attendanceLogs?.[todayYmd];
    const isTodayLogged =
      todayStatus === 'attended' || todayStatus === 'absent' || todayStatus === 'cancelled';
    startCursor = hasWorkingToday && !isTodayLogged ? todayYmd : addDaysToYmd(todayYmd, 1);
  } else {
    const todayIso = isoDayOfWeek(params.today);
    const todayEntryIds = new Set(
      params.entries
        .filter(
          (entry) =>
            entry.dayOfWeek === todayIso &&
            getShiftNetMinutes(entry.startTime, entry.endTime, breakMinutes) > 0,
        )
        .map((entry) => entry.id),
    );
    const isTodayLogged = (params.attendanceLogs ?? []).some(
      (log) =>
        log.date === todayYmd &&
        todayEntryIds.has(log.entryId) &&
        (log.status === 'attended' || log.status === 'absent' || log.status === 'cancelled'),
    );
    startCursor = todayEntryIds.size > 0 && !isTodayLogged ? todayYmd : addDaysToYmd(todayYmd, 1);
  }

  if (mode === 'rotating' && params.shiftPattern) {
    let needed = params.remainingMinutes;
    let cursor = startCursor;
    for (let i = 0; i < 1096; i++) {
      const resolved = resolveShiftForDate(params.shiftPattern, cursor);
      if (resolved && !resolved.shift.isOff) {
        needed -= getShiftNetMinutes(resolved.shift.startTime, resolved.shift.endTime, breakMinutes);
        if (needed <= 0) {
          return cursor;
        }
      }
      cursor = addDaysToYmd(cursor, 1);
    }
    return null;
  }

  const weekdayMinutes = new Map<number, number>();
  for (const entry of params.entries) {
    const net = getShiftNetMinutes(entry.startTime, entry.endTime, breakMinutes);
    if (net > 0) {
      weekdayMinutes.set(entry.dayOfWeek, (weekdayMinutes.get(entry.dayOfWeek) ?? 0) + net);
    }
  }
  if (weekdayMinutes.size === 0) return null;

  let needed = params.remainingMinutes;
  let cursor = startCursor;
  for (let i = 0; i < 1096; i++) {
    const [y, m, d] = cursor.split('-').map((p) => Number.parseInt(p, 10));
    const iso = isoDayOfWeek(new Date(y, m - 1, d));
    const dayNet = weekdayMinutes.get(iso) ?? 0;
    if (dayNet > 0) {
      needed -= dayNet;
      if (needed <= 0) {
        return cursor;
      }
    }
    cursor = addDaysToYmd(cursor, 1);
  }
  return null;
}
