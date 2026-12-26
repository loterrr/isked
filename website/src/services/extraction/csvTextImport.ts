import { normalizeDayName } from './spatialRowAssembler';
import {
  finalizeExtractedEvents,
  parseScheduleFromOcr,
} from './scheduleParser';
import { createEmptyExtractedEvent, type ExtractionResult } from './types';

function splitCsvRow(line: string): string[] {
  const fields: string[] = [];
  let current = '';
  let inQuotes = false;

  for (let i = 0; i < line.length; i++) {
    const ch = line[i];
    if (ch === '"') {
      if (inQuotes && line[i + 1] === '"') {
        current += '"';
        i++;
      } else {
        inQuotes = !inQuotes;
      }
    } else if (ch === ',' && !inQuotes) {
      fields.push(current.trim());
      current = '';
    } else {
      current += ch;
    }
  }
  fields.push(current.trim());
  return fields;
}

function parseSingleTime(raw: string): string | null {
  const clean = raw.trim();
  const match = /^(\d{1,2})[:.](\d{2})\s*(AM|PM)?$/i.exec(clean);
  if (!match) return null;
  let hour = Number.parseInt(match[1], 10);
  const minute = Number.parseInt(match[2], 10);
  const suffix = match[3]?.toUpperCase();
  if (minute > 59) return null;
  if (suffix) {
    if (hour < 1 || hour > 12) return null;
    hour = (hour % 12) + (suffix === 'PM' ? 12 : 0);
  } else if (hour > 23) {
    return null;
  }
  return `${String(hour).padStart(2, '0')}:${String(minute).padStart(2, '0')}`;
}

function looksLikeCsvSchedule(lines: string[]): boolean {
  if (lines.length === 0) return false;
  const firstCols = splitCsvRow(lines[0]);
  if (firstCols.length < 4) return false;
  const headerJoined = firstCols.join(',').toLowerCase();
  if (headerJoined.includes('title') && headerJoined.includes('day') && headerJoined.includes('start')) {
    return true;
  }
  return lines.every((l) => splitCsvRow(l).length >= 4);
}

export function parseScheduleFromText(rawText: string): ExtractionResult {
  const lines = rawText
    .split(/\r?\n/)
    .map((l) => l.trim())
    .filter(Boolean);

  if (lines.length === 0) {
    return {
      events: [],
      overallConfidence: 0,
      warnings: ['Paste schedule text or CSV rows before parsing.'],
      rawText: '',
      modelName: 'iSked Text & CSV Parser',
      processingTimeMs: 0,
      isLocalAi: true,
    };
  }

  if (looksLikeCsvSchedule(lines)) {
    const warnings: string[] = [];
    const firstCols = splitCsvRow(lines[0]).map((c) => c.toLowerCase());
    const hasHeader =
      firstCols.some((c) => c.includes('title') || c.includes('subject')) &&
      firstCols.some((c) => c.includes('day'));
    const dataLines = hasHeader ? lines.slice(1) : lines;

    const events = dataLines.map((line) => {
      const cols = splitCsvRow(line);
      const [title, day, startRaw, endRaw, location, instructor, category] = cols;
      return createEmptyExtractedEvent({
        title: title || null,
        day: day ? normalizeDayName(day) : null,
        startTime: startRaw ? parseSingleTime(startRaw) : null,
        endTime: endRaw ? parseSingleTime(endRaw) : null,
        location: location || null,
        instructor: instructor || null,
        category: category ? category.toLowerCase() : null,
      });
    });

    return finalizeExtractedEvents(events, rawText, warnings, 'iSked CSV Importer');
  }

  return parseScheduleFromOcr({
    isSuccess: true,
    fullText: rawText,
    blocks: [],
    warnings: [],
  });
}
