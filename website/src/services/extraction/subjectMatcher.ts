import type { ExtractedEvent } from './types';

const ABBREVIATIONS: Record<string, string> = {
  prog: 'programming',
  dev: 'development',
  app: 'application',
  apps: 'application',
  engg: 'engineering',
  intro: 'introduction',
};

const NUMERALS: Record<string, string> = {
  i: '1',
  ii: '2',
  iii: '3',
  iv: '4',
  v: '5',
  vi: '6',
  vii: '7',
  viii: '8',
  ix: '9',
  x: '10',
};

export function labelKey(title: string): string {
  const tokens = title
    .toLowerCase()
    .replaceAll('&', ' and ')
    .replace(/[\s._,:;/\\(){}[\]\u2013\u2014-]+/g, ' ')
    .trim()
    .split(/\s+/)
    .filter(Boolean);

  for (let i = 0; i < tokens.length; i++) {
    tokens[i] = ABBREVIATIONS[tokens[i]] ?? tokens[i];
  }
  if (tokens.length > 1) {
    tokens[tokens.length - 1] = NUMERALS[tokens[tokens.length - 1]] ?? tokens[tokens.length - 1];
  }
  return tokens.join(' ');
}

function hasLabel(title: string | null | undefined): title is string {
  if (!title) return false;
  const clean = title.trim().toLowerCase();
  return (
    clean.length > 0 &&
    clean !== 'class' &&
    clean !== 'subject' &&
    clean !== 'unknown title' &&
    clean !== 'untitled'
  );
}

function numbersSignature(key: string): string {
  return (key.match(/\d+/g) ?? []).join(',');
}

function courseCodeSignature(key: string): string {
  const match = /^([a-z]{2,8})\s*(\d{1,4}[a-z]?)\b/.exec(key);
  return match ? `${match[1]}${match[2]}` : '';
}

function sessionTypeSignature(key: string): string {
  const map: Record<string, string> = {
    lab: 'lab',
    laboratory: 'lab',
    lec: 'lecture',
    lecture: 'lecture',
    tut: 'tutorial',
    tutorial: 'tutorial',
  };
  const found = new Set<string>();
  for (const token of key.split(' ')) {
    if (token in map) found.add(map[token]);
  }
  return Array.from(found).join(',');
}

function similarity(a: string, b: string): number {
  if (a === b) return 1;
  if (
    !a ||
    !b ||
    numbersSignature(a) !== numbersSignature(b) ||
    courseCodeSignature(a) !== courseCodeSignature(b) ||
    sessionTypeSignature(a) !== sessionTypeSignature(b)
  ) {
    return 0;
  }

  const left = a.replaceAll(' ', '');
  const right = b.replaceAll(' ', '');
  if (left.length > 160 || right.length > 160) return 0;
  if (left.length < 10 || right.length < 10) return 0;
  if (Math.abs(left.length - right.length) > Math.max(left.length, right.length) * 0.15) {
    return 0;
  }

  let previous = Array.from({ length: right.length + 1 }, (_, i) => i);
  for (let i = 1; i <= left.length; i++) {
    const current = new Array<number>(right.length + 1).fill(0);
    current[0] = i;
    for (let j = 1; j <= right.length; j++) {
      current[j] = Math.min(
        Math.min(current[j - 1] + 1, previous[j] + 1),
        previous[j - 1] + (left[i - 1] === right[j - 1] ? 0 : 1),
      );
    }
    previous = current;
  }
  return 1 - previous[previous.length - 1] / Math.max(left.length, right.length);
}

export function similarColor(a: number | null | undefined, b: number | null | undefined): boolean {
  if (a == null || b == null) return false;
  let distance = 0;
  for (const shift of [16, 8, 0]) {
    const diff = ((a >> shift) & 255) - ((b >> shift) & 255);
    distance += diff * diff;
  }
  return distance <= 30 * 30;
}

function isInformativeColor(event: ExtractedEvent, events: ExtractedEvent[]): boolean {
  if (event.sourceColor == null || !hasLabel(event.title)) return false;
  const key = labelKey(event.title);
  return !events.some(
    (other) =>
      hasLabel(other.title) &&
      similarColor(event.sourceColor, other.sourceColor) &&
      similarity(key, labelKey(other.title)) < 0.8,
  );
}

export function matchSubjects(events: ExtractedEvent[], warnings: string[]): void {
  const labeled = events.filter((e) => hasLabel(e.title));
  const informative = new Map<ExtractedEvent, boolean>(
    labeled.map((e) => [e, isInformativeColor(e, labeled)]),
  );

  const exact = new Map<string, ExtractedEvent[]>();
  for (const event of labeled) {
    const key = labelKey(event.title!);
    const list = exact.get(key) ?? [];
    list.push(event);
    exact.set(key, list);
  }

  const groups: ExtractedEvent[][] = [];
  for (const bucket of exact.values()) {
    const matches = groups.filter((group) =>
      bucket.every((event) =>
        group.every((other) => {
          const sim = similarity(labelKey(event.title!), labelKey(other.title!));
          const colorSupports =
            informative.get(event) === true &&
            informative.get(other) === true &&
            similarColor(event.sourceColor, other.sourceColor);
          return sim >= (colorSupports ? 0.86 : 0.94);
        }),
      ),
    );
    if (matches.length === 1) {
      matches[0].push(...bucket);
    } else {
      groups.push([...bucket]);
    }
  }

  for (const group of groups) {
    const counts = new Map<string, number>();
    for (const e of group) {
      counts.set(e.title!, (counts.get(e.title!) ?? 0) + 1);
    }
    const labels = Array.from(counts.keys()).sort((a, b) => {
      const freq = (counts.get(b) ?? 0) - (counts.get(a) ?? 0);
      return freq !== 0 ? freq : b.length - a.length;
    });
    const canonical = labels[0];
    const canonicalKey = labelKey(canonical);
    const reliableColor = group.find(
      (e) => informative.get(e) === true && e.sourceColor != null,
    )?.sourceColor;

    for (const event of group) {
      const original = event.title!;
      if (labelKey(original) !== canonicalKey) {
        event.originalTitle ??= original;
        event.fieldConfidence.matchedLabel = 0;
        warnings.push(`Matched "${original}" to "${canonical}". Check the subject label.`);
      }
      event.title = canonical;
      if (event.color == null && reliableColor != null) {
        event.color = reliableColor;
      }
    }
  }
}
