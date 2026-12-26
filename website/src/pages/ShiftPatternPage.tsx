import { useEffect, useMemo, useRef, useState } from 'react';
import { useLiveQuery } from 'dexie-react-hooks';
import { Download, Plus, Save, Trash2 } from 'lucide-react';
import { db } from '../data/db';
import {
  deleteShiftPattern,
  logShiftAttendance,
  newId,
  setShiftDayOverride,
  toggleShiftPatternActive,
  upsertShiftPattern,
} from '../data/repositories';
import {
  SHIFT_PATTERN_PRESETS,
  calendarDayDiff,
  formatFixedWeekdayRulesLabel,
  formatReadableDateRange,
  generateMonthGrids,
  getEffectiveWeekdayRules,
  validateShiftPattern,
} from '../domain/shiftPatternEngine';
import type { AttendanceStatus, ShiftPatternSchedule, ShiftTypeDef } from '../types/models';
import { useToast } from '../state/ToastContext';
import { NeoCard } from '../components/neo/NeoCard';
import { NeoBadge } from '../components/neo/NeoBadge';
import { NeoButton } from '../components/neo/NeoButton';
import { NeoInput } from '../components/neo/NeoInput';
import { NeoToggle } from '../components/neo/NeoToggle';
import { NeoModal } from '../components/neo/NeoModal';
import { ShiftLegendEditor } from '../components/shift/ShiftLegendEditor';
import { ShiftPatternStripEditor } from '../components/shift/ShiftPatternStripEditor';
import { ShiftMonthCalendarGrid } from '../components/shift/ShiftMonthCalendarGrid';
import { ShiftDayOverrideModal } from '../components/shift/ShiftDayOverrideModal';
import { ExportShiftPosterModal } from '../components/shift/ExportShiftPosterModal';

const WEEKDAYS_MON_FIRST = [
  { iso: 1, short: 'Mon', full: 'Monday' },
  { iso: 2, short: 'Tue', full: 'Tuesday' },
  { iso: 3, short: 'Wed', full: 'Wednesday' },
  { iso: 4, short: 'Thu', full: 'Thursday' },
  { iso: 5, short: 'Fri', full: 'Friday' },
  { iso: 6, short: 'Sat', full: 'Saturday' },
  { iso: 7, short: 'Sun', full: 'Sunday' },
] as const;

function createInitialDraft(): ShiftPatternSchedule {
  const preset = SHIFT_PATTERN_PRESETS.eightDayRotation;
  const now = new Date().toISOString();
  return {
    id: newId(),
    title: 'Shift Schedule',
    startDate: '2026-09-13',
    endDate: '2027-02-25',
    weekStartsSunday: preset.weekStartsSunday,
    legend: preset.legend.map((l) => ({ ...l })),
    pattern: [...preset.pattern],
    fixedOffDays: [],
    fixedWeekdayShifts: {},
    overrides: {},
    isActive: true,
    createdAt: now,
    updatedAt: now,
  };
}

