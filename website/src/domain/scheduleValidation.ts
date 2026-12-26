export function timeMinutes(value: string | null | undefined): number | null {
  if (!value || !/^\d{2}:\d{2}$/.test(value)) return null;
  const [hStr, mStr] = value.split(':');
  const hour = Number.parseInt(hStr, 10);
  const minute = Number.parseInt(mStr, 10);
  if (hour > 23 || minute > 59) return null;
  return hour * 60 + minute;
}

export function validInterval(start: string | null | undefined, end: string | null | undefined): boolean {
  const from = timeMinutes(start);
  const to = timeMinutes(end);
  return from !== null && to !== null && to > from;
}

export function eventError(params: {
  title: string | null | undefined;
  weekday: number | null | undefined;
  start: string | null | undefined;
  end: string | null | undefined;
}): string | null {
  const trimmed = params.title?.trim() ?? '';
  if (!trimmed || trimmed === 'Class' || trimmed === 'Subject') {
    return 'Enter a subject title.';
  }
  if (!params.weekday || params.weekday < 1 || params.weekday > 7) {
    return 'Choose a valid day.';
  }
  if (timeMinutes(params.start) === null || timeMinutes(params.end) === null) {
    return 'Choose valid start and end times.';
  }
  if (!validInterval(params.start, params.end)) {
    return 'End time must be after start time.';
  }
  return null;
}
