import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import {
  FIRED_REMINDERS_STORAGE_KEY,
  fireBrowserNotification,
  loadFiredReminderKeys,
  saveFiredReminderKey,
  sendTestNotification,
  sendTimerFinishedNotification,
} from '../browserReminderService';

describe('browserReminderService', () => {
  const originalNotification = window.Notification;
  const originalServiceWorker = navigator.serviceWorker;

  beforeEach(() => {
    window.localStorage.clear();
  });

  afterEach(() => {
    vi.restoreAllMocks();
    Object.defineProperty(window, 'Notification', {
      configurable: true,
      writable: true,
      value: originalNotification,
    });
    Object.defineProperty(navigator, 'serviceWorker', {
      configurable: true,
      writable: true,
      value: originalServiceWorker,
    });
  });

  it('uses serviceWorker.ready.showNotification when permission is granted and SW is ready', async () => {
    const showNotification = vi.fn().mockResolvedValue(undefined);
    const notificationCtor = vi.fn();
    Object.assign(notificationCtor, { permission: 'granted' as NotificationPermission });

    Object.defineProperty(window, 'Notification', {
      configurable: true,
      writable: true,
      value: notificationCtor,
    });
    Object.defineProperty(navigator, 'serviceWorker', {
      configurable: true,
      writable: true,
      value: {
        ready: Promise.resolve({ showNotification }),
      },
    });

    const result = await fireBrowserNotification('Class Soon', 'Starts in 10 min (9:00 AM).');

    expect(result).toBe(true);
    expect(showNotification).toHaveBeenCalledWith('Class Soon', {
      body: 'Starts in 10 min (9:00 AM).',
      icon: '/icons/Icon-192.png',
    });
    expect(notificationCtor).not.toHaveBeenCalled();
  });

  it('falls back to window.Notification when serviceWorker.showNotification fails', async () => {
    const showNotification = vi.fn().mockRejectedValue(new Error('SW failed'));
    const notificationCtor = vi.fn();
    Object.assign(notificationCtor, { permission: 'granted' as NotificationPermission });

    Object.defineProperty(window, 'Notification', {
      configurable: true,
      writable: true,
      value: notificationCtor,
    });
    Object.defineProperty(navigator, 'serviceWorker', {
      configurable: true,
      writable: true,
      value: {
        ready: Promise.resolve({ showNotification }),
      },
    });

    const result = await sendTestNotification();

    expect(result).toBe(true);
    expect(showNotification).toHaveBeenCalledTimes(1);
    expect(notificationCtor).toHaveBeenCalledWith('iSked Reminder Test', {
      body: 'In-tab browser alerts are working while iSked stays open.',
      icon: '/icons/Icon-192.png',
    });
  });

  it('falls back to window.Notification when serviceWorker is unavailable', async () => {
    const notificationCtor = vi.fn();
    Object.assign(notificationCtor, { permission: 'granted' as NotificationPermission });

    Object.defineProperty(window, 'Notification', {
      configurable: true,
      writable: true,
      value: notificationCtor,
    });
    Object.defineProperty(navigator, 'serviceWorker', {
      configurable: true,
      writable: true,
      value: undefined,
    });

    sendTimerFinishedNotification('Focus Complete', 'Time for a break.');
    await Promise.resolve();

    expect(notificationCtor).toHaveBeenCalledWith('Focus Complete', {
      body: 'Time for a break.',
      icon: '/icons/Icon-192.png',
    });
  });

  it('returns false when notification permission is not granted', async () => {
    const notificationCtor = vi.fn();
    Object.assign(notificationCtor, { permission: 'denied' as NotificationPermission });
    Object.defineProperty(window, 'Notification', {
      configurable: true,
      writable: true,
      value: notificationCtor,
    });

    const result = await fireBrowserNotification('Test', 'Body');
    expect(result).toBe(false);
    expect(notificationCtor).not.toHaveBeenCalled();
  });

  it('persists fired reminder keys scoped to todayYmd and prunes older dates', () => {
    window.localStorage.setItem(
      FIRED_REMINDERS_STORAGE_KEY,
      JSON.stringify({ date: '2026-12-25', keys: ['class_old_2026-12-25_15'] }),
    );

    const loadedOnNewDay = loadFiredReminderKeys('2026-12-26');
    expect(loadedOnNewDay.size).toBe(0);
    expect(window.localStorage.getItem(FIRED_REMINDERS_STORAGE_KEY)).toBeNull();

    const updated = saveFiredReminderKey('2026-12-26', 'class_1_2026-12-26_15', loadedOnNewDay);
    expect(updated.has('class_1_2026-12-26_15')).toBe(true);

    const reloadedSameDay = loadFiredReminderKeys('2026-12-26');
    expect(reloadedSameDay.has('class_1_2026-12-26_15')).toBe(true);
  });
});
