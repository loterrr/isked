import {
  makeRectFromLTRB,
  type OcrElement,
  type OcrLine,
  type OcrRect,
  type OcrResult,
} from './types';

export interface DayColumnHeader {
  day: string;
  box: OcrRect;
}

export function rectCenter(box: OcrRect): { dx: number; dy: number } {
  return {
    dx: (box.left + box.right) / 2,
    dy: (box.top + box.bottom) / 2,
  };
}

export function rectsOverlap(a: OcrRect, b: OcrRect): boolean {
  return a.left < b.right && b.left < a.right && a.top < b.bottom && b.top < a.bottom;
}

export function expandRect(a: OcrRect, b: OcrRect): OcrRect {
  return makeRectFromLTRB(
    Math.min(a.left, b.left),
    Math.min(a.top, b.top),
    Math.max(a.right, b.right),
    Math.max(a.bottom, b.bottom),
  );
}

export function normalizeBounds(box: unknown): OcrRect | null {
  if (!box || typeof box !== 'object') return null;
  const obj = box as Record<string, unknown>;
  const left = typeof obj.left === 'number' ? obj.left : 0;
  const top = typeof obj.top === 'number' ? obj.top : 0;
  const right =
    typeof obj.right === 'number'
      ? obj.right
      : left + (typeof obj.width === 'number' ? obj.width : 50);
  const bottom =
    typeof obj.bottom === 'number'
      ? obj.bottom
      : top + (typeof obj.height === 'number' ? obj.height : 20);
  if (![left, top, right, bottom].every(Number.isFinite)) return null;
  return makeRectFromLTRB(left, top, right, bottom);
}

export function median(values: Iterable<number>, fallback = 20): number {
  const sorted = Array.from(values)
    .filter((v) => Number.isFinite(v) && v > 0)
    .sort((a, b) => a - b);
  if (sorted.length === 0) return fallback;
  const middle = Math.floor(sorted.length / 2);
  return sorted.length % 2 === 1
    ? sorted[middle]
    : (sorted[middle - 1] + sorted[middle]) / 2;
}

export function columnEdges(
  headers: DayColumnHeader[],
  spacing: number,
  index: number,
): { left: number; right: number } {
  const center = rectCenter(headers[index].box).dx;
  const left =
    index === 0
      ? center - spacing * 0.5
      : Math.max(
          center - spacing * 0.55,
          (rectCenter(headers[index - 1].box).dx + center) / 2,
        );
  const right =
    index === headers.length - 1
      ? center + spacing * 0.5
      : Math.min(
          center + spacing * 0.55,
          (center + rectCenter(headers[index + 1].box).dx) / 2,
        );
  return { left, right };
}

// Split single OCR rows across wide horizontal gaps into distinct column fragments.
export function splitSpatialLines(result: OcrResult): OcrLine[] {
  const output: OcrLine[] = [];

  for (const block of result.blocks) {
    for (const line of block.lines) {
      const elements = line.elements
        .filter((e) => normalizeBounds(e.boundingBox) !== null)
        .sort(
          (a, b) => normalizeBounds(a.boundingBox)!.left - normalizeBounds(b.boundingBox)!.left,
        );

      if (elements.length < 2) {
        output.push(line);
        continue;
      }

      const height = median(elements.map((e) => normalizeBounds(e.boundingBox)!.height));
      const groups: OcrElement[][] = [[elements[0]]];
      for (const element of elements.slice(1)) {
        const previous = normalizeBounds(groups[groups.length - 1][groups[groups.length - 1].length - 1].boundingBox)!;
        const current = normalizeBounds(element.boundingBox)!;
        if (current.left - previous.right > height * 1.8) {
          groups.push([]);
        }
        groups[groups.length - 1].push(element);
      }

      if (groups.length === 1) {
        output.push(line);
        continue;
      }

      for (const group of groups) {
        let rectangle = normalizeBounds(group[0].boundingBox)!;
        for (const element of group.slice(1)) {
          rectangle = expandRect(rectangle, normalizeBounds(element.boundingBox)!);
        }
        output.push({
          text: group.map((e) => e.text).join(' '),
          boundingBox: rectangle,
          elements: group,
          sourceColor: line.sourceColor,
        });
      }
    }
  }

  const unique: OcrLine[] = [];
  for (const line of output) {
    const box = normalizeBounds(line.boundingBox);
    const key = line.text.toLowerCase().replace(/\s+/g, '');
    const duplicate =
      box !== null &&
      unique.some((other) => {
        const otherBox = normalizeBounds(other.boundingBox);
        return (
          otherBox !== null &&
          rectsOverlap(otherBox, box) &&
          other.text.toLowerCase().replace(/\s+/g, '') === key &&
          Math.abs(rectCenter(otherBox).dy - rectCenter(box).dy) <
            Math.max(otherBox.height, box.height) * 0.75
        );
      });
    if (!duplicate) unique.push(line);
  }
  return unique;
}

export function detectDayColumns(lines: OcrLine[]): DayColumnHeader[] {
  const names: Record<string, string> = {
    mon: 'Monday',
    monday: 'Monday',
    mo: 'Monday',
    tue: 'Tuesday',
    tues: 'Tuesday',
    tuesday: 'Tuesday',
    tu: 'Tuesday',
    wed: 'Wednesday',
    wednesday: 'Wednesday',
    we: 'Wednesday',
    thu: 'Thursday',
    thur: 'Thursday',
    thurs: 'Thursday',
    thursday: 'Thursday',
    th: 'Thursday',
    fri: 'Friday',
    friday: 'Friday',
    fr: 'Friday',
    sat: 'Saturday',
    saturday: 'Saturday',
    sa: 'Saturday',
    sun: 'Sunday',
    sunday: 'Sunday',
    su: 'Sunday',
  };

  const headers: DayColumnHeader[] = [];
  for (const line of lines) {
    const day = names[line.text.trim().toLowerCase().replace(/[.:]$/, '')];
    const box = normalizeBounds(line.boundingBox);
    if (day && box && box.width > 0 && box.height > 0) {
      headers.push({ day, box });
    }
  }

  let best: DayColumnHeader[] = [];
  for (const header of headers) {
    const band = new Map<string, DayColumnHeader>();
    for (const other of headers) {
      if (
        Math.abs(rectCenter(other.box).dy - rectCenter(header.box).dy) <=
        Math.max(other.box.height, header.box.height) * 1.5
      ) {
        if (!band.has(other.day)) {
          band.set(other.day, other);
        }
      }
    }
    const candidate = Array.from(band.values()).sort(
      (a, b) => rectCenter(a.box).dx - rectCenter(b.box).dx,
    );
    if (candidate.length < 2) continue;

    const spacings: number[] = [];
    for (let i = 1; i < candidate.length; i++) {
      spacings.push(rectCenter(candidate[i].box).dx - rectCenter(candidate[i - 1].box).dx);
    }
    const spacing = median(spacings);
    if (spacing < median(candidate.map((h) => h.box.height)) * 2) continue;
    if (
      candidate.length > best.length ||
      (candidate.length === best.length && candidate[0].box.top < best[0].box.top)
    ) {
      best = candidate;
    }
  }

  return best;
}