export function ShiftPatternPage() {
  const { showToast } = useToast();
  const savedPatterns = useLiveQuery(
    () => db.shiftPatterns.orderBy('createdAt').reverse().toArray(),
    [],
  );
  const schedules = useLiveQuery(() => db.schedules.toArray(), []);
  const prefs = useLiveQuery(() => db.userPreferences.get(1), []);
  const use24h = prefs?.timeFormat === '24h';

  const [draft, setDraft] = useState<ShiftPatternSchedule>(() => createInitialDraft());
  const [isPersisted, setIsPersisted] = useState(false);
  const [pinBrushCode, setPinBrushCode] = useState<string>('X');
  const [errorMsg, setErrorMsg] = useState('');
  const [overrideDate, setOverrideDate] = useState<string | null>(null);
  const [posterOpen, setPosterOpen] = useState(false);
  const [confirmDeleteOpen, setConfirmDeleteOpen] = useState(false);
  const hydratedRef = useRef(false);

  useEffect(() => {
    if (hydratedRef.current || !savedPatterns || savedPatterns.length === 0) return;
    hydratedRef.current = true;
    const first = savedPatterns.find((p) => p.isActive) ?? savedPatterns[0];
    setDraft(first);
    setIsPersisted(true);
  }, [savedPatterns]);

  const applyPreset = (key: keyof typeof SHIFT_PATTERN_PRESETS) => {
    const preset = SHIFT_PATTERN_PRESETS[key];
    setDraft((prev) => ({
      ...prev,
      title: preset.title,
      weekStartsSunday: preset.weekStartsSunday,
      legend: preset.legend.map((l) => ({ ...l })),
      pattern: [...preset.pattern],
      fixedOffDays: [],
      fixedWeekdayShifts: {},
      startDate: key === 'eightDayRotation' ? '2026-09-13' : prev.startDate,
      endDate: key === 'eightDayRotation' ? '2027-02-25' : prev.endDate,
      overrides: {},
    }));
    setErrorMsg('');
  };

  const handleStartNew = () => {
    const fresh = createInitialDraft();
    setIsPersisted(false);
    setDraft(fresh);
    setErrorMsg('');
  };

  const handleSelectSaved = (item: ShiftPatternSchedule) => {
    setDraft(item);
    setIsPersisted(true);
    setErrorMsg('');
  };

  const handleSave = async () => {
    const issue = validateShiftPattern(draft);
    if (issue) {
      setErrorMsg(issue);
      return;
    }
    setErrorMsg('');
    const saved = await upsertShiftPattern(draft);
    setDraft(saved);
    setIsPersisted(true);
    showToast('Shift pattern schedule saved!', 'success');
  };

  const handleDayOverride = async (ymd: string, code: string | null) => {
    const nextOverrides = { ...draft.overrides };
    if (code === null) {
      delete nextOverrides[ymd];
    } else {
      nextOverrides[ymd] = code;
    }
    setDraft((prev) => ({ ...prev, overrides: nextOverrides }));
    if (isPersisted) {
      await setShiftDayOverride(draft.id, ymd, code);
      showToast(code ? `Updated ${ymd} to ${code}.` : `Reset ${ymd} to default.`, 'success');
    } else {
      showToast(
        code ? `Updated ${ymd} to ${code} (unsaved draft).` : `Reset ${ymd} to default.`,
        'info',
      );
    }
  };

  const handleLogAttendance = async (ymd: string, status: AttendanceStatus | null) => {
    const nextLogs = { ...(draft.attendanceLogs ?? {}) };
    if (status === null) {
      delete nextLogs[ymd];
    } else {
      nextLogs[ymd] = status;
    }
    setDraft((prev) => ({ ...prev, attendanceLogs: nextLogs }));
    if (isPersisted) {
      await logShiftAttendance(draft.id, ymd, status);
      showToast(status ? `Marked ${ymd} as ${status}.` : `Cleared attendance log for ${ymd}.`, 'success');
    } else {
      showToast('Save the shift pattern first to persist attendance logs.', 'info');
    }
  };

  const handleDelete = async () => {
    if (isPersisted) {
      await deleteShiftPattern(draft.id);
    }
    setConfirmDeleteOpen(false);
    setIsPersisted(false);
    setDraft(createInitialDraft());
    showToast('Shift pattern deleted.');
  };

  const handleLegendChange = (nextLegend: ShiftTypeDef[]) => {
    const nextMap = new Map(nextLegend.map((l) => [l.code, l]));
    setDraft((prev) => {
      // Preserve pattern tokens, weekday pins, and day overrides when a single code is renamed.
      const renames = new Map<string, string>();
      if (nextLegend.length === prev.legend.length) {
        const otherNewCodes = new Set<string>();
        nextLegend.forEach((l, idx) => {
          if (l.code !== prev.legend[idx]?.code) {
            // Collect codes outside the changed row to avoid collapsing two rows into one.
            nextLegend.forEach((other, j) => {
              if (j !== idx && other.code) otherNewCodes.add(other.code);
            });
            const oldCode = prev.legend[idx]?.code;
            if (oldCode && l.code && !otherNewCodes.has(l.code)) {
              renames.set(oldCode, l.code);
            }
          }
        });
      }

      const prevRules = getEffectiveWeekdayRules(prev);
      const nextRules: Record<string, string> = {};
      for (const [k, rawCode] of Object.entries(prevRules)) {
        const code = renames.get(rawCode) ?? rawCode;
        if (nextMap.has(code)) nextRules[k] = code;
      }
      const nextOverrides: Record<string, string> = {};
      for (const [ymd, rawCode] of Object.entries(prev.overrides)) {
        const code = renames.get(rawCode) ?? rawCode;
        if (nextMap.has(code)) nextOverrides[ymd] = code;
      }
      const nextPattern = prev.pattern
        .map((token) => renames.get(token) ?? token)
        .filter((token) => nextMap.has(token));
      const nextFixedOff = Object.entries(nextRules)
        .filter(([, code]) => nextMap.get(code)?.isOff)
        .map(([k]) => Number.parseInt(k, 10))
        .sort((a, b) => a - b);
      return {
        ...prev,
        legend: nextLegend,
        pattern: nextPattern,
        fixedWeekdayShifts: nextRules,
        fixedOffDays: nextFixedOff,
        overrides: nextOverrides,
      };
    });
  };

  const totalDays = Math.max(0, calendarDayDiff(draft.startDate, draft.endDate) + 1);
  const monthCount = useMemo(() => generateMonthGrids(draft).length, [draft]);
  const linkedOjtSchedules = useMemo(
    () => (schedules ?? []).filter((s) => s.ojtShiftPatternId === draft.id),
    [schedules, draft.id],
  );
  const validationIssue = validateShiftPattern(draft);
  const legendMap = useMemo(() => new Map(draft.legend.map((l) => [l.code, l])), [draft.legend]);
  const activeBrushCode = legendMap.has(pinBrushCode)
    ? pinBrushCode
    : (draft.legend.find((l) => l.isOff)?.code ?? draft.legend[0]?.code ?? 'X');
  const effectiveWeekdayRules = useMemo(() => getEffectiveWeekdayRules(draft), [draft]);
  const weekdayRuleLabel = formatFixedWeekdayRulesLabel(draft);
  const hasWeekdayRules = Object.keys(effectiveWeekdayRules).length > 0;
  const orderedWeekdays = useMemo(
    () =>
      draft.weekStartsSunday
        ? [WEEKDAYS_MON_FIRST[6], ...WEEKDAYS_MON_FIRST.slice(0, 6)]
        : [...WEEKDAYS_MON_FIRST],
    [draft.weekStartsSunday],
  );

  const toggleWeekdayRule = (iso: number) => {
    setDraft((prev) => {
      const currentRules = getEffectiveWeekdayRules(prev);
      const key = String(iso);
      const nextRules = { ...currentRules };
      if (nextRules[key] === activeBrushCode) {
        delete nextRules[key];
      } else {
        nextRules[key] = activeBrushCode;
      }
      const prevMap = new Map(prev.legend.map((l) => [l.code, l]));
      const nextFixedOff = Object.entries(nextRules)
        .filter(([, code]) => prevMap.get(code)?.isOff)
        .map(([k]) => Number.parseInt(k, 10))
        .sort((a, b) => a - b);
      return { ...prev, fixedWeekdayShifts: nextRules, fixedOffDays: nextFixedOff };
    });
  };

  return (
    <div className="space-y-6">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <div className="flex flex-wrap items-center gap-2">
            <h1 className="text-2xl sm:text-3xl font-bold font-display">
              Rotating Work Shifts
            </h1>
            <NeoBadge tone="yellow">N-Day Cycle + Date Range</NeoBadge>
          </div>
          <p className="text-xs sm:text-sm text-[var(--text-muted)] mt-0.5">
            Pick a shift rotation preset and dates, then tap any day on the calendar to change it.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <NeoButton variant="secondary" size="sm" onClick={handleStartNew}>
            <Plus className="h-4 w-4" aria-hidden="true" /> New Pattern
          </NeoButton>
        </div>
      </header>

      {/* Saved Shift Schedules Switcher */}
      {savedPatterns && savedPatterns.length > 0 && (
        <div className="flex flex-wrap items-center gap-2">
          <span className="text-xs font-semibold text-[var(--text-muted)]">Saved patterns:</span>
          {savedPatterns.map((item) => (
            <button
              key={item.id}
              type="button"
              aria-pressed={draft.id === item.id}
              onClick={() => handleSelectSaved(item)}
              className={`rounded-xl border-2 border-[var(--outline)] px-3 py-1.5 font-display text-xs font-bold cursor-pointer ${
                draft.id === item.id
                  ? 'bg-[var(--coral-cta)] text-white neo-shadow-sm'
                  : 'bg-[var(--bg-surface)] hover:bg-[var(--bg-subtle)]'
              }`}
            >
              {item.title} {item.isActive ? '★' : ''}
            </button>
          ))}
        </div>
      )}

      {/* Step 1: Presets, Schedule Name & Date Range */}
      <NeoCard padding="md" className="space-y-4">
        <div className="flex flex-wrap items-center gap-2">
          <span className="text-xs font-semibold text-[var(--text-muted)]">Presets:</span>
          <NeoButton size="sm" variant="yellow" onClick={() => applyPreset('eightDayRotation')}>
            8-Day Rotation
          </NeoButton>
          <NeoButton size="sm" variant="secondary" onClick={() => applyPreset('fourOnFourOff')}>
            4-On / 4-Off
          </NeoButton>
          <NeoButton size="sm" variant="secondary" onClick={() => applyPreset('panama223')}>
            Panama 2-2-3
          </NeoButton>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
          <NeoInput
            label="Schedule Name"
            required
            value={draft.title}
            onChange={(e) => setDraft((prev) => ({ ...prev, title: e.target.value }))}
          />
          <NeoInput
            label="Start Date"
            type="date"
            required
            value={draft.startDate}
            onChange={(e) => setDraft((prev) => ({ ...prev, startDate: e.target.value }))}
          />
          <NeoInput
            label="End Date"
            type="date"
            required
            value={draft.endDate}
            onChange={(e) => setDraft((prev) => ({ ...prev, endDate: e.target.value }))}
          />
        </div>

        <div className="flex flex-wrap items-center justify-between gap-3 pt-1 border-t border-[var(--border-soft)]">
          <div className="flex flex-wrap items-center gap-2 text-xs font-semibold">
            <NeoBadge tone="teal">{totalDays} Days</NeoBadge>
            <NeoBadge tone="purple">{monthCount} Months</NeoBadge>
            {weekdayRuleLabel && <NeoBadge tone="neutral">{weekdayRuleLabel}</NeoBadge>}
            <span className="text-[var(--text-muted)]">
              {formatReadableDateRange(draft.startDate, draft.endDate)}
            </span>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <NeoButton
              variant="secondary"
              size="sm"
              disabled={validationIssue !== null}
              onClick={() => setPosterOpen(true)}
            >
              <Download className="h-4 w-4" aria-hidden="true" /> Save as Image
            </NeoButton>
            <NeoButton variant="primary" size="sm" onClick={handleSave}>
              <Save className="h-4 w-4" aria-hidden="true" /> Save Schedule
            </NeoButton>
            {isPersisted && (
              <NeoButton
                variant="danger"
                size="sm"
                onClick={() => setConfirmDeleteOpen(true)}
              >
                <Trash2 className="h-4 w-4" aria-hidden="true" /> Delete
              </NeoButton>
            )}
          </div>
        </div>

        {errorMsg && (
          <p role="alert" className="rounded-xl border-2 border-[var(--danger)] bg-[var(--danger-soft)] px-3 py-2 text-sm font-semibold text-[var(--danger)]">
            {errorMsg}
          </p>
        )}
      </NeoCard>

      {/* Collapsible Advanced Customization */}
      <details className="rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] p-4 space-y-4">
        <summary className="cursor-pointer font-display text-sm font-bold select-none">
          Customize shifts, order & weekday rules
        </summary>

        <div className="space-y-4 pt-2 border-t border-[var(--border-soft)]">
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <span className="text-xs font-semibold text-[var(--text-primary)]">
                Pin Specific Weekdays (Optional — replaces pattern on selected days)
              </span>
              {hasWeekdayRules && (
                <NeoButton
                  size="sm"
                  variant="ghost"
                  onClick={() =>
                    setDraft((prev) => ({ ...prev, fixedWeekdayShifts: {}, fixedOffDays: [] }))
                  }
                >
                  Clear All
                </NeoButton>
              )}
            </div>

            <div className="flex flex-wrap items-center gap-1.5" role="group" aria-label="Shift to assign">
              <span className="text-xs font-semibold text-[var(--text-muted)] mr-1">
                Shift to assign:
              </span>
              {draft.legend.map((item) => {
                const active = activeBrushCode === item.code;
                return (
                  <button
                    key={item.code}
                    type="button"
                    aria-pressed={active}
                    onClick={() => setPinBrushCode(item.code)}
                    className={`neo-touch-target rounded-xl border-2 border-[#1E293B] px-2.5 py-1 font-display text-xs font-bold text-[#1E293B] cursor-pointer transition-transform ${
                      active ? 'ring-3 ring-[var(--coral)] neo-shadow-sm scale-[1.03]' : 'opacity-80 hover:opacity-100'
                    }`}
                    style={{ backgroundColor: item.color }}
                  >
                    {item.code} · {item.label}
                  </button>
                );
              })}
            </div>

            <div className="flex flex-wrap gap-1.5" role="group" aria-label="Weekday shift pins">
              {orderedWeekdays.map((wd) => {
                const assignedCode = effectiveWeekdayRules[String(wd.iso)];
                const assignedShift = assignedCode ? legendMap.get(assignedCode) : undefined;
                return (
                  <button
                    key={wd.iso}
                    type="button"
                    aria-label={wd.full}
                    aria-pressed={Boolean(assignedCode)}
                    onClick={() => toggleWeekdayRule(wd.iso)}
                    className={`neo-touch-target inline-flex items-center gap-1.5 rounded-xl border-2 border-[var(--outline)] px-3 py-1.5 font-display text-xs font-bold cursor-pointer transition-colors ${
                      assignedShift
                        ? 'text-[#1E293B] neo-shadow-sm'
                        : 'bg-[var(--bg-subtle)] text-[var(--text-primary)] hover:bg-[var(--bg-surface)]'
                    }`}
                    style={assignedShift ? { backgroundColor: assignedShift.color } : undefined}
                  >
                    <span>{wd.short}</span>
                    {assignedCode && (
                      <span className="rounded bg-[#1E293B] px-1.5 py-0.5 text-[10px] leading-none text-white">
                        {assignedCode}
                      </span>
                    )}
                  </button>
                );
              })}
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-4 pt-2 border-t border-[var(--border-soft)]">
            <NeoToggle
              id="shift-sunday-start"
              label="Sun–Sat Calendar Columns"
              checked={draft.weekStartsSunday}
              onChange={(checked) =>
                setDraft((prev) => ({ ...prev, weekStartsSunday: checked }))
              }
            />
            <NeoToggle
              id="shift-active-toggle"
              label="Show on Home & Schedule"
              checked={draft.isActive}
              onChange={(checked) => {
                setDraft((prev) => ({ ...prev, isActive: checked }));
                if (isPersisted) {
                  void toggleShiftPatternActive(draft.id, checked);
                }
              }}
            />
          </div>

          <div className="grid grid-cols-1 xl:grid-cols-2 gap-5 items-start pt-2 border-t border-[var(--border-soft)]">
            <NeoCard padding="md">
              <ShiftLegendEditor legend={draft.legend} onChange={handleLegendChange} />
            </NeoCard>
            <NeoCard padding="md">
              <ShiftPatternStripEditor
                legend={draft.legend}
                pattern={draft.pattern}
                onChange={(nextPattern) => setDraft((prev) => ({ ...prev, pattern: nextPattern }))}
              />
            </NeoCard>
          </div>
        </div>
      </details>

      {/* Live Multi-Month Calendar Preview */}
      <section aria-labelledby="multi-month-heading" className="space-y-3">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <h2 id="multi-month-heading" className="font-display text-xl font-bold">
              Multi-Month Shift Calendar ({monthCount} Months)
            </h2>
            <p className="text-xs text-[var(--text-muted)]">
              Click any colored date cell to swap or override a single day (orange dot indicates custom override).
            </p>
          </div>
          {Object.keys(draft.overrides).length > 0 && (
            <NeoBadge tone="coral">
              {Object.keys(draft.overrides).length} Single-Day Overrides
            </NeoBadge>
          )}
        </div>

        <ShiftMonthCalendarGrid
          schedule={draft}
          onSelectDay={(ymd) => setOverrideDate(ymd)}
        />
      </section>

      <ShiftDayOverrideModal
        open={overrideDate !== null}
        dateYmd={overrideDate}
        schedule={draft}
        use24h={use24h}
        onClose={() => setOverrideDate(null)}
        onSelectCode={(ymd, code) => {
          void handleDayOverride(ymd, code);
        }}
        onLogAttendance={(ymd, status) => {
          void handleLogAttendance(ymd, status);
        }}
      />

      <ExportShiftPosterModal
        open={posterOpen}
        onClose={() => setPosterOpen(false)}
        schedule={draft}
        use24h={use24h}
      />

      <NeoModal
        open={confirmDeleteOpen}
        title="Delete shift schedule?"
        onClose={() => setConfirmDeleteOpen(false)}
      >
        <div className="space-y-4">
          <p className="text-sm text-[var(--text-muted)]">
            Permanently delete "{draft.title}" and all its per-day overrides?
          </p>
          {linkedOjtSchedules.length > 0 && (
            <p className="rounded-xl border-2 border-[var(--danger)] bg-[var(--danger-soft)] px-3 py-2 text-xs font-semibold text-[var(--danger)]">
              Warning: This shift pattern is linked to OJT schedule{' '}
              {linkedOjtSchedules.map((s) => `"${s.title}"`).join(', ')}. Deleting it will unlink
              it from that OJT schedule.
            </p>
          )}
          <div className="flex justify-end gap-2">
            <NeoButton variant="danger" onClick={handleDelete}>
              Delete
            </NeoButton>
            <NeoButton variant="secondary" autoFocus onClick={() => setConfirmDeleteOpen(false)}>
              Cancel
            </NeoButton>
          </div>
        </div>
      </NeoModal>
    </div>
  );
}
