import type { ScheduleEntry, ShiftPatternSchedule, ShiftTypeDef } from '../types/models';
import { hexToArgbInt } from './colorUtils';
import { formatLocalDateKey, isoDayOfWeek, timeStringToMinutes } from './timeUtils';
import { timeMinutes } from './scheduleValidation';

export interface ResolvedShiftDay {
  date: string; // YYYY-MM-DD
  shift: ShiftTypeDef;
  isOverride: boolean;
  isFixedWeeklyOff?: boolean;
  isFixedWeekdayRule?: boolean;
  cycleIndex: number;
}

export interface MonthCell {
  date: string; // YYYY-MM-DD
  dayOfMonth: number;
  inCurrentMonth: boolean;
  inScheduleRange: boolean;
  resolved: ResolvedShiftDay | null;
}

export interface MonthGrid {
  year: number;
  monthIndex: number; // 0-11
  label: string; // e.g. SEPTEMBER 2026
  weeks: MonthCell[][];
}

export interface ActiveShiftInstance {
  date: string; // Start date YYYY-MM-DD of this shift
  shift: ShiftTypeDef;
  startAt: Date;
  endAt: Date;
  isCarryOver: boolean;
}

export interface ActiveShiftStatus {
  schedule: ShiftPatternSchedule;
  todayResolved: ResolvedShiftDay | null;
  current: ActiveShiftInstance | null;
  upcomingToday: ActiveShiftInstance | null;
  nextWorking: { date: string; shift: ShiftTypeDef } | null;
}

const MONTH_NAMES_UPPER = [
  'JANUARY',
  'FEBRUARY',
  'MARCH',
  'APRIL',
  'MAY',
  'JUNE',
  'JULY',
  'AUGUST',
  'SEPTEMBER',
  'OCTOBER',
  'NOVEMBER',
  'DECEMBER',
] as const;

const MS_PER_DAY = 86_400_000;
const MAX_PATTERN_SPAN_DAYS = 1096;

export const SHIFT_PATTERN_PRESETS: Record<
  'eightDayRotation' | 'fourOnFourOff' | 'panama223',
  {
    title: string;
    weekStartsSunday: boolean;
    legend: ShiftTypeDef[];
    pattern: string[];
  }
> = {
  eightDayRotation: {
    title: 'Shift Schedule (8-Day Cycle)',
    weekStartsSunday: true,
    legend: [
      { code: 'D', label: 'DAY', isOff: false, startTime: '06:00', endTime: '14:00', color: '#BBF7D0' },
      { code: 'S', label: 'SWING', isOff: false, startTime: '14:00', endTime: '22:00', color: '#FEF08A' },
      { code: 'N', label: 'NIGHT', isOff: false, startTime: '22:00', endTime: '06:00', color: '#BFDBFE' },
      { code: 'X', label: 'OFF', isOff: true, startTime: '', endTime: '', color: '#E2E8F0' },
    ],
    pattern: ['X', 'X', 'D', 'D', 'S', 'S', 'N', 'N'],
  },
  fourOnFourOff: {
    title: '4-On / 4-Off Rotation',
    weekStartsSunday: false,
    legend: [
      { code: 'D', label: 'DAY', isOff: false, startTime: '07:00', endTime: '19:00', color: '#BBF7D0' },
      { code: 'N', label: 'NIGHT', isOff: false, startTime: '19:00', endTime: '07:00', color: '#BFDBFE' },
      { code: 'X', label: 'OFF', isOff: true, startTime: '', endTime: '', color: '#E2E8F0' },
    ],
    pattern: ['D', 'D', 'D', 'D', 'X', 'X', 'X', 'X', 'N', 'N', 'N', 'N', 'X', 'X', 'X', 'X'],
  },
  panama223: {
    title: 'Panama 2-2-3 Schedule',
    weekStartsSunday: false,
    legend: [
      { code: 'D', label: 'WORK', isOff: false, startTime: '07:00', endTime: '19:00', color: '#FDE68A' },
      { code: 'X', label: 'OFF', isOff: true, startTime: '', endTime: '', color: '#E2E8F0' },
    ],
    pattern: ['D', 'D', 'X', 'X', 'D', 'D', 'D', 'X', 'X', 'D', 'D', 'X', 'X', 'X'],
  },
};

