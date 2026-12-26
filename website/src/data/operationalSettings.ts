import type { GpaScaleType, OperationalSettings } from '../types/models';
import { db } from './db';

export const DEFAULT_OPERATIONAL_SETTINGS: OperationalSettings = {
  class_reminders_enabled: false,
  reminder_lead_minutes: 15,
  daily_digest_enabled: false,
  auto_mute_enabled: false,
  gpa_scale_type: 'philippine',
  has_completed_onboarding: true,
};

const VALID_LEADS = new Set([5, 10, 15, 30, 60]);
const VALID_SCALES = new Set<GpaScaleType>(['philippine', 'us', 'percentage']);

function readBool(key: string, fallback: boolean): boolean {
  try {
    const raw = localStorage.getItem(key);
    if (raw === 'true') return true;
    if (raw === 'false') return false;
  } catch {
    // Ignore restricted storage contexts.
  }
  return fallback;
}

export function readOperationalSettings(): OperationalSettings {
  let lead = DEFAULT_OPERATIONAL_SETTINGS.reminder_lead_minutes;
  let scale = DEFAULT_OPERATIONAL_SETTINGS.gpa_scale_type;
  try {
    const rawLead = Number.parseInt(localStorage.getItem('reminder_lead_minutes') ?? '', 10);
    if (VALID_LEADS.has(rawLead)) {
      lead = rawLead as OperationalSettings['reminder_lead_minutes'];
    }
    const rawScale = localStorage.getItem('gpa_scale_type') as GpaScaleType | null;
    if (rawScale && VALID_SCALES.has(rawScale)) {
      scale = rawScale;
    }
  } catch {
    // Use defaults when storage is inaccessible.
  }

  return {
    class_reminders_enabled: readBool(
      'class_reminders_enabled',
      DEFAULT_OPERATIONAL_SETTINGS.class_reminders_enabled,
    ),
    reminder_lead_minutes: lead,
    daily_digest_enabled: readBool(
      'daily_digest_enabled',
      DEFAULT_OPERATIONAL_SETTINGS.daily_digest_enabled,
    ),
    auto_mute_enabled: readBool(
      'auto_mute_enabled',
      DEFAULT_OPERATIONAL_SETTINGS.auto_mute_enabled,
    ),
    gpa_scale_type: scale,
    has_completed_onboarding: readBool(
      'has_completed_onboarding',
      DEFAULT_OPERATIONAL_SETTINGS.has_completed_onboarding,
    ),
  };
}

export function writeOperationalSettings(partial: Partial<OperationalSettings>): OperationalSettings {
  const current = readOperationalSettings();
  const next = { ...current, ...partial };
  try {
    localStorage.setItem('class_reminders_enabled', String(next.class_reminders_enabled));
    localStorage.setItem('reminder_lead_minutes', String(next.reminder_lead_minutes));
    localStorage.setItem('daily_digest_enabled', String(next.daily_digest_enabled));
    localStorage.setItem('auto_mute_enabled', String(next.auto_mute_enabled));
    localStorage.setItem('gpa_scale_type', next.gpa_scale_type);
    localStorage.setItem('has_completed_onboarding', String(next.has_completed_onboarding));
  } catch {
    // Ignore restricted storage contexts.
  }
  if (typeof window !== 'undefined') {
    window.dispatchEvent(new CustomEvent('isked:settings-changed', { detail: next }));
  }
  return next;
}

export async function setGpaScaleSafely(scale: GpaScaleType): Promise<OperationalSettings> {
  const existingCount = await db.grades.count();
  const current = readOperationalSettings();
  if (existingCount > 0 && current.gpa_scale_type !== scale) {
    throw new Error(
      'Grading scale cannot be changed while grades exist. Remove existing grades first.',
    );
  }
  return writeOperationalSettings({ gpa_scale_type: scale });
}
