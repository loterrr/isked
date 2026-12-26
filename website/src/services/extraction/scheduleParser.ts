import { eventError, validInterval } from '../../domain/scheduleValidation';
import { parseLinearStream } from './linearStreamParser';
import { parseMatrixGrid } from './matrixGridSlicer';
import { parseRadialAnchorGraph } from './radialAnchorGraphMatcher';
import {
  COURSE_CODE_PATTERN,
  matchAllSpans,
  normalizeDayName,
  parseSpatialRows,
} from './spatialRowAssembler';
import { matchSubjects } from './subjectMatcher';
import {
  dayNameToNumber,
  type ExtractedEvent,
  type ExtractionResult,
  type OcrResult,
} from './types';

const CATEGORY_PATTERN =
  /\b(internship|intern|ojt|practicum|work|duty|shift|training|lecture|lec|laboratory|lab|tutorial|tut|seminar|sem|workshop|clinic|recitation|discussion)\b/i;

export function preprocessOcrText(text: string): string {
  return text
    .replaceAll('O0:', '00:')
    .replaceAll('o0:', '00:')
    .replaceAll(':O0', ':00')
    .replaceAll(':o0', ':00')
    .replace(/\bO0\b/g, '00')
    .replace(/\bl2:/g, '12:')
    .replace(/\bl0:/g, '10:')
    .replace(/\bll:/g, '11:')
    .replace(/\bl:/g, '1:')
    .replace(/\bl2\b/g, '12')
    .replace(/\bl0\b/g, '10')
    .replace(/\bll\b/g, '11');
}

function sanitizeOcrResult(input: OcrResult): OcrResult {
  return {
    fullText: preprocessOcrText(input.fullText),
    blocks: input.blocks.map((b) => ({
      text: preprocessOcrText(b.text),
      boundingBox: b.boundingBox,
      lines: b.lines.map((l) => ({
        text: preprocessOcrText(l.text),
        boundingBox: l.boundingBox,
        sourceColor: l.sourceColor,
        elements: l.elements.map((e) => ({
          text: preprocessOcrText(e.text),
          boundingBox: e.boundingBox,
        })),
      })),
    })),
    isSuccess: input.isSuccess,
    error: input.error,
    warnings: [...input.warnings],
  };
}

export function resolveMultiDayTag(tag: string): string[] {
  const clean = tag.replace(/[/\-\s]+/g, '').toUpperCase();
  const presets: Record<string, string[]> = {
    MWF: ['Monday', 'Wednesday', 'Friday'],
    TTH: ['Tuesday', 'Thursday'],
    TTHS: ['Tuesday', 'Thursday', 'Saturday'],
    MW: ['Monday', 'Wednesday'],
    WF: ['Wednesday', 'Friday'],
    THF: ['Thursday', 'Friday'],
    THFR: ['Thursday', 'Friday'],
    TF: ['Tuesday', 'Friday'],
    FS: ['Friday', 'Saturday'],
    MS: ['Monday', 'Saturday'],
    WS: ['Wednesday', 'Saturday'],
    SS: ['Saturday', 'Sunday'],
    SATSUN: ['Saturday', 'Sunday'],
    SASU: ['Saturday', 'Sunday'],
    MF: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'],
    MTWTF: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'],
    MTWTHF: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'],
    MTH: ['Monday', 'Thursday'],
    MTWTH: ['Monday', 'Tuesday', 'Wednesday', 'Thursday'],
  };
  if (clean in presets) return presets[clean];

  const tokens = tag.split(/\s*[/,;&-]\s*/).filter(Boolean);
  if (tokens.length > 1 && tokens.every((t) => dayNameToNumber(t) !== null)) {
    return Array.from(new Set(tokens.map(normalizeDayName)));
  }
  return [normalizeDayName(tag)];
}

export function expandMultiDayEvents(events: ExtractedEvent[]): ExtractedEvent[] {
  const expanded: ExtractedEvent[] = [];
  for (const event of events) {
    const day = event.day?.trim().toUpperCase();
    if (day && (day.length > 1 || day.includes('/'))) {
      const days = resolveMultiDayTag(day);
      for (const resolvedDay of days) {
        expanded.push({
          ...event,
          day: resolvedDay,
          fieldConfidence: { ...event.fieldConfidence },
        });
      }
    } else {
      expanded.push(event);
    }
  }
  return expanded;
}

