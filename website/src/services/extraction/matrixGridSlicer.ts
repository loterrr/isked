import { timeMinutes } from '../../domain/scheduleValidation';
import {
  cleanTitle,
  findDayAfterTime,
  formatSubjectName,
  LOCATION_PATTERN,
  matchFirst,
  MILITARY_TIME_RANGE_PATTERN,
  parseTimeRangeMatch,
  standaloneDayMatch,
  TIME_RANGE_PATTERN,
  type RegexSpan,
} from './spatialRowAssembler';
import {
  columnEdges,
  detectDayColumns,
  median,
  normalizeBounds,
  rectCenter,
  rectsOverlap,
  splitSpatialLines,
} from './spatialText';
import { createEmptyExtractedEvent, type ExtractedEvent, type OcrLine, type OcrResult } from './types';

function findTimeMatch(text: string): RegexSpan | null {
  return (
    matchFirst(TIME_RANGE_PATTERN, text) ?? matchFirst(MILITARY_TIME_RANGE_PATTERN, text)
  );
}

function collectAnchors(lines: OcrLine[]): OcrLine[] {
  const unique: Array<{ line: OcrLine; start: string | null; end: string | null }> = [];
  for (const line of lines) {
    const match = findTimeMatch(line.text);
    if (!match) continue;
    const event = createEmptyExtractedEvent();
    parseTimeRangeMatch(match, event);
    const box = normalizeBounds(line.boundingBox);
    if (!box) continue;

    const overlaps = unique.some((other) => {
      const otherBox = normalizeBounds(other.line.boundingBox)!;
      return (
        other.start === event.startTime &&
        other.end === event.endTime &&
        rectsOverlap(otherBox, box) &&
        Math.abs(rectCenter(otherBox).dy - rectCenter(box).dy) <
          Math.max(otherBox.height, box.height)
      );
    });
    if (!overlaps) {
      unique.push({ line, start: event.startTime, end: event.endTime });
    }
  }
  return unique.map((u) => u.line);
}

function readCellText(text: string, event: ExtractedEvent, titles: string[]): void {
  let clean = cleanTitle(text);
  if (!clean || !/[A-Za-z]/.test(clean)) return;
  if (standaloneDayMatch(clean)) return;
  const lower = clean.toLowerCase();
  if (
    /^(?:schedule|time|day|subject|course|student|semester|school year|registration|study load|curriculum)\b/.test(
      lower,
    )
  ) {
    return;
  }
  if (/^(?:prof\.|dr\.|engr\.|atty\.|instructor\s*:)/i.test(clean)) {
    event.instructor ??= clean;
    return;
  }
  const location = matchFirst(LOCATION_PATTERN, clean);
  if (location && location.start === 0 && location.end === clean.length) {
    event.location ??= location.text;
    return;
  }
  clean = clean.replace(/\s+/g, ' ');
  if (!titles.some((t) => t.toLowerCase() === clean.toLowerCase())) {
    titles.push(clean);
  }
}

