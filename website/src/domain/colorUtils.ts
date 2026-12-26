export const EVENT_PALETTE: readonly number[] = [
  0xffff5a36, // Coral
  0xffffc800, // Yellow
  0xff00c9a7, // Teal
  0xfff46090, // Pink
  0xff5c88da, // Blue
  0xffa855f7, // Purple
  0xffe05252, // Red
];

export const EVENT_PALETTE_SOFT: readonly string[] = [
  '#FFEBE6',
  '#FFF7D6',
  '#E0FAF4',
  '#FDE8F0',
  '#E8EEFA',
  '#F3E8FF',
  '#FDE8E8',
];

export const CATEGORY_COLOR_INDEX: Record<string, number> = {
  class: 0,
  lecture: 0,
  lab: 1,
  laboratory: 1,
  tutorial: 3,
  seminar: 4,
  workshop: 5,
  meeting: 6,
  shift: 2,
  event: 3,
};

export function argbIntToHex(argb: number): string {
  const rgb = argb & 0xffffff;
  return `#${rgb.toString(16).padStart(6, '0').toUpperCase()}`;
}

export function hexToArgbInt(hex: string): number {
  const clean = hex.replace('#', '').trim();
  const rgb = Number.parseInt(clean.slice(-6), 16);
  if (!Number.isFinite(rgb)) {
    return EVENT_PALETTE[0];
  }
  return ((0xff << 24) | rgb) >>> 0;
}

export function colorForCategory(category: string | null | undefined, fallbackIndex = 0): number {
  if (category) {
    const key = category.trim().toLowerCase();
    if (key in CATEGORY_COLOR_INDEX) {
      return EVENT_PALETTE[CATEGORY_COLOR_INDEX[key]];
    }
  }
  return EVENT_PALETTE[Math.abs(fallbackIndex) % EVENT_PALETTE.length];
}

export function softFillForArgb(argb: number): string {
  const idx = EVENT_PALETTE.indexOf(argb >>> 0);
  if (idx >= 0) {
    return EVENT_PALETTE_SOFT[idx];
  }
  return argbIntToHex(argb);
}