export function normalizeCategory(raw: string): string {
  const lower = raw.toLowerCase();
  if (
    lower.includes('intern') ||
    lower.includes('ojt') ||
    lower.includes('practicum') ||
    lower.includes('duty')
  ) {
    return 'internship';
  }
  if (lower.includes('lab')) return 'lab';
  if (lower.includes('lec')) return 'lecture';
  if (lower.includes('sem')) return 'seminar';
  if (lower.includes('tut')) return 'tutorial';
  if (lower.includes('work')) return 'workshop';
  return 'class';
}

export function normalizeEventData(event: ExtractedEvent): void {
  if (!event.category) {
    const text = `${event.title ?? ''} ${event.location ?? ''}`.toLowerCase();
    const match = CATEGORY_PATTERN.exec(text);
    event.category = match ? normalizeCategory(match[0]) : 'class';
  }
}

export function calculateEventConfidence(event: ExtractedEvent): void {
  let conf = 0;

  if (
    event.title &&
    event.title !== 'Subject' &&
    event.title !== 'Class' &&
    event.title !== 'Unknown Title'
  ) {
    conf += 0.35;
    event.fieldConfidence.title = 0.9;
  } else {
    event.fieldConfidence.title = 0.3;
  }

  if (validInterval(event.startTime, event.endTime)) {
    conf += 0.35;
    event.fieldConfidence.time = 0.95;
  } else {
    event.fieldConfidence.time = 0.2;
  }

  if (dayNameToNumber(event.day) !== null) {
    conf += 0.2;
    event.fieldConfidence.day = 0.9;
  } else {
    event.fieldConfidence.day = 0.2;
  }

  if (event.location) {
    conf += 0.05;
    event.fieldConfidence.location = 0.85;
  }
  if (event.instructor) {
    conf += 0.05;
    event.fieldConfidence.instructor = 0.85;
  }

  const capped =
    event.fieldConfidence.inferred === 0 ||
    event.fieldConfidence.matchedLabel === 0 ||
    event.fieldConfidence.invalidMeridiem === 0
      ? 0.65
      : 1.0;

  event.confidence = Math.max(0.1, Math.min(capped, conf));
  event.needsReview =
    event.fieldConfidence.inferred === 0 ||
    event.fieldConfidence.matchedLabel === 0 ||
    event.fieldConfidence.invalidMeridiem === 0 ||
    event.confidence < 0.7 ||
    eventError({
      title: event.title,
      weekday: dayNameToNumber(event.day),
      start: event.startTime,
      end: event.endTime,
    }) !== null;
}

export function deduplicateExtractedEvents(events: ExtractedEvent[]): ExtractedEvent[] {
  const unique = new Map<string, ExtractedEvent>();
  for (const e of events) {
    const key = `${e.day}_${e.startTime}_${e.endTime}_${e.title?.toLowerCase()}`;
    if (!unique.has(key)) {
      unique.set(key, e);
    }
  }
  return Array.from(unique.values());
}

