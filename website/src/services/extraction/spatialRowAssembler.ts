import {
  createEmptyExtractedEvent,
  type ExtractedEvent,
  type OcrLine,
  type OcrResult,
} from './types';
import { normalizeBounds } from './spatialText';

export interface RegexSpan {
  start: number;
  end: number;
  groups: (string | undefined)[];
  text: string;
}

export function matchFirst(pattern: RegExp, input: string): RegexSpan | null {
  const flags = pattern.flags.replace(/g/g, '');
  const re = new RegExp(pattern.source, flags);
  const m = re.exec(input);
  if (!m) return null;
  return {
    start: m.index,
    end: m.index + m[0].length,
    groups: Array.from(m),
    text: m[0],
  };
}

export function matchAllSpans(pattern: RegExp, input: string): RegexSpan[] {
  const flags = pattern.flags.includes('g') ? pattern.flags : `${pattern.flags}g`;
  const re = new RegExp(pattern.source, flags);
  const results: RegexSpan[] = [];
  for (const m of input.matchAll(re)) {
    const idx = m.index ?? 0;
    results.push({
      start: idx,
      end: idx + m[0].length,
      groups: Array.from(m),
      text: m[0],
    });
  }
  return results;
}

export const TIME_RANGE_PATTERN =
  /(?<!\.\d)(?<!\d\.)\b(\d{1,2})(?:\s*[:.]\s*(\d{2}))?\s*(am|pm|a\.m\.?(?!\w)|p\.m\.?(?!\w)|nn|noon)?\s*(?:[\-\u2013\u2014\u2212~/]|\bto\b)\s*(\d{1,2})(?:\s*[:.]\s*(\d{2}))?\s*(am|pm|a\.m\.?(?!\w)|p\.m\.?(?!\w)|nn|noon)?(?!\w)/i;

export const MILITARY_TIME_RANGE_PATTERN =
  /\b([0-2]?\d(?:[:.]\d{2})|[0-2]\d{3})[hH]?\s*(?:[\-\u2013\u2014\u2212~/]|\bto\b)\s*([0-2]?\d(?:[:.]\d{2})|[0-2]\d{3})[hH]?\b/i;

export const COURSE_CODE_PATTERN = /\b([A-Z]{2,8})\s*[\-_]?\s*(\d{1,4}[A-Z]?)\b/;

export const MULTI_DAY_PATTERN =
  /\b(mwf|tths|tth|m-f|m-th|mth|m\/w\/f|t\/th|mw|wf|thf|tf|fs|ms|ws|mtwtf|mtwthf|mtwth|m-w-f|t-th|th-f|t-f|f-s|m-s|s-s|sat-sun|sa\/su|(?:monday|tuesday|wednesday|thursday|friday|saturday|sunday|mon|tues?|wed|thu(?:r(?:s)?)?|fri|sat|sun)(?:\s*[/,;&-]\s*(?:monday|tuesday|wednesday|thursday|friday|saturday|sunday|mon|tues?|wed|thu(?:r(?:s)?)?|fri|sat|sun))+)\b/i;

export const DAY_TOKEN_PATTERN =
  /(?<!\.)\b(monday|tuesday|wednesday|thursday|friday|saturday|sunday|mon|tue|tues|wed|thu|thur|thurs|fri|sat|sun|th|mo|tu|we|fr|sa|su|m|t|w|f|s)\b(?!\.)/i;

export const LOCATION_PATTERN =
  /\b(?:IT\s+)?(?:ONLINE|ZOOM|MS\s+TEAMS|GOOGLE\s+MEET|CANVAS|BLACKBOARD|ASYNC|MODULAR|TBA|TBD|RM|LAB|ACCRED\s+RM|ROOM|HALL|BLDG|AVR|CL|GYM|AUDITORIUM)\s*(?:\d{1,4}[A-Z]?|ACCRED\s+RM)?\b/i;

export const INSTRUCTOR_PATTERN =
  /\b(?:Prof\.|Dr\.|Engr\.|Atty\.)?\s*([A-Z][a-z]+(?:-[a-z]+)?\s+(?:[A-Z]\.\s+)?[A-Z][a-z]+)\b/;

const NON_COURSE_PREFIXES = new Set([
  'AM',
  'PM',
  'NN',
  'NOON',
  'RM',
  'LAB',
  'ROOM',
  'BLDG',
  'HALL',
  'AVR',
  'CL',
  'GYM',
  'SEC',
  'MON',
  'TUE',
  'WED',
  'THU',
  'FRI',
  'SAT',
  'SUN',
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAY',
  'JUN',
  'JUL',
  'AUG',
  'SEP',
  'OCT',
  'NOV',
  'DEC',
  'PAGE',
  'VOL',
  'NO',
  'TEL',
  'FAX',
  'ID',
  'AY',
  'SY',
]);