function parseYmd(ymd: string): { year: number; month: number; day: number } | null {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(ymd)) return null;
  const [y, m, d] = ymd.split('-').map((part) => Number.parseInt(part, 10));
  const check = new Date(Date.UTC(y, m - 1, d));
  if (
    check.getUTCFullYear() !== y ||
    check.getUTCMonth() !== m - 1 ||
    check.getUTCDate() !== d
  ) {
    return null;
  }
  return { year: y, month: m, day: d };
}

function toUtcDayNumber(ymd: string): number | null {
  const parsed = parseYmd(ymd);
  if (!parsed) return null;
  return Math.floor(Date.UTC(parsed.year, parsed.month - 1, parsed.day) / MS_PER_DAY);
}

export function addDaysToYmd(ymd: string, deltaDays: number): string {
  const dayNum = toUtcDayNumber(ymd);
  if (dayNum === null) return ymd;
  const dt = new Date((dayNum + deltaDays) * MS_PER_DAY);
  const y = dt.getUTCFullYear();
  const m = String(dt.getUTCMonth() + 1).padStart(2, '0');
  const d = String(dt.getUTCDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function calendarDayDiff(startYmd: string, targetYmd: string): number {
  const startDay = toUtcDayNumber(startYmd);
  const targetDay = toUtcDayNumber(targetYmd);
  if (startDay === null || targetDay === null) return 0;
  return targetDay - startDay;
}

const ISO_WEEKDAY_SHORT: Record<number, string> = {
  1: 'Mon',
  2: 'Tue',
  3: 'Wed',
  4: 'Thu',
  5: 'Fri',
  6: 'Sat',
  7: 'Sun',
};

export function getIsoWeekdayForYmd(ymd: string): number {
  const parsed = parseYmd(ymd);
  if (!parsed) return 0;
  const sun0 = new Date(Date.UTC(parsed.year, parsed.month - 1, parsed.day)).getUTCDay();
  return sun0 === 0 ? 7 : sun0;
}

function getOffShiftDef(legend: ShiftTypeDef[]): ShiftTypeDef {
  return (
    legend.find((item) => item.isOff) ?? {
      code: 'X',
      label: 'OFF',
      isOff: true,
      startTime: '',
      endTime: '',
      color: '#E2E8F0',
    }
  );
}

export function getEffectiveWeekdayRules(
  schedule: Pick<ShiftPatternSchedule, 'legend' | 'fixedOffDays' | 'fixedWeekdayShifts'>,
): Record<string, string> {
  const out: Record<string, string> = {};
  const offCode = getOffShiftDef(schedule.legend).code;
  for (const d of schedule.fixedOffDays ?? []) {
    if (Number.isInteger(d) && d >= 1 && d <= 7) {
      out[String(d)] = offCode;
    }
  }
  const legendCodes = new Set(schedule.legend.map((l) => l.code));
  if (schedule.fixedWeekdayShifts) {
    for (const [k, code] of Object.entries(schedule.fixedWeekdayShifts)) {
      const iso = Number.parseInt(k, 10);
      if (Number.isInteger(iso) && iso >= 1 && iso <= 7 && String(iso) === k && legendCodes.has(code)) {
        out[k] = code;
      }
    }
  }
  return out;
}

export function formatFixedWeekdayRulesLabel(
  schedule: Pick<ShiftPatternSchedule, 'legend' | 'fixedOffDays' | 'fixedWeekdayShifts'>,
): string {
  const rules = getEffectiveWeekdayRules(schedule);
  const keys = Object.keys(rules)
    .map((k) => Number.parseInt(k, 10))
    .sort((a, b) => a - b);
  if (keys.length === 0) return '';

  const legendMap = new Map(schedule.legend.map((l) => [l.code, l]));
  const allOff = keys.every((iso) => legendMap.get(rules[String(iso)])?.isOff);
  if (allOff) {
    return `OFF: ${keys.map((iso) => ISO_WEEKDAY_SHORT[iso]).join(', ')}`;
  }
  return keys.map((iso) => `${ISO_WEEKDAY_SHORT[iso]}: ${rules[String(iso)]}`).join(', ');
}

export function formatFixedOffDaysLabel(days?: number[]): string {
  if (!days || days.length === 0) return '';
  return [...new Set(days)]
    .filter((d) => Number.isInteger(d) && d >= 1 && d <= 7)
    .sort((a, b) => a - b)
    .map((d) => ISO_WEEKDAY_SHORT[d])
    .join(', ');
}

export function validateShiftPattern(
  input: Pick<ShiftPatternSchedule, 'title' | 'startDate' | 'endDate' | 'legend' | 'pattern'> & {
    fixedOffDays?: number[];
    fixedWeekdayShifts?: Record<string, string>;
  },
): string | null {
  if (input.fixedOffDays !== undefined) {
    if (
      !Array.isArray(input.fixedOffDays) ||
      input.fixedOffDays.some((d) => !Number.isInteger(d) || d < 1 || d > 7)
    ) {
      return 'Fixed weekly off days must be valid weekdays (1–7).';
    }
  }
  if (!input.title.trim()) {
    return 'Enter a schedule title.';
  }
  const startDay = toUtcDayNumber(input.startDate);
  const endDay = toUtcDayNumber(input.endDate);
  if (startDay === null || endDay === null) {
    return 'Enter valid start and end dates.';
  }
  if (endDay < startDay) {
    return 'End date must be on or after start date.';
  }
  if (endDay - startDay > MAX_PATTERN_SPAN_DAYS) {
    return 'Date range cannot exceed 3 years (1,096 days).';
  }
  if (input.legend.length === 0) {
    return 'Add at least one shift type to the legend.';
  }

  const seenCodes = new Set<string>();
  for (const item of input.legend) {
    const code = item.code.trim();
    if (!code) return 'Every legend row needs a short code.';
    if (seenCodes.has(code)) return `Duplicate legend code "${code}".`;
    seenCodes.add(code);
    if (!item.label.trim()) return `Shift "${code}" needs a label.`;
    if (!item.isOff) {
      const s = timeMinutes(item.startTime);
      const e = timeMinutes(item.endTime);
      if (s === null || e === null) {
        return `Shift "${code}" needs valid start and end times.`;
      }
      if (s === e) {
        return `Shift "${code}" start and end time cannot be identical.`;
      }
    }
  }

  if (input.fixedWeekdayShifts !== undefined) {
    if (!input.fixedWeekdayShifts || typeof input.fixedWeekdayShifts !== 'object' || Array.isArray(input.fixedWeekdayShifts)) {
      return 'Fixed weekday rules must be a mapping of weekday to shift code.';
    }
    for (const [k, code] of Object.entries(input.fixedWeekdayShifts)) {
      const iso = Number.parseInt(k, 10);
      if (!Number.isInteger(iso) || iso < 1 || iso > 7 || String(iso) !== k) {
        return `Invalid weekday key "${k}" in fixed weekday rules.`;
      }
      if (!seenCodes.has(code)) {
        return `Fixed weekday code "${code}" is missing from the legend.`;
      }
    }
  }

  if (input.pattern.length === 0) {
    return 'Add at least one day to the repeating pattern.';
  }
  for (const token of input.pattern) {
    if (!seenCodes.has(token)) {
      return `Pattern code "${token}" is missing from the legend.`;
    }
  }
  return null;
}

export function resolveShiftForDate(
  schedule: ShiftPatternSchedule,
  ymd: string,
): ResolvedShiftDay | null {
  if (schedule.pattern.length === 0 || schedule.legend.length === 0) return null;
  if (ymd < schedule.startDate || ymd > schedule.endDate) return null;

  const diff = calendarDayDiff(schedule.startDate, ymd);
  if (diff < 0) return null;

  const cycleIndex = diff % schedule.pattern.length;
  const legendMap = new Map(schedule.legend.map((item) => [item.code, item]));
  const overrideCode = schedule.overrides[ymd];
  if (overrideCode && legendMap.has(overrideCode)) {
    return {
      date: ymd,
      shift: legendMap.get(overrideCode)!,
      isOverride: true,
      isFixedWeeklyOff: false,
      isFixedWeekdayRule: false,
      cycleIndex,
    };
  }

  const rules = getEffectiveWeekdayRules(schedule);
  const pinnedCode = rules[String(getIsoWeekdayForYmd(ymd))];
  if (pinnedCode) {
    const pinnedShift = legendMap.get(pinnedCode) ?? getOffShiftDef(schedule.legend);
    return {
      date: ymd,
      shift: pinnedShift,
      isOverride: false,
      isFixedWeeklyOff: pinnedShift.isOff,
      isFixedWeekdayRule: true,
      cycleIndex,
    };
  }

  const patternCode = schedule.pattern[cycleIndex];
  const shift = legendMap.get(patternCode);
  if (!shift) return null;

  return {
    date: ymd,
    shift,
    isOverride: false,
    isFixedWeeklyOff: false,
    isFixedWeekdayRule: false,
    cycleIndex,
  };
}

export function generateMonthGrids(schedule: ShiftPatternSchedule): MonthGrid[] {
  const start = parseYmd(schedule.startDate);
  const end = parseYmd(schedule.endDate);
  if (!start || !end || schedule.endDate < schedule.startDate) return [];

  const grids: MonthGrid[] = [];
  let cursorYear = start.year;
  let cursorMonth = start.month; // 1-12

  while (cursorYear < end.year || (cursorYear === end.year && cursorMonth <= end.month)) {
    const firstUtc = new Date(Date.UTC(cursorYear, cursorMonth - 1, 1));
    const daysInMonth = new Date(Date.UTC(cursorYear, cursorMonth, 0)).getUTCDate();
    const firstDowSun0 = firstUtc.getUTCDay(); // 0=Sun..6=Sat
    const leadingCount = schedule.weekStartsSunday
      ? firstDowSun0
      : firstDowSun0 === 0
        ? 6
        : firstDowSun0 - 1;

    const cells: MonthCell[] = [];
    const firstYmd = `${cursorYear}-${String(cursorMonth).padStart(2, '0')}-01`;

    // Previous month spillover cells to preserve calendar column alignment.
    for (let i = leadingCount; i > 0; i--) {
      const prevYmd = addDaysToYmd(firstYmd, -i);
      const parsed = parseYmd(prevYmd)!;
      cells.push({
        date: prevYmd,
        dayOfMonth: parsed.day,
        inCurrentMonth: false,
        inScheduleRange: false,
        resolved: null,
      });
    }

    for (let day = 1; day <= daysInMonth; day++) {
      const ymd = `${cursorYear}-${String(cursorMonth).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
      const resolved = resolveShiftForDate(schedule, ymd);
      cells.push({
        date: ymd,
        dayOfMonth: day,
        inCurrentMonth: true,
        inScheduleRange: resolved !== null,
        resolved,
      });
    }

    const trailingCount = (7 - (cells.length % 7)) % 7;
    const lastYmd = `${cursorYear}-${String(cursorMonth).padStart(2, '0')}-${String(daysInMonth).padStart(2, '0')}`;
    for (let i = 1; i <= trailingCount; i++) {
      const nextYmd = addDaysToYmd(lastYmd, i);
      const parsed = parseYmd(nextYmd)!;
      cells.push({
        date: nextYmd,
        dayOfMonth: parsed.day,
        inCurrentMonth: false,
        inScheduleRange: false,
        resolved: null,
      });
    }

    const weeks: MonthCell[][] = [];
    for (let i = 0; i < cells.length; i += 7) {
      weeks.push(cells.slice(i, i + 7));
    }

    grids.push({
      year: cursorYear,
      monthIndex: cursorMonth - 1,
      label: `${MONTH_NAMES_UPPER[cursorMonth - 1]} ${cursorYear}`,
      weeks,
    });

    cursorMonth += 1;
    if (cursorMonth > 12) {
      cursorMonth = 1;
      cursorYear += 1;
    }
  }

  return grids;
}

function buildLocalDateTime(ymd: string, time: string): Date {
  const p = parseYmd(ymd)!;
  const [h, m] = time.split(':').map((v) => Number.parseInt(v, 10));
  return new Date(p.year, p.month - 1, p.day, h, m, 0, 0);
}

export function resolveActiveShiftAt(
  now: Date,
  patterns: ShiftPatternSchedule[],
): ActiveShiftStatus | null {
  const activePatterns = patterns.filter((p) => p.isActive);
  if (activePatterns.length === 0) return null;

  const todayYmd = formatLocalDateKey(now);
  const yesterdayYmd = addDaysToYmd(todayYmd, -1);

  for (const schedule of activePatterns) {
    const yesterdayResolved = resolveShiftForDate(schedule, yesterdayYmd);
    const todayResolved = resolveShiftForDate(schedule, todayYmd);

    let current: ActiveShiftInstance | null = null;
    let upcomingToday: ActiveShiftInstance | null = null;

    if (yesterdayResolved && !yesterdayResolved.shift.isOff) {
      const sMin = timeStringToMinutes(yesterdayResolved.shift.startTime);
      const eMin = timeStringToMinutes(yesterdayResolved.shift.endTime);
      if (eMin < sMin) {
        const startAt = buildLocalDateTime(yesterdayYmd, yesterdayResolved.shift.startTime);
        const endAt = buildLocalDateTime(todayYmd, yesterdayResolved.shift.endTime);
        if (now.getTime() >= startAt.getTime() && now.getTime() < endAt.getTime()) {
          current = {
            date: yesterdayYmd,
            shift: yesterdayResolved.shift,
            startAt,
            endAt,
            isCarryOver: true,
          };
        }
      }
    }

    if (todayResolved && !todayResolved.shift.isOff) {
      const sMin = timeStringToMinutes(todayResolved.shift.startTime);
      const eMin = timeStringToMinutes(todayResolved.shift.endTime);
      const startAt = buildLocalDateTime(todayYmd, todayResolved.shift.startTime);
      const endYmd = eMin < sMin ? addDaysToYmd(todayYmd, 1) : todayYmd;
      const endAt = buildLocalDateTime(endYmd, todayResolved.shift.endTime);

      if (now.getTime() >= startAt.getTime() && now.getTime() < endAt.getTime()) {
        current = {
          date: todayYmd,
          shift: todayResolved.shift,
          startAt,
          endAt,
          isCarryOver: false,
        };
      } else if (now.getTime() < startAt.getTime() && !current) {
        upcomingToday = {
          date: todayYmd,
          shift: todayResolved.shift,
          startAt,
          endAt,
          isCarryOver: false,
        };
      }
    }

    let nextWorking: { date: string; shift: ShiftTypeDef } | null = null;
    if (!current && !upcomingToday) {
      const horizon = Math.max(schedule.pattern.length + 1, 31);
      for (let offset = 1; offset <= horizon; offset++) {
        const candidateYmd = addDaysToYmd(todayYmd, offset);
        if (candidateYmd > schedule.endDate) break;
        const resolved = resolveShiftForDate(schedule, candidateYmd);
        if (resolved && !resolved.shift.isOff) {
          nextWorking = { date: candidateYmd, shift: resolved.shift };
          break;
        }
      }
    }

    if (todayResolved || current || nextWorking) {
      return {
        schedule,
        todayResolved,
        current,
        upcomingToday,
        nextWorking,
      };
    }
  }

  return null;
}

// Expand active rotating shifts into virtual ScheduleEntry blocks for a given Mon-Sun week.
export function expandPatternEntriesForWeek(
  patterns: ShiftPatternSchedule[],
  weekDateKeys: string[],
): ScheduleEntry[] {
  const virtualEntries: ScheduleEntry[] = [];
  for (const schedule of patterns.filter((p) => p.isActive)) {
    for (const ymd of weekDateKeys) {
      const resolved = resolveShiftForDate(schedule, ymd);
      if (!resolved || resolved.shift.isOff) continue;

      const parsed = parseYmd(ymd)!;
      const dow = isoDayOfWeek(new Date(parsed.year, parsed.month - 1, parsed.day));
      const sMin = timeStringToMinutes(resolved.shift.startTime);
      const eMin = timeStringToMinutes(resolved.shift.endTime);
      const isOvernight = eMin < sMin;

      virtualEntries.push({
        id: `shift_${schedule.id}_${ymd}`,
        scheduleId: schedule.id,
        title: `${resolved.shift.label} SHIFT (${resolved.shift.code})`,
        description: schedule.title,
        dayOfWeek: dow,
        startTime: resolved.shift.startTime,
        endTime: isOvernight ? '23:59' : resolved.shift.endTime,
        location: isOvernight ? `Ends ${resolved.shift.endTime} next day` : schedule.title,
        instructor: resolved.isOverride ? 'Custom day override' : 'Rotating pattern',
        category: 'shift',
        color: hexToArgbInt(resolved.shift.color),
        recurrenceRule: null,
        isAllDay: false,
        createdAt: schedule.createdAt,
        updatedAt: schedule.updatedAt,
      });
    }
  }
  return virtualEntries;
}

export interface ShiftWeekSlice {
  index: number;
  startDate: string;
  endDate: string;
  label: string;
  days: MonthCell[];
}

const MONTH_NAMES_SHORT = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
] as const;

function formatShortWeekRange(startYmd: string, endYmd: string): string {
  const s = parseYmd(startYmd);
  const e = parseYmd(endYmd);
  if (!s || !e) return `${startYmd} – ${endYmd}`;
  const sPart = `${MONTH_NAMES_SHORT[s.month - 1]} ${s.day}`;
  const ePart = `${MONTH_NAMES_SHORT[e.month - 1]} ${e.day}, ${e.year}`;
  if (s.year !== e.year) {
    return `${sPart}, ${s.year} – ${ePart}`;
  }
  return `${sPart} – ${ePart}`;
}

export function generateWeekSlices(schedule: ShiftPatternSchedule): ShiftWeekSlice[] {
  const start = parseYmd(schedule.startDate);
  const end = parseYmd(schedule.endDate);
  if (!start || !end || schedule.endDate < schedule.startDate) return [];

  const startDowSun0 = new Date(Date.UTC(start.year, start.month - 1, start.day)).getUTCDay();
  const startOffset = schedule.weekStartsSunday
    ? startDowSun0
    : startDowSun0 === 0
      ? 6
      : startDowSun0 - 1;

  const slices: ShiftWeekSlice[] = [];
  let cursorYmd = addDaysToYmd(schedule.startDate, -startOffset);
  let weekNum = 1;

  while (cursorYmd <= schedule.endDate) {
    const days: MonthCell[] = [];
    for (let d = 0; d < 7; d++) {
      const ymd = addDaysToYmd(cursorYmd, d);
      const parsed = parseYmd(ymd)!;
      const resolved = resolveShiftForDate(schedule, ymd);
      days.push({
        date: ymd,
        dayOfMonth: parsed.day,
        inCurrentMonth: resolved !== null,
        inScheduleRange: resolved !== null,
        resolved,
      });
    }
    const weekEndYmd = addDaysToYmd(cursorYmd, 6);
    slices.push({
      index: weekNum - 1,
      startDate: cursorYmd,
      endDate: weekEndYmd,
      label: `Week ${weekNum} · ${formatShortWeekRange(cursorYmd, weekEndYmd)}`,
      days,
    });
    cursorYmd = addDaysToYmd(cursorYmd, 7);
    weekNum += 1;
  }

  return slices;
}

export function formatReadableDateRange(startYmd: string, endYmd: string): string {
  const s = parseYmd(startYmd);
  const e = parseYmd(endYmd);
  if (!s || !e) return `${startYmd} – ${endYmd}`;
  const fmt = new Intl.DateTimeFormat('en-US', {
    month: 'long',
    day: 'numeric',
    year: 'numeric',
  });
  return `${fmt.format(new Date(s.year, s.month - 1, s.day))} – ${fmt.format(
    new Date(e.year, e.month - 1, e.day),
  )}`;
}