function synthesizeEnsemble(candidateSets: ExtractedEvent[][]): ExtractedEvent[] {
  if (candidateSets.length === 0) return [];
  let bestSet = candidateSets[0];
  let bestScore = -1;

  const matrixSet = candidateSets.find(
    (set) => set.length > 0 && set.every((e) => e.fieldConfidence.layout === 1),
  );

  for (const set of candidateSets) {
    if (set.length === 0) continue;
    let richCount = 0;
    const distinctDays = new Set<string>();
    let titleQuality = 0;

    for (const e of set) {
      if (e.day) distinctDays.add(e.day);
      if (e.title && e.title !== 'Class' && e.title !== 'Subject' && e.title !== 'Unknown Title') {
        richCount++;
        const wordCount = e.title.split(' ').filter(Boolean).length;
        const codesInTitle = matchAllSpans(COURSE_CODE_PATTERN, e.title).length;
        if (codesInTitle > 1) {
          titleQuality -= 5;
        } else if (wordCount > 7) {
          titleQuality += 0.3;
        } else {
          titleQuality += 1.5;
        }
      }
    }

    const score = richCount * 2 + distinctDays.size * 2 + titleQuality;
    if (score > bestScore) {
      bestScore = score;
      bestSet = set;
    }
  }

  if (matrixSet) bestSet = matrixSet;

  return bestSet.map((event) => {
    const clone: ExtractedEvent = {
      ...event,
      fieldConfidence: { ...event.fieldConfidence },
    };
    for (const set of candidateSets) {
      if (set === bestSet) continue;
      for (const other of set) {
        if (
          other.day === clone.day &&
          other.startTime === clone.startTime &&
          other.endTime === clone.endTime &&
          other.title?.trim().toLowerCase() === clone.title?.trim().toLowerCase()
        ) {
          clone.location ??= other.location;
          clone.instructor ??= other.instructor;
          if ((!clone.title || clone.title === 'Class') && other.title && other.title !== 'Class') {
            clone.title = other.title;
          }
        }
      }
    }
    return clone;
  });
}

export function finalizeExtractedEvents(
  rawEvents: ExtractedEvent[],
  rawText: string,
  warnings: string[],
  modelName = 'iSked Spatial Ensemble Engine',
): ExtractionResult {
  let events = expandMultiDayEvents(rawEvents);
  matchSubjects(events, warnings);
  events = deduplicateExtractedEvents(events);

  const finalEvents: ExtractedEvent[] = [];
  for (const event of events) {
    normalizeEventData(event);
    calculateEventConfidence(event);
    if (event.needsReview) {
      const issue = eventError({
        title: event.title,
        weekday: dayNameToNumber(event.day),
        start: event.startTime,
        end: event.endTime,
      });
      if (issue) {
        warnings.push(`${event.title ?? 'Class'}: ${issue}`);
      } else if (
        event.fieldConfidence.inferred === 0 ||
        event.fieldConfidence.invalidMeridiem === 0
      ) {
        warnings.push(`${event.title ?? 'Class'}: Confirm the start and end times.`);
      }
    }
    if (event.title || event.startTime) {
      finalEvents.push(event);
    }
  }

  if (finalEvents.length === 0) {
    warnings.push(
      'Could not automatically parse schedule entries. Try taking a clearer photo or manually edit the table.',
    );
  }

  const totalConfidence = finalEvents.reduce((sum, e) => sum + e.confidence, 0);
  const overallConfidence = finalEvents.length === 0 ? 0 : totalConfidence / finalEvents.length;

  return {
    events: finalEvents,
    overallConfidence,
    warnings: Array.from(new Set(warnings)),
    rawText,
    modelName,
    processingTimeMs: 0,
    isLocalAi: true,
  };
}

export function parseScheduleFromOcr(ocrResult: OcrResult): ExtractionResult {
  const started = Date.now();
  const sanitized = sanitizeOcrResult(ocrResult);
  const warnings = [...sanitized.warnings];

  if (!sanitized.fullText.trim() && sanitized.blocks.length === 0) {
    return {
      events: [],
      overallConfidence: 0,
      warnings: ['No text detected in the image'],
      rawText: '',
      modelName: 'iSked Spatial Ensemble Engine',
      processingTimeMs: 0,
      isLocalAi: true,
    };
  }

  const candidates: ExtractedEvent[][] = [];
  const attempt = (label: string, fn: () => ExtractedEvent[]) => {
    try {
      const res = fn();
      if (res.length > 0) candidates.push(res);
    } catch {
      warnings.push(`Could not fully read the ${label} layout. Check extracted entries.`);
    }
  };

  attempt('weekday grid', () => parseMatrixGrid(sanitized, warnings));
  attempt('table', () => parseSpatialRows(sanitized));
  attempt('cards', () => parseRadialAnchorGraph(sanitized));
  attempt('text list', () => parseLinearStream(sanitized));

  let events = synthesizeEnsemble(candidates);
  if (events.length === 0 && candidates.length > 0) {
    events = candidates[0];
  }

  const result = finalizeExtractedEvents(events, sanitized.fullText, warnings);
  return {
    ...result,
    processingTimeMs: Date.now() - started,
  };
}