export function isNonCourseCode(match: RegexSpan): boolean {
  const codeStr = match.text.toUpperCase().replace(/\s+/g, '');
  const prefix = match.groups[1]?.toUpperCase() ?? '';
  if (NON_COURSE_PREFIXES.has(prefix)) return true;
  return (
    codeStr.startsWith('BSCS') ||
    codeStr.startsWith('BSIT') ||
    codeStr.startsWith('BSIS') ||
    codeStr.startsWith('ACT') ||
    codeStr.startsWith('BLIS') ||
    codeStr.startsWith('SEC')
  );
}

export function isHeaderNoise(text: string): boolean {
  const lower = text.toLowerCase();
  return (
    lower.startsWith('student no') ||
    lower.startsWith('registration') ||
    lower.startsWith('study load') ||
    lower.startsWith('semester') ||
    lower.startsWith('school year') ||
    lower.startsWith('curriculum') ||
    lower.startsWith('sched') ||
    lower.startsWith('schedule')
  );
}

export function cleanTitle(text: string): string {
  return text
    .replace(/^[|\-_:;,.\s]+/, '')
    .replace(/[|\-_:;,.\s]+$/, '')
    .replace(/\s+/g, ' ')
    .trim();
}

export function formatSubjectName(name: string): string {
  return name
    .split(' ')
    .filter((w) => w.length > 0)
    .map((w) => {
      if (/^\d+$/.test(w)) return w;
      if (w.length <= 4 && w === w.toUpperCase() && !/[a-z]/.test(w)) return w;
      const lower = w.toLowerCase();
      if (lower === 'and' || lower === 'of' || lower === 'in' || lower === 'to') {
        return lower;
      }
      return w[0].toUpperCase() + w.slice(1).toLowerCase();
    })
    .join(' ');
}

export function extractSubjectDescription(line: string, courseMatch: RegexSpan): string {
  const courseCode = courseMatch.text.trim();
  let afterCourse = line.slice(courseMatch.end).trim();
  const cutoffMatch = matchFirst(
    /\b(?:\d\.\d|\d{1,2}[:-]\d{2}|\d{1,2}\s*[-\u2013\u2014~to/]+\s*\d{1,2}|IT\s+RM|IT\s+LAB|IT\s+ACCRED|BSCS|RM|LAB|ROOM|AVR|MWF|TTHS?|M-F)\b/i,
    afterCourse,
  );
  if (cutoffMatch && cutoffMatch.start > 0) {
    afterCourse = afterCourse.slice(0, cutoffMatch.start).trim();
  }

  const cleaned = cleanTitle(afterCourse);
  if (cleaned.length >= 3) {
    const formatted = formatSubjectName(cleaned);
    if (formatted.toUpperCase().startsWith(courseCode.toUpperCase())) {
      return formatted;
    }
    return `${courseCode} ${formatted}`;
  }
  return courseCode || 'Subject';
}

export function standaloneDayMatch(text: string): RegexSpan | null {
  const clean = text.trim();
  const match = matchFirst(MULTI_DAY_PATTERN, clean) ?? matchFirst(DAY_TOKEN_PATTERN, clean);
  return match && match.start === 0 && match.end === clean.length ? match : null;
}

export function cleanSubjectPrefix(text: string): string {
  let clean = cleanTitle(text);
  const day = matchFirst(MULTI_DAY_PATTERN, clean) ?? matchFirst(DAY_TOKEN_PATTERN, clean);
  if (day && day.start === 0) {
    clean = cleanTitle(clean.slice(day.end));
  }
  if (LOCATION_PATTERN.test(clean) && clean.length <= 18) return '';
  return clean;
}

export function findDayAfterTime(line: string, timeEndIndex: number): RegexSpan | null {
  if (timeEndIndex >= line.length) return null;
  const snippet = line.slice(timeEndIndex).trimStart();
  const multi = matchFirst(MULTI_DAY_PATTERN, snippet);
  if (multi && multi.start <= 5) return multi;
  const token = matchFirst(DAY_TOKEN_PATTERN, snippet);
  if (token && token.start <= 5) return token;
  return null;
}

