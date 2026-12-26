export interface ParsedTime {
  hour: number;
  minute: number;
}

const DAY_NAMES = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
] as const;

const DAY_NAMES_SHORT = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'] as const;

export function parseTime(time: string): ParsedTime {
  const [hStr, mStr] = time.split(':');
  return {
    hour: Number.parseInt(hStr, 10),
    minute: Number.parseInt(mStr, 10),
  };
}

export function timeStringToMinutes(time: string): number {
  const { hour, minute } = parseTime(time);
  return hour * 60 + minute;
}

export function minutesToTimeString(minutes: number): string {
  const clamped = ((minutes % 1440) + 1440) % 1440;
  const h = Math.floor(clamped / 60);
  const m = clamped % 60;
  return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`;
}

export function todayAt(time: string, now: Date): Date {
  const { hour, minute } = parseTime(time);
  return new Date(now.getFullYear(), now.getMonth(), now.getDate(), hour, minute, 0, 0);
}

// Convert JavaScript Date.getDay() (0=Sun..6=Sat) to ISO weekday (1=Mon..7=Sun).
export function isoDayOfWeek(date: Date): number {
  const jsDay = date.getDay();
  return jsDay === 0 ? 7 : jsDay;
}

export function formatCountdown(durationMs: number): string {
  if (durationMs < 0) return '0m';

  const totalSeconds = Math.floor(durationMs / 1000);
  const hours = Math.floor(totalSeconds / 3600);
  const minutes = Math.floor((totalSeconds % 3600) / 60);
  const seconds = totalSeconds % 60;

  if (hours > 0) {
    return minutes > 0 ? `${hours}h ${minutes}m` : `${hours}h`;
  }
  if (minutes > 0) {
    if (seconds > 0 && minutes < 10) {
      return `${minutes}m ${seconds}s`;
    }
    return `${minutes}m`;
  }
  return `${seconds}s`;
}

export function formatTimeDisplay(time: string, use24h = false): string {
  if (!/^\d{2}:\d{2}$/.test(time)) return time;
  const { hour, minute } = parseTime(time);
  const minStr = String(minute).padStart(2, '0');
  if (use24h) {
    return `${String(hour).padStart(2, '0')}:${minStr}`;
  }
  const displayHour = hour === 0 ? 12 : hour > 12 ? hour - 12 : hour;
  const period = hour < 12 ? 'AM' : 'PM';
  return `${displayHour}:${minStr} ${period}`;
}

export function formatTimeRange(start: string, end: string, use24h = false): string {
  const startStr = formatTimeDisplay(start, use24h);
  const endStr = formatTimeDisplay(end, use24h);

  if (!use24h && /^\d{2}:\d{2}$/.test(start) && /^\d{2}:\d{2}$/.test(end)) {
    const startTod = parseTime(start);
    const endTod = parseTime(end);
    const startPeriod = startTod.hour < 12 ? 'AM' : 'PM';
    const endPeriod = endTod.hour < 12 ? 'AM' : 'PM';
    if (startPeriod === endPeriod) {
      return `${startStr.replace(/ (AM|PM)$/, '')} – ${endStr}`;
    }
  }
  return `${startStr} – ${endStr}`;
}

export function durationBetweenMinutes(start: string, end: string): number {
  return timeStringToMinutes(end) - timeStringToMinutes(start);
}

export function greeting(now: Date): string {
  const hour = now.getHours();
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

export function dayName(dayOfWeek: number): string {
  const idx = Math.max(0, Math.min(6, dayOfWeek - 1));
  return DAY_NAMES[idx];
}

export function dayNameShort(dayOfWeek: number): string {
  const idx = Math.max(0, Math.min(6, dayOfWeek - 1));
  return DAY_NAMES_SHORT[idx];
}

export function formatDurationHm(totalMinutes: number): string {
  const safe = Math.max(0, Math.round(totalMinutes));
  const hours = Math.floor(safe / 60);
  const minutes = safe % 60;
  if (hours > 0 && minutes > 0) return `${hours}h ${minutes}m`;
  if (hours > 0) return `${hours}h`;
  return `${minutes}m`;
}

export function formatLocalDateKey(date: Date): string {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, '0');
  const d = String(date.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function getWeekDateKeys(referenceDate: Date, weekStartsMonday = true): string[] {
  const jsDay = referenceDate.getDay();
  const offsetToStart = weekStartsMonday ? (jsDay === 0 ? -6 : 1 - jsDay) : -jsDay;
  const start = new Date(
    referenceDate.getFullYear(),
    referenceDate.getMonth(),
    referenceDate.getDate() + offsetToStart,
  );
  return Array.from({ length: 7 }, (_, i) => {
    const d = new Date(start.getFullYear(), start.getMonth(), start.getDate() + i);
    return formatLocalDateKey(d);
  });
}
