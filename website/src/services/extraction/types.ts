export interface OcrRect {
  left: number;
  top: number;
  right: number;
  bottom: number;
  width: number;
  height: number;
}

export interface OcrElement {
  text: string;
  boundingBox?: OcrRect | null;
}

export interface OcrLine {
  text: string;
  boundingBox?: OcrRect | null;
  elements: OcrElement[];
  sourceColor?: number | null;
}

export interface OcrBlock {
  text: string;
  lines: OcrLine[];
  boundingBox?: OcrRect | null;
}

export interface OcrResult {
  fullText: string;
  blocks: OcrBlock[];
  isSuccess: boolean;
  error?: string | null;
  warnings: string[];
}

export interface ExtractedEvent {
  title: string | null;
  day: string | null;
  startTime: string | null;
  endTime: string | null;
  location: string | null;
  instructor: string | null;
  category: string | null;
  color: number | null;
  sourceColor: number | null;
  originalTitle: string | null;
  confidence: number;
  needsReview: boolean;
  fieldConfidence: Record<string, number>;
}

export interface ExtractionResult {
  events: ExtractedEvent[];
  sourceImageDataUrl?: string | null;
  overallConfidence: number;
  warnings: string[];
  rawText: string;
  modelName: string;
  processingTimeMs: number;
  isLocalAi: boolean;
}

export function createEmptyExtractedEvent(
  partial: Partial<ExtractedEvent> = {},
): ExtractedEvent {
  return {
    title: null,
    day: null,
    startTime: null,
    endTime: null,
    location: null,
    instructor: null,
    category: null,
    color: null,
    sourceColor: null,
    originalTitle: null,
    confidence: 0.5,
    needsReview: true,
    fieldConfidence: {},
    ...partial,
  };
}

export function dayNameToNumber(dayStr: string | null | undefined): number | null {
  if (!dayStr) return null;
  const normalized = dayStr.trim().toLowerCase();
  const dayMap: Record<string, number> = {
    monday: 1,
    mon: 1,
    m: 1,
    mo: 1,
    tuesday: 2,
    tue: 2,
    t: 2,
    tu: 2,
    tues: 2,
    wednesday: 3,
    wed: 3,
    w: 3,
    we: 3,
    thursday: 4,
    thu: 4,
    th: 4,
    thurs: 4,
    thur: 4,
    h: 4,
    friday: 5,
    fri: 5,
    f: 5,
    fr: 5,
    saturday: 6,
    sat: 6,
    sa: 6,
    s: 6,
    sunday: 7,
    sun: 7,
    su: 7,
  };
  return dayMap[normalized] ?? null;
}

export function makeRectFromLTRB(
  left: number,
  top: number,
  right: number,
  bottom: number,
): OcrRect {
  return {
    left,
    top,
    right,
    bottom,
    width: Math.max(0, right - left),
    height: Math.max(0, bottom - top),
  };
}

export function makeRectFromLTWH(
  left: number,
  top: number,
  width: number,
  height: number,
): OcrRect {
  return {
    left,
    top,
    right: left + width,
    bottom: top + height,
    width,
    height,
  };
}