export function normalizeDayName(day: string): string {
  const lower = day.toLowerCase().trim();
  const map: Record<string, string> = {
    mon: 'Monday',
    monday: 'Monday',
    m: 'Monday',
    mo: 'Monday',
    tue: 'Tuesday',
    tuesday: 'Tuesday',
    tu: 'Tuesday',
    t: 'Tuesday',
    tues: 'Tuesday',
    wed: 'Wednesday',
    wednesday: 'Wednesday',
    w: 'Wednesday',
    we: 'Wednesday',
    thu: 'Thursday',
    thursday: 'Thursday',
    th: 'Thursday',
    thurs: 'Thursday',
    thur: 'Thursday',
    h: 'Thursday',
    fri: 'Friday',
    friday: 'Friday',
    f: 'Friday',
    fr: 'Friday',
    sat: 'Saturday',
    saturday: 'Saturday',
    sa: 'Saturday',
    s: 'Saturday',
    sun: 'Sunday',
    sunday: 'Sunday',
    su: 'Sunday',
  };
  return map[lower] ?? day;
}

export function parseTimeRangeMatch(match: RegexSpan, event: ExtractedEvent): void {
  try {
    let startHour: number;
    let startMinute: number;
    let endHour: number;
    let endMinute: number;

    if (match.groups.length >= 7) {
      const rawStart = match.groups[1]!;
      const rawEnd = match.groups[4]!;
      startHour = Number.parseInt(rawStart, 10);
      endHour = Number.parseInt(rawEnd, 10);
      startMinute = Number.parseInt(match.groups[2] ?? '0', 10);
      endMinute = Number.parseInt(match.groups[5] ?? '0', 10);
      const startSuffix = match.groups[3]?.toLowerCase().replace(/\./g, '');
      const endSuffix = match.groups[6]?.toLowerCase().replace(/\./g, '');

      if (
        (startSuffix && (startHour < 1 || startHour > 12)) ||
        (endSuffix && (endHour < 1 || endHour > 12))
      ) {
        event.fieldConfidence.invalidMeridiem = 0;
      }

      const convert = (hour: number, suffix: string) =>
        (hour % 12) + (suffix !== 'am' ? 12 : 0);

      if (startSuffix && startHour >= 1 && startHour <= 12) {
        startHour = convert(startHour, startSuffix);
      }
      if (endSuffix && endHour >= 1 && endHour <= 12) {
        endHour = convert(endHour, endSuffix);
      }
      if (!startSuffix && endSuffix && startHour >= 1 && startHour <= 12) {
        const samePeriod = convert(startHour, endSuffix);
        startHour = samePeriod <= endHour ? samePeriod : startHour % 12;
      } else if (!endSuffix && startSuffix && endHour >= 1 && endHour <= 12) {
        endHour = convert(endHour, startSuffix);
        if (endHour < startHour && endHour < 12) endHour += 12;
      } else if (!startSuffix && !endSuffix) {
        const explicit24Hour =
          startHour > 12 ||
          endHour > 12 ||
          (rawStart.length === 2 && rawStart.startsWith('0')) ||
          (rawEnd.length === 2 && rawEnd.startsWith('0'));
        if (!explicit24Hour) {
          if (startHour >= 1 && startHour <= 6) startHour += 12;
          if (endHour >= 1 && endHour <= 6) endHour += 12;
          if (endHour < startHour && endHour < 12) endHour += 12;
          event.fieldConfidence.inferred = 0;
        }
      }
    } else {
      const from = (match.groups[1] ?? '').replace(/[:.]/g, '');
      const to = (match.groups[2] ?? '').replace(/[:.]/g, '');
      if (from.length !== 4 || to.length !== 4) return;
      startHour = Number.parseInt(from.slice(0, 2), 10);
      startMinute = Number.parseInt(from.slice(2), 10);
      endHour = Number.parseInt(to.slice(0, 2), 10);
      endMinute = Number.parseInt(to.slice(2), 10);
    }

    event.startTime = `${String(startHour).padStart(2, '0')}:${String(startMinute).padStart(2, '0')}`;
    event.endTime = `${String(endHour).padStart(2, '0')}:${String(endMinute).padStart(2, '0')}`;
  } catch {
    event.fieldConfidence.inferred = 0;
  }
}

export function findMergedTimeMatches(line: string): RegexSpan[] {
  const timeMatches = matchAllSpans(TIME_RANGE_PATTERN, line);
  const militaryMatches = matchAllSpans(MILITARY_TIME_RANGE_PATTERN, line);
  const all = [...timeMatches];
  for (const mm of militaryMatches) {
    const overlaps = all.some(
      (m) => (mm.start >= m.start && mm.start < m.end) || (mm.end > m.start && mm.end <= m.end),
    );
    if (!overlaps) all.push(mm);
  }
  return all;
}

