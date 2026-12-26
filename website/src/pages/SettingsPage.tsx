import { useState } from 'react';
import { useLiveQuery } from 'dexie-react-hooks';
import {
  Bell,
  Database,
  Download,
  RotateCcw,
  Upload,
  Volume2,
} from 'lucide-react';
import { db } from '../data/db';
import { resetAllLocalData, updatePreferences } from '../data/repositories';
import { setGpaScaleSafely, writeOperationalSettings } from '../data/operationalSettings';
import { useOperationalSettings } from '../data/useOperationalSettings';
import { useStudyTimer } from '../state/StudyTimerContext';
import { useToast } from '../state/ToastContext';
import { previewChime } from '../services/audioChimeService';
import {
  getNotificationPermission,
  requestNotificationPermission,
  sendTestNotification,
} from '../services/browserReminderService';
import type { GpaScaleType, OperationalSettings } from '../types/models';
import { NeoCard } from '../components/neo/NeoCard';
import { NeoBadge } from '../components/neo/NeoBadge';
import { NeoButton } from '../components/neo/NeoButton';
import { NeoToggle } from '../components/neo/NeoToggle';
import { NeoModal } from '../components/neo/NeoModal';
import { ExportBackupDialog } from '../components/settings/ExportBackupDialog';
import { RestoreBackupDialog } from '../components/settings/RestoreBackupDialog';