export function parseMatrixGrid(result: OcrResult, warnings: string[]): ExtractedEvent[] {
  const lines = splitSpatialLines(result);
  const headers = detectDayColumns(lines);
  if (headers.length < 2) return [];

  const height = median(lines.map((l) => normalizeBounds(l.boundingBox)?.height ?? 0));
  const spacings: number[] = [];
  for (let i = 1; i < headers.length; i++) {
    spacings.push(rectCenter(headers[i].box).dx - rectCenter(headers[i - 1].box).dx);
  }
  const spacing = median(spacings);

  const columns = new Map<string, OcrLine[]>(headers.map((h) => [h.day, []]));
  const axisLines: OcrLine[] = [];
  const headerBottom = Math.max(...headers.map((h) => h.box.bottom));

  for (const line of lines) {
    const box = normalizeBounds(line.boundingBox);
    if (!box || rectCenter(box).dy <= headerBottom) continue;
    const x = rectCenter(box).dx;
    if (x <= rectCenter(headers[0].box).dx - spacing * 0.45) {
      axisLines.push(line);
      continue;
    }
    if (x > rectCenter(headers[headers.length - 1].box).dx + spacing * 0.5) continue;

    for (let i = 0; i < headers.length; i++) {
      const { left, right } = columnEdges(headers, spacing, i);
      if (x >= left && x < right) {
        if (box.width <= (right - left) * 1.25) {
          columns.get(headers[i].day)!.push(line);
        }
        break;
      }
      if (i + 1 < headers.length) {
        const nextLeft = columnEdges(headers, spacing, i + 1).left;
        if (x >= right && x < nextLeft && box.width <= spacing * 1.25) {
          const gapKey = `_gap_${i}`;
          const gapList = columns.get(gapKey) ?? [];
          gapList.push(line);
          columns.set(gapKey, gapList);
          break;
        }
      }
    }
  }

  if (Array.from(columns.keys()).some((k) => k.startsWith('_gap_'))) {
    warnings.push('A weekday header could not be read. Choose the day for those entries.');
  }

  const events: ExtractedEvent[] = [];
  const allGaps: number[] = [];
  for (const column of columns.values()) {
    column.sort(
      (a, b) => normalizeBounds(a.boundingBox)!.top - normalizeBounds(b.boundingBox)!.top,
    );
    const anchors = collectAnchors(column);
    for (let i = 1; i < anchors.length; i++) {
      allGaps.push(
        rectCenter(normalizeBounds(anchors[i].boundingBox)!).dy -
          rectCenter(normalizeBounds(anchors[i - 1].boundingBox)!).dy,
      );
    }
  }

  const rowStep = median(allGaps, height * 7);
  for (const [colKey, colLines] of columns.entries()) {
    const anchors = collectAnchors(colLines);
    if (anchors.length === 0) continue;
    const owned = new Map<OcrLine, OcrLine[]>(anchors.map((a) => [a, []]));

    for (const line of colLines) {
      if (findTimeMatch(line.text)) continue;
      const box = normalizeBounds(line.boundingBox)!;
      let closest: OcrLine | null = null;
      let bestDistance = Number.POSITIVE_INFINITY;

      for (const anchor of anchors) {
        const anchorBox = normalizeBounds(anchor.boundingBox)!;
        const edgeDistance =
          box.top >= anchorBox.bottom
            ? box.top - anchorBox.bottom
            : anchorBox.top >= box.bottom
              ? anchorBox.top - box.bottom
              : 0;
        const centerDistance = Math.abs(rectCenter(box).dy - rectCenter(anchorBox).dy);
        if (centerDistance > rowStep * 0.55 || edgeDistance > height * 4) continue;
        if (edgeDistance < bestDistance) {
          bestDistance = edgeDistance;
          closest = anchor;
        }
      }
      if (closest) owned.get(closest)!.push(line);
    }

    for (const anchor of anchors) {
      const match = findTimeMatch(anchor.text)!;
      const event = createEmptyExtractedEvent({
        day: colKey.startsWith('_gap_') ? null : colKey,
        sourceColor: anchor.sourceColor ?? null,
        fieldConfidence: { layout: 1 },
      });
      parseTimeRangeMatch(match, event);

      const titleParts: string[] = [];
      const inline = `${anchor.text.slice(0, match.start)} ${anchor.text.slice(match.end)}`;
      readCellText(inline, event, titleParts);

      const nearby = [...owned.get(anchor)!].sort(
        (a, b) => normalizeBounds(a.boundingBox)!.top - normalizeBounds(b.boundingBox)!.top,
      );
      for (const line of nearby) {
        readCellText(line.text, event, titleParts);
        event.sourceColor ??= line.sourceColor ?? null;
      }

      if (titleParts.length > 0) {
        event.title = formatSubjectName(titleParts.join(' '));
      }
      if (!event.title) {
        warnings.push(`${colKey} ${event.startTime ?? ''}: A time block has no readable subject.`);
      }
      events.push(event);
    }
  }

  const axis: Array<{ y: number; time: string }> = [];
  for (const line of axisLines) {
    const match = /^(\d{1,2})[:.](\d{2})\s*(AM|PM|a\.m\.?|p\.m\.?)?$/i.exec(line.text.trim());
    if (!match) continue;
    let hour = Number.parseInt(match[1], 10);
    const suffix = match[3]?.toLowerCase().replace(/\./g, '');
    if (suffix) {
      if (hour < 1 || hour > 12) continue;
      hour = (hour % 12) + (suffix === 'pm' ? 12 : 0);
    }
    const time = `${String(hour).padStart(2, '0')}:${match[2]}`;
    if (timeMinutes(time) === null) continue;
    const box = normalizeBounds(line.boundingBox);
    if (box) axis.push({ y: box.top, time });
  }
  axis.sort((a, b) => a.y - b.y);

  if (axis.length >= 2) {
    for (const [colKey, colLines] of columns.entries()) {
      const grouped = new Map<number, string[]>();
      for (const line of colLines) {
        if (findTimeMatch(line.text)) continue;
        const y = normalizeBounds(line.boundingBox)!.top;
        let tickIndex = -1;
        for (let i = 0; i < axis.length; i++) {
          if (axis[i].y <= y + height * 0.25) tickIndex = i;
        }
        if (tickIndex < 0) continue;
        const titleParts: string[] = [];
        readCellText(line.text, createEmptyExtractedEvent(), titleParts);
        if (titleParts.length === 0) continue;

        const start = timeMinutes(axis[tickIndex].time)!;
        const end =
          tickIndex + 1 < axis.length ? timeMinutes(axis[tickIndex + 1].time)! : 1440;
        const covered = events.some((e) => {
          const min = timeMinutes(e.startTime);
          return e.day === colKey && min !== null && min >= start && min < end;
        });
        if (covered) continue;

        const list = grouped.get(tickIndex) ?? [];
        list.push(...titleParts);
        grouped.set(tickIndex, list);
      }
      for (const [tickIdx, words] of grouped.entries()) {
        events.push(
          createEmptyExtractedEvent({
            title: formatSubjectName(words.join(' ')),
            day: colKey.startsWith('_gap_') ? null : colKey,
            startTime: axis[tickIdx].time,
            fieldConfidence: { inferred: 0, layout: 1 },
          }),
        );
      }
    }
    if (events.some((e) => !e.endTime)) {
      warnings.push(
        'Axis-based times need confirmation. Text positions do not prove class duration.',
      );
    }
  }

  void findDayAfterTime;
  return events;
}