export function reconstructSpatialRows(ocrResult: OcrResult): string[] {
  const allLines: OcrLine[] = [];
  for (const block of ocrResult.blocks) {
    allLines.push(...block.lines);
  }

  if (allLines.length === 0) {
    return ocrResult.fullText
      .split('\n')
      .map((l) => l.trim())
      .filter((l) => l.length > 0);
  }

  const getTop = (line: OcrLine) => normalizeBounds(line.boundingBox)?.top ?? 0;
  const getLeft = (line: OcrLine) => normalizeBounds(line.boundingBox)?.left ?? 0;

  allLines.sort((a, b) => getTop(a) - getTop(b));
  const rowBands: OcrLine[][] = [];
  for (const line of allLines) {
    const top = getTop(line);
    let added = false;
    for (const band of rowBands) {
      if (Math.abs(top - getTop(band[0])) < 18) {
        band.push(line);
        added = true;
        break;
      }
    }
    if (!added) rowBands.push([line]);
  }

  const reconstructed: string[] = [];
  for (const band of rowBands) {
    band.sort((a, b) => getLeft(a) - getLeft(b));
    const joined = band
      .map((l) => l.text.trim())
      .filter((t) => t.length > 0)
      .join(' ');
    if (joined.length > 0) reconstructed.push(joined);
  }
  return reconstructed;
}

export function parseSpatialRows(ocrResult: OcrResult): ExtractedEvent[] {
  const rows = reconstructSpatialRows(ocrResult);
  if (rows.length === 0) return [];

  const events: ExtractedEvent[] = [];
  let currentSubjectTitle: string | null = null;
  let currentLocation: string | null = null;
  let currentInstructor: string | null = null;

  for (let i = 0; i < rows.length; i++) {
    const line = rows[i];

    let validCourseMatch: RegexSpan | null = null;
    for (const match of matchAllSpans(COURSE_CODE_PATTERN, line)) {
      if (!isNonCourseCode(match)) {
        validCourseMatch = match;
        break;
      }
    }

    let lineSubjectTitle: string | null = null;
    if (validCourseMatch) {
      currentSubjectTitle = extractSubjectDescription(line, validCourseMatch);
      lineSubjectTitle = currentSubjectTitle;
      currentLocation = null;
      currentInstructor = null;
    }

    const allMatches = findMergedTimeMatches(line);
    if (allMatches.length > 0) {
      for (const match of allMatches) {
        const event = createEmptyExtractedEvent();

        if (!lineSubjectTitle) {
          const beforeTime = line.slice(0, match.start).trim();
          const cleanedBefore = cleanSubjectPrefix(beforeTime);
          if (cleanedBefore.length >= 3 && !isHeaderNoise(cleanedBefore)) {
            lineSubjectTitle = formatSubjectName(cleanedBefore);
            if (lineSubjectTitle !== currentSubjectTitle) {
              currentLocation = null;
              currentInstructor = null;
            }
            currentSubjectTitle = lineSubjectTitle;
          } else if (!currentSubjectTitle && i > 0) {
            const prevLine = rows[i - 1].trim();
            if (!TIME_RANGE_PATTERN.test(prevLine) && prevLine.length >= 3) {
              const cleanedPrev = cleanTitle(prevLine);
              if (cleanedPrev.length >= 3 && !isHeaderNoise(cleanedPrev)) {
                lineSubjectTitle = formatSubjectName(cleanedPrev);
              }
            }
          }
        }

        event.title = lineSubjectTitle ?? currentSubjectTitle ?? 'Class';
        parseTimeRangeMatch(match, event);

        const dayAfter = findDayAfterTime(line, match.end);
        const lineDayMatch =
          dayAfter ??
          matchFirst(MULTI_DAY_PATTERN, line) ??
          matchFirst(DAY_TOKEN_PATTERN, line) ??
          (i + 1 < rows.length ? standaloneDayMatch(rows[i + 1]) : null) ??
          (i > 0 ? standaloneDayMatch(rows[i - 1]) : null);

        if (lineDayMatch) {
          event.day = normalizeDayName(lineDayMatch.text);
        } else {
          event.needsReview = true;
        }

        const locMatch = matchFirst(LOCATION_PATTERN, line);
        if (locMatch) {
          event.location = locMatch.text.trim();
          currentLocation = event.location;
        } else if (currentLocation) {
          event.location = currentLocation;
        }

        const instrMatch = matchFirst(INSTRUCTOR_PATTERN, line);
        if (instrMatch && !(event.title ?? '').includes(instrMatch.text)) {
          event.instructor = instrMatch.text;
          currentInstructor = event.instructor;
        } else if (currentInstructor) {
          event.instructor = currentInstructor;
        }

        events.push(event);
      }
    }
  }

  return events;
}