export function SettingsPage() {
  const { showToast } = useToast();
  const { state: timerState, resetForDataWipe } = useStudyTimer();
  const settings = useOperationalSettings();
  const prefs = useLiveQuery(() => db.userPreferences.get(1), []);

  const [perm, setPerm] = useState(() => getNotificationPermission());
  const [exportOpen, setExportOpen] = useState(false);
  const [restoreOpen, setRestoreOpen] = useState(false);
  const [resetOpen, setResetOpen] = useState(false);

  const use24h = prefs?.timeFormat === '24h';
  const weekStartsMonday = prefs?.weekStartsMonday ?? true;
  const defaultView = prefs?.defaultScheduleView ?? 'week';

  const handleScaleChange = async (nextScale: GpaScaleType) => {
    try {
      await setGpaScaleSafely(nextScale);
      showToast('Grading scale updated.', 'success');
    } catch (err) {
      showToast(err instanceof Error ? err.message : 'Scale change blocked.', 'error');
    }
  };

  const handleToggleReminders = async (enabled: boolean) => {
    if (enabled) {
      const nextPerm = await requestNotificationPermission();
      setPerm(nextPerm);
      if (nextPerm !== 'granted') {
        showToast(
          'Browser notifications are blocked or unsupported. Check browser site permissions.',
          'error',
        );
        return;
      }
    }
    writeOperationalSettings({ class_reminders_enabled: enabled });
  };

  const handleResetAll = async () => {
    if (timerState.isSavingSession) {
      showToast('Wait for the study session save to finish before resetting.', 'error');
      return;
    }
    resetForDataWipe();
    await resetAllLocalData();
    setResetOpen(false);
    showToast('All local browser data has been reset.');
  };

  const permissionBadge =
    perm === 'granted'
      ? { label: 'Allowed', tone: 'teal' as const }
      : perm === 'denied'
        ? { label: 'Blocked', tone: 'danger' as const }
        : perm === 'default'
          ? { label: 'Not turned on yet', tone: 'neutral' as const }
          : { label: 'Not supported', tone: 'neutral' as const };

  return (
    <div className="space-y-6 max-w-4xl">
      <header>
        <h1 className="text-2xl sm:text-3xl font-bold font-display">Settings</h1>
        <p className="text-xs sm:text-sm text-[var(--text-muted)]">
          Display, reminders, backups, and app data
        </p>
      </header>

      {/* Display & Grades */}
      <NeoCard padding="lg" className="space-y-4">
        <h2 className="font-display text-lg font-bold">Display & Grades</h2>

        <NeoToggle
          id="pref-24h"
          label="24-hour clock"
          checked={use24h}
          onChange={(checked) => {
            void updatePreferences({ timeFormat: checked ? '24h' : '12h' });
          }}
        />

        <NeoToggle
          id="pref-week-monday"
          label="Start week on Monday"
          checked={weekStartsMonday}
          onChange={(checked) => {
            void updatePreferences({ weekStartsMonday: checked });
          }}
        />

        <div className="flex flex-wrap items-center justify-between gap-3 py-1">
          <span className="text-sm font-semibold">Default Schedule View</span>
          <div className="flex gap-2">
            {(['week', 'day'] as const).map((v) => (
              <button
                key={v}
                type="button"
                aria-pressed={defaultView === v}
                onClick={() => void updatePreferences({ defaultScheduleView: v })}
                className={`rounded-xl border-2 border-[var(--outline)] px-3 py-1 text-xs font-display font-bold uppercase cursor-pointer ${
                  defaultView === v ? 'bg-[var(--yellow)] text-[#1E293B]' : 'bg-[var(--bg-subtle)]'
                }`}
              >
                {v}
              </button>
            ))}
          </div>
        </div>

        <div className="flex flex-wrap items-center justify-between gap-3 py-1 border-t border-[var(--border-soft)] pt-3">
          <div>
            <span className="block text-sm font-semibold">Grading Scale</span>
            <p className="text-xs text-[var(--text-muted)]">
              Locked while grades are recorded to protect averages.
            </p>
          </div>
          <div className="flex flex-wrap gap-1.5">
            {(
              [
                { id: 'philippine', label: '1.0–5.0' },
                { id: 'us', label: 'US 4.0' },
                { id: 'percentage', label: '100%' },
              ] as const
            ).map((s) => (
              <button
                key={s.id}
                type="button"
                aria-pressed={settings.gpa_scale_type === s.id}
                onClick={() => void handleScaleChange(s.id)}
                className={`rounded-xl border-2 border-[var(--outline)] px-3 py-1 text-xs font-display font-bold cursor-pointer ${
                  settings.gpa_scale_type === s.id
                    ? 'bg-[var(--purple-cta)] text-white'
                    : 'bg-[var(--bg-subtle)]'
                }`}
              >
                {s.label}
              </button>
            ))}
          </div>
        </div>
      </NeoCard>

      {/* Reminders & Sound */}
      <NeoCard padding="lg" className="space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div className="flex items-center gap-2">
            <Bell className="h-5 w-5 text-[var(--coral)]" aria-hidden="true" />
            <h2 className="font-display text-lg font-bold">Reminders & Sound</h2>
          </div>
          <NeoBadge tone={permissionBadge.tone}>{permissionBadge.label}</NeoBadge>
        </div>

        <p className="text-xs text-[var(--text-muted)]">
          Get alerts before classes or shifts start while iSked is open.
        </p>

        <NeoToggle
          id="pref-reminders"
          label="Class & shift reminders"
          checked={settings.class_reminders_enabled}
          onChange={(checked) => void handleToggleReminders(checked)}
        />

        {settings.class_reminders_enabled && (
          <div className="flex flex-wrap items-center justify-between gap-3">
            <label htmlFor="lead-minutes" className="text-sm font-semibold">
              Remind me before start
            </label>
            <select
              id="lead-minutes"
              value={settings.reminder_lead_minutes}
              onChange={(e) =>
                writeOperationalSettings({
                  reminder_lead_minutes: Number(e.target.value) as OperationalSettings['reminder_lead_minutes'],
                })
              }
              className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-1.5 text-xs font-bold"
            >
              {[5, 10, 15, 30, 60].map((m) => (
                <option key={m} value={m}>
                  {m} minutes before
                </option>
              ))}
            </select>
          </div>
        )}

        <div className="flex flex-wrap gap-2 pt-1">
          <NeoButton
            size="sm"
            variant="secondary"
            onClick={async () => {
              const sent = await sendTestNotification();
              showToast(
                sent
                  ? 'Test notification sent!'
                  : 'Grant notification permission first to preview desktop alerts.',
                sent ? 'success' : 'info',
              );
            }}
          >
            <Bell className="h-3.5 w-3.5" aria-hidden="true" /> Test Notification
          </NeoButton>
          <NeoButton size="sm" variant="secondary" onClick={previewChime}>
            <Volume2 className="h-3.5 w-3.5" aria-hidden="true" /> Test Alert Sound
          </NeoButton>
        </div>
      </NeoCard>

      {/* Backup & Transfer */}
      <NeoCard padding="lg" className="space-y-4">
        <div className="space-y-1">
          <div className="flex items-center gap-2">
            <Database className="h-5 w-5 text-[var(--teal)]" aria-hidden="true" />
            <h2 className="font-display text-lg font-bold">Backup & Transfer</h2>
          </div>
          <p className="text-xs text-[var(--text-muted)]">
            Save a password-protected copy of your schedules to move to another phone or computer.
          </p>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
          <NeoButton variant="primary" fullWidth onClick={() => setExportOpen(true)}>
            <Download className="h-4 w-4" aria-hidden="true" /> Save Backup File
          </NeoButton>
          <NeoButton variant="yellow" fullWidth onClick={() => setRestoreOpen(true)}>
            <Upload className="h-4 w-4" aria-hidden="true" /> Restore from Backup
          </NeoButton>
        </div>
      </NeoCard>

      {/* Reset App */}
      <NeoCard padding="lg" tone="danger" className="space-y-3">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div className="space-y-1">
            <h2 className="font-display text-lg font-bold text-[var(--danger)]">Reset App</h2>
            <p className="text-xs text-[var(--text-muted)]">
              Erase everything saved on this device and start fresh.
            </p>
          </div>
          <NeoButton variant="danger" size="sm" onClick={() => setResetOpen(true)}>
            <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" /> Erase All Data
          </NeoButton>
        </div>
      </NeoCard>

      <ExportBackupDialog open={exportOpen} onClose={() => setExportOpen(false)} />
      <RestoreBackupDialog open={restoreOpen} onClose={() => setRestoreOpen(false)} />

      <NeoModal open={resetOpen} title="Erase all data?" onClose={() => setResetOpen(false)}>
        <div className="space-y-4">
          <p className="text-sm text-[var(--text-muted)]">
            This permanently deletes every schedule, class, shift pattern, attendance log, grade,
            task, and study session stored in this browser.
          </p>
          <div className="flex justify-end gap-2">
            <NeoButton variant="danger" onClick={handleResetAll}>
              Erase Everything
            </NeoButton>
            <NeoButton variant="secondary" autoFocus onClick={() => setResetOpen(false)}>
              Cancel
            </NeoButton>
          </div>
        </div>
      </NeoModal>
    </div>
  );
}
