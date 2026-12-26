import { useEffect, useRef } from 'react';
import { useLiveQuery } from 'dexie-react-hooks';
import { db } from '../data/db';
import { useOperationalSettings } from '../data/useOperationalSettings';
import {
  formatLocalDateKey,
  formatTimeDisplay,
  isoDayOfWeek,
  timeStringToMinutes,
} from '../domain/timeUtils';
import { resolveShiftForDate } from '../domain/shiftPatternEngine';

export type BrowserNotifPermission = 'granted' | 'denied' | 'default' | 'unsupported';

export const FIRED_REMINDERS_STORAGE_KEY = 'isked_fired_reminders';
const SW_READY_TIMEOUT_MS = 400;

interface StoredFiredReminders {
  date: string;
  keys: string[];
}

export function loadFiredReminderKeys(todayYmd: string): Set<string> {
  if (typeof window === 'undefined') return new Set();
  try {
    const raw = window.localStorage.getItem(FIRED_REMINDERS_STORAGE_KEY);
    if (!raw) return new Set();
    const parsed = JSON.parse(raw) as Partial<StoredFiredReminders> | null;
    if (!parsed || parsed.date !== todayYmd || !Array.isArray(parsed.keys)) {
      // Prune stale dates from previous days.
      window.localStorage.removeItem(FIRED_REMINDERS_STORAGE_KEY);
      return new Set();
    }
    return new Set(parsed.keys.filter((k): k is string => typeof k === 'string'));
  } catch {
    return new Set();
  }
}

export function saveFiredReminderKey(
  todayYmd: string,
  key: string,
  existingKeys?: Set<string>,
): Set<string> {
  const next = existingKeys ? new Set(existingKeys) : loadFiredReminderKeys(todayYmd);
  next.add(key);
  if (typeof window !== 'undefined') {
    try {
      const payload: StoredFiredReminders = {
        date: todayYmd,
        keys: Array.from(next),
      };
      window.localStorage.setItem(FIRED_REMINDERS_STORAGE_KEY, JSON.stringify(payload));
    } catch {
      // Ignore storage quota or restricted context errors.
    }
  }
  return next;
}

export function getNotificationPermission(): BrowserNotifPermission {
  if (typeof window === 'undefined' || !('Notification' in window)) {
    return 'unsupported';
  }
  return window.Notification.permission;
}

export async function requestNotificationPermission(): Promise<BrowserNotifPermission> {
  if (typeof window === 'undefined' || !('Notification' in window)) {
    return 'unsupported';
  }
  if (window.Notification.permission === 'granted') return 'granted';
  try {
    return await window.Notification.requestPermission();
  } catch {
    return window.Notification.permission;
  }
}

async function getServiceWorkerRegistration(): Promise<ServiceWorkerRegistration | undefined> {
  if (typeof navigator === 'undefined' || !('serviceWorker' in navigator)) {
    return undefined;
  }
  const readyPromise = navigator.serviceWorker?.ready;
  if (!readyPromise) return undefined;
  return Promise.race([
    readyPromise,
    new Promise<undefined>((resolve) => {
      setTimeout(() => resolve(undefined), SW_READY_TIMEOUT_MS);
    }),
  ]);
}

export async function fireBrowserNotification(title: string, body: string): Promise<boolean> {
  if (typeof window === 'undefined' || !('Notification' in window)) return false;
  if (window.Notification.permission !== 'granted') return false;

  const options: NotificationOptions = {
    body,
    icon: '/icons/Icon-192.png',
  };

  try {
    const registration = await getServiceWorkerRegistration();
    if (registration && typeof registration.showNotification === 'function') {
      await registration.showNotification(title, options);
      return true;
    }
  } catch {
    // Fall back to the in-page Notification constructor when SW showNotification fails.
  }

  try {
    new window.Notification(title, options);
    return true;
  } catch {
    return false;
  }
}

export async function sendTestNotification(): Promise<boolean> {
  return fireBrowserNotification(
    'iSked Reminder Test',
    'In-tab browser alerts are working while iSked stays open.',
  );
}

export function sendTimerFinishedNotification(title: string, body: string): void {
  void fireBrowserNotification(title, body);
}

export function BrowserReminderRunner() {
  const settings = useOperationalSettings();
  const prefs = useLiveQuery(() => db.userPreferences.get(1), []);
  const schedules = useLiveQuery(() => db.schedules.toArray(), []);
  const entries = useLiveQuery(() => db.scheduleEntries.toArray(), []);
  const shifts = useLiveQuery(() => db.shiftPatterns.toArray(), []);
  const firedDateRef = useRef<string>('');
  const firedKeysRef = useRef<Set<string>>(new Set());

  useEffect(() => {
    if (!settings.class_reminders_enabled) return;
    if (getNotificationPermission() !== 'granted') return;

    const use24h = prefs?.timeFormat === '24h';

    const checkUpcoming = () => {
      const now = new Date();
      const todayYmd = formatLocalDateKey(now);
      if (firedDateRef.current !== todayYmd) {
        firedDateRef.current = todayYmd;
        firedKeysRef.current = loadFiredReminderKeys(todayYmd);
      }

      const todayDow = isoDayOfWeek(now);
      const nowMin = now.getHours() * 60 + now.getMinutes();
      const lead = settings.reminder_lead_minutes;

      const activeIds = new Set(
        (schedules ?? []).filter((s) => s.isActive).map((s) => s.id),
      );
      for (const ev of entries ?? []) {
        if (!activeIds.has(ev.scheduleId) || ev.dayOfWeek !== todayDow) continue;
        const startMin = timeStringToMinutes(ev.startTime);
        const diff = startMin - nowMin;
        if (diff >= 0 && diff <= lead) {
          const key = `class_${ev.id}_${todayYmd}_${lead}`;
          if (!firedKeysRef.current.has(key)) {
            firedKeysRef.current = saveFiredReminderKey(todayYmd, key, firedKeysRef.current);
            const displayTime = formatTimeDisplay(ev.startTime, use24h);
            void fireBrowserNotification(
              `Upcoming Class: ${ev.title}`,
              diff === 0 ? 'Starting now.' : `Starts in ${diff} min (${displayTime}).`,
            );
          }
        }
      }

      for (const sp of (shifts ?? []).filter((s) => s.isActive)) {
        const resolved = resolveShiftForDate(sp, todayYmd);
        if (!resolved || resolved.shift.isOff) continue;
        const startMin = timeStringToMinutes(resolved.shift.startTime);
        const diff = startMin - nowMin;
        if (diff >= 0 && diff <= lead) {
          const key = `shift_${sp.id}_${todayYmd}_${lead}`;
          if (!firedKeysRef.current.has(key)) {
            firedKeysRef.current = saveFiredReminderKey(todayYmd, key, firedKeysRef.current);
            const displayTime = formatTimeDisplay(resolved.shift.startTime, use24h);
            void fireBrowserNotification(
              `Upcoming Shift: ${resolved.shift.label}`,
              diff === 0
                ? 'Shift starts now.'
                : `Starts in ${diff} min (${displayTime}).`,
            );
          }
        }
      }
    };

    checkUpcoming();
    const id = window.setInterval(checkUpcoming, 30_000);
    return () => window.clearInterval(id);
  }, [
    settings.class_reminders_enabled,
    settings.reminder_lead_minutes,
    prefs?.timeFormat,
    schedules,
    entries,
    shifts,
  ]);

  return null;
}
