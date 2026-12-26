import { normalizeBounds } from './spatialText';
import {
  cleanTitle,
  COURSE_CODE_PATTERN,
  DAY_TOKEN_PATTERN,
  extractSubjectDescription,
  findDayAfterTime,
  formatSubjectName,
  INSTRUCTOR_PATTERN,
  isHeaderNoise,
  isNonCourseCode,
  LOCATION_PATTERN,
  matchFirst,
  MILITARY_TIME_RANGE_PATTERN,
  MULTI_DAY_PATTERN,
  normalizeDayName,
  parseTimeRangeMatch,
  TIME_RANGE_PATTERN,
} from './spatialRowAssembler';
import { createEmptyExtractedEvent, type ExtractedEvent, type OcrLine, type OcrResult } from './types';

function isLocationText(text: string): boolean {
  const clean = text.trim();
  return LOCATION_PATTERN.test(clean) && clean.length <= 15;
}

export function parseRadialAnchorGraph(ocrResult: OcrResult): ExtractedEvent[] {
  const events: ExtractedEvent[] = [];
  if (ocrResult.blocks.length === 0) return events;

  const allLines: OcrLine[] = [];
  for (const block of ocrResult.blocks) {
    allLines.push(...block.lines);
  }

  for (const block of ocrResult.blocks) {
    const readableLines = block.lines.filter((l) => l.text.trim().length > 0);
    const blockLines = readableLines.map((l) => l.text.trim());
    if (blockLines.length === 0) continue;

    for (let i = 0; i < blockLines.length; i++) {
      const line = blockLines[i];
      const tm =
        matchFirst(TIME_RANGE_PATTERN, line) ?? matchFirst(MILITARY_TIME_RANGE_PATTERN, line);
      if (!tm) continue;

      const event = createEmptyExtractedEvent({
        sourceColor: readableLines[i].sourceColor ?? null,
      });
      parseTimeRangeMatch(tm, event);

      const inlineDay = findDayAfterTime(line, tm.end);
      if (inlineDay) {
        event.day = normalizeDayName(inlineDay.text);
      } else {
        for (const bl of blockLines) {
          const dm = matchFirst(MULTI_DAY_PATTERN, bl) ?? matchFirst(DAY_TOKEN_PATTERN, bl);
          if (dm) {
            event.day = normalizeDayName(dm.text);
            break;
          }
        }
      }

      for (const bl of blockLines) {
        const cm = matchFirst(COURSE_CODE_PATTERN, bl);
        if (cm && !isNonCourseCode(cm)) {
          event.title = extractSubjectDescription(bl, cm);
          break;
        }
      }

      if (!event.title) {
        const before = cleanTitle(line.slice(0, tm.start).trim());
        if (before.length >= 3 && !isLocationText(before) && !isHeaderNoise(before)) {
          event.title = formatSubjectName(before);
        }
      }

      if (!event.title) {
        for (let j = 0; j < blockLines.length; j++) {
          if (j === i) continue;
          const cleaned = cleanTitle(blockLines[j]);
          if (cleaned.length >= 3 && !isLocationText(cleaned) && !isHeaderNoise(cleaned)) {
            event.title = formatSubjectName(cleaned);
            break;
          }
        }
      }

      for (const bl of blockLines) {
        const lm = matchFirst(LOCATION_PATTERN, bl);
        if (lm) {
          event.location = lm.text.trim();
          break;
        }
      }

      for (const bl of blockLines) {
        const im = matchFirst(INSTRUCTOR_PATTERN, bl);
        if (im && (!event.title || !event.title.includes(im.text))) {
          event.instructor = im.text;
          break;
        }
      }

      event.title ??= 'Class';
      if (event.startTime) events.push(event);
    }
  }

  if (events.length === 0 && allLines.length > 0) {
    for (const line of allLines) {
      const text = line.text.trim();
      const tm =
        matchFirst(TIME_RANGE_PATTERN, text) ?? matchFirst(MILITARY_TIME_RANGE_PATTERN, text);
      if (!tm) continue;

      const event = createEmptyExtractedEvent({ sourceColor: line.sourceColor ?? null });
      parseTimeRangeMatch(tm, event);

      const lineBounds = normalizeBounds(line.boundingBox);
      const anchorX = lineBounds?.left ?? 0;
      const anchorY = lineBounds?.top ?? 0;

      const inlineDay = findDayAfterTime(text, tm.end);
      if (inlineDay) {
        event.day = normalizeDayName(inlineDay.text);
      }

      let nearestTitleLine: OcrLine | null = null;
      let minTitleDist = Number.POSITIVE_INFINITY;

      for (const other of allLines) {
        if (other === line) continue;
        const otherText = other.text.trim();
        const ob = normalizeBounds(other.boundingBox);
        const ox = ob?.left ?? 0;
        const oy = ob?.top ?? 0;
        const dist = Math.hypot(ox - anchorX, oy - anchorY);
        if (dist > 250) continue;

        if (!event.day) {
          const dm =
            matchFirst(MULTI_DAY_PATTERN, otherText) ?? matchFirst(DAY_TOKEN_PATTERN, otherText);
          if (dm && otherText.length <= 12) {
            event.day = normalizeDayName(dm.text);
          }
        }
        if (!event.location) {
          const lm = matchFirst(LOCATION_PATTERN, otherText);
          if (lm) event.location = lm.text.trim();
        }
        const cm = matchFirst(COURSE_CODE_PATTERN, otherText);
        if (cm && !isNonCourseCode(cm)) {
          if (dist < minTitleDist) {
            minTitleDist = dist;
            event.title = extractSubjectDescription(otherText, cm);
          }
        } else if (!event.title && oy <= anchorY + 10) {
          const cleaned = cleanTitle(otherText);
          if (cleaned.length >= 3 && !isLocationText(cleaned) && !isHeaderNoise(cleaned)) {
            if (dist < minTitleDist) {
              minTitleDist = dist;
              nearestTitleLine = other;
            }
          }
        }
      }

      if (!event.title && nearestTitleLine) {
        event.title = formatSubjectName(cleanTitle(nearestTitleLine.text));
      }
      event.title ??= 'Class';
      if (event.startTime) events.push(event);
    }
  }

  return events;
}
