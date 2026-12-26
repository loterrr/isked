import {
  formatCountdown,
  formatTimeDisplay,
  formatTimeRange,
  isoDayOfWeek,
  formatLocalDateKey,
  timeStringToMinutes,
} from '../timeUtils';
import { argbIntToHex, hexToArgbInt } from '../colorUtils';

describe('timeUtils & colorUtils', () => {
  it('maps Sunday to ISO weekday 7 and Monday to 1', () => {
    expect(isoDayOfWeek(new Date(2026, 8, 13))).toBe(7); // Sun Sep 13 2026
    expect(isoDayOfWeek(new Date(2026, 8, 14))).toBe(1); // Mon Sep 14 2026
  });

  it('formats 12h and 24h ranges matching mobile app behavior', () => {
    expect(formatTimeDisplay('08:05', false)).toBe('8:05 AM');
    expect(formatTimeDisplay('14:30', true)).toBe('14:30');
    expect(formatTimeRange('08:00', '09:30', false)).toBe('8:00 – 9:30 AM');
    expect(formatTimeRange('11:00', '13:00', false)).toBe('11:00 AM – 1:00 PM');
  });

  it('formats countdown strings cleanly', () => {
    expect(formatCountdown(-1000)).toBe('0m');
    expect(formatCountdown((1 * 3600 + 12 * 60) * 1000)).toBe('1h 12m');
    expect(formatCountdown((5 * 60 + 18) * 1000)).toBe('5m 18s');
    expect(formatCountdown(42 * 1000)).toBe('42s');
  });

  it('formats local date keys and round-trips ARGB colors', () => {
    expect(formatLocalDateKey(new Date(2026, 8, 5))).toBe('2026-09-05');
    expect(timeStringToMinutes('14:30')).toBe(870);
    expect(argbIntToHex(0xffff5a36)).toBe('#FF5A36');
    expect(hexToArgbInt('#FF5A36')).toBe(0xffff5a36);
  });
});
