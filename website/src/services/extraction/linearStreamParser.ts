import {
  cleanSubjectPrefix,
  cleanTitle,
  COURSE_CODE_PATTERN,
  DAY_TOKEN_PATTERN,
  extractSubjectDescription,
  findDayAfterTime,
  findMergedTimeMatches,
  formatSubjectName,
  INSTRUCTOR_PATTERN,
  isHeaderNoise,
  isNonCourseCode,
  LOCATION_PATTERN,
  matchAllSpans,
  matchFirst,
  MILITARY_TIME_RANGE_PATTERN,
  MULTI_DAY_PATTERN,
  normalizeDayName,
  parseTimeRangeMatch,
  standaloneDayMatch,
  TIME_RANGE_PATTERN,
  type RegexSpan,
} from './spatialRowAssembler';
import { createEmptyExtractedEvent, type ExtractedEvent, type OcrResult } from './types';

function isSubjectText(text: string): boolean {
  const clean = cleanTitle(text);
  return (
    clean.length >= 3 &&
    /[A-Za-z]/.test(clean) &&
    !isHeaderNoise(clean) &&
    standaloneDayMatch(clean) === null &&
    !TIME_RANGE_PATTERN.test(clean) &&
    !MILITARY_TIME_RANGE_PATTERN.test(clean) &&
    !(LOCATION_PATTERN.test(clean) && clean.length <= 18)
  );
}

export function parseLinearStream(ocrResult: OcrResult): ExtractedEvent[] {
  const rawLines = ocrResult.fullText
    .split('\n')
    .map((l) => l.trim())
    .filter((l) => l.length > 0);
  if (rawLines.length === 0) return [];

  const events: ExtractedEvent[] = [];
  let currentSubjectTitle: string | null = null;
  let currentLocation: string | null = null;
  let currentInstructor: string | null = null;
  let currentDay: string | null = null;

  for (let i = 0; i < rawLines.length; i++) {
    const line = rawLines[i];
    const dayHeading = standaloneDayMatch(line);
    if (dayHeading) {
      currentDay = normalizeDayName(dayHeading.text);
      currentSubjectTitle = null;
      currentLocation = null;
      currentInstructor = null;
      continue;
    }

    let courseMatch: RegexSpan | null = null;
    for (const m of matchAllSpans(COURSE_CODE_PATTERN, line)) {
      if (!isNonCourseCode(m)) {
        courseMatch = m;
        break;
      }
    }

    let lineSubjectTitle: string | null = null;
    if (courseMatch) {
      currentSubjectTitle = extractSubjectDescription(line, courseMatch);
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
          if (isSubjectText(cleanedBefore)) {
            lineSubjectTitle = formatSubjectName(cleanedBefore);
            if (lineSubjectTitle !== currentSubjectTitle) {
              currentLocation = null;
              currentInstructor = null;
            }
            currentSubjectTitle = lineSubjectTitle;
          } else {
            const afterTime =
              allMatches.length === 1 ? cleanSubjectPrefix(line.slice(match.end)) : '';
            if (isSubjectText(afterTime)) {
              lineSubjectTitle = formatSubjectName(afterTime);
              currentSubjectTitle = lineSubjectTitle;
              currentLocation = null;
              currentInstructor = null;
            }
          }

          if (!lineSubjectTitle && !currentSubjectTitle && i + 1 < rawLines.length && isSubjectText(rawLines[i + 1])) {
            lineSubjectTitle = formatSubjectName(rawLines[i + 1]);
          } else if (!lineSubjectTitle && !currentSubjectTitle && i > 0) {
            const prevLine = rawLines[i - 1].trim();
            if (!TIME_RANGE_PATTERN.test(prevLine) && prevLine.length >= 3) {
              const cleanedPrev = cleanTitle(prevLine);
              if (isSubjectText(cleanedPrev)) {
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
          (!currentDay && i + 1 < rawLines.length ? standaloneDayMatch(rawLines[i + 1]) : null) ??
          (i > 0 ? standaloneDayMatch(rawLines[i - 1]) : null);

        if (lineDayMatch) {
          event.day = normalizeDayName(lineDayMatch.text);
        } else if (currentDay) {
          event.day = currentDay;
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
