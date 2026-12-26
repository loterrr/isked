import React, { useEffect, useMemo, useState } from 'react';
import { Briefcase, GraduationCap, ArrowLeft, ArrowRight, Check } from 'lucide-react';
import { createOjtScheduleWithSetup, createSchedule } from '../../data/repositories';
import { OJT_HOUR_PRESETS, formatMinutesAsHours, getShiftNetMinutes } from '../../domain/ojtEngine';
import {
  SHIFT_PATTERN_PRESETS,
  addDaysToYmd,
  validateShiftPattern,
} from '../../domain/shiftPatternEngine';
import { formatLocalDateKey } from '../../domain/timeUtils';
import type { OjtDutyMode, ScheduleType } from '../../types/models';
import { NeoBadge } from '../neo/NeoBadge';
import { NeoButton } from '../neo/NeoButton';
import { NeoInput } from '../neo/NeoInput';
import { NeoModal } from '../neo/NeoModal';

interface ScheduleSetupModalProps {
  open: boolean;
  initialType?: ScheduleType;
  onClose: () => void;
  onCreated?: (scheduleId: string, type: ScheduleType) => void;
}

const WEEKDAYS = [
  { iso: 1, label: 'Mon' },
  { iso: 2, label: 'Tue' },
  { iso: 3, label: 'Wed' },
  { iso: 4, label: 'Thu' },
  { iso: 5, label: 'Fri' },
  { iso: 6, label: 'Sat' },
  { iso: 7, label: 'Sun' },
] as const;

type RotationPresetKey = keyof typeof SHIFT_PATTERN_PRESETS;

export function ScheduleSetupModal({
  open,
  initialType = 'class',
  onClose,
  onCreated,
}: ScheduleSetupModalProps) {
  const [step, setStep] = useState<1 | 2 | 3>(1);
  const [scheduleType, setScheduleType] = useState<ScheduleType>(initialType);

  // Academic fields
  const [title, setTitle] = useState('');
  const [term, setTerm] = useState('');
  const [academicYear, setAcademicYear] = useState('');

  // OJT site & hours fields
  const [ojtCompany, setOjtCompany] = useState('');
  const [ojtRole, setOjtRole] = useState('');
  const [ojtSupervisor, setOjtSupervisor] = useState('');
  const [requiredHours, setRequiredHours] = useState('486');
  const [completedOffsetHours, setCompletedOffsetHours] = useState('0');
  const [breakMinutes, setBreakMinutes] = useState('60');
  const [startDate, setStartDate] = useState(() => formatLocalDateKey(new Date()));
  const [endDate, setEndDate] = useState(() => addDaysToYmd(formatLocalDateKey(new Date()), 90));

  // OJT duty pattern fields
  const [dutyMode, setDutyMode] = useState<OjtDutyMode>('fixed');
  const [fixedDays, setFixedDays] = useState<number[]>([1, 2, 3, 4, 5]);
  const [startTime, setStartTime] = useState('08:00');
  const [endTime, setEndTime] = useState('17:00');
  const [rotationPreset, setRotationPreset] = useState<RotationPresetKey>('eightDayRotation');

  const [errorMsg, setErrorMsg] = useState('');
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    if (!open) return;
    const todayYmd = formatLocalDateKey(new Date());
    setScheduleType(initialType);
    setStep(initialType === 'ojt' ? 2 : 1);
    setTitle('');
    setTerm('');
    setAcademicYear('');
    setOjtCompany('');
    setOjtRole('');
    setOjtSupervisor('');
    setRequiredHours('486');
    setCompletedOffsetHours('0');
    setBreakMinutes('60');
    setStartDate(todayYmd);
    setEndDate(addDaysToYmd(todayYmd, 90));
    setDutyMode('fixed');
    setFixedDays([1, 2, 3, 4, 5]);
    setStartTime('08:00');
    setEndTime('17:00');
    setRotationPreset('eightDayRotation');
    setErrorMsg('');
    setSaving(false);
  }, [open, initialType]);

  const parsedBreak = Math.max(0, Number.parseInt(breakMinutes, 10) || 0);
  const netShiftMinutes = getShiftNetMinutes(startTime, endTime, parsedBreak);
  const weeklyFixedMinutes = netShiftMinutes * fixedDays.length;

  const dirty = useMemo(
    () =>
      Boolean(
        title.trim() ||
          ojtCompany.trim() ||
          ojtRole.trim() ||
          ojtSupervisor.trim() ||
          term.trim() ||
          academicYear.trim() ||
          requiredHours !== '486' ||
          completedOffsetHours !== '0' ||
          breakMinutes !== '60' ||
          dutyMode !== 'fixed',
      ),
    [
      title,
      ojtCompany,
      ojtRole,
      ojtSupervisor,
      term,
      academicYear,
      requiredHours,
      completedOffsetHours,
      breakMinutes,
      dutyMode,
    ],
  );

  const toggleDay = (iso: number) => {
    setFixedDays((prev) =>
      prev.includes(iso) ? prev.filter((d) => d !== iso) : [...prev, iso].sort((a, b) => a - b),
    );
  };

  const handleClassSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!title.trim()) {
      setErrorMsg('Enter a schedule title.');
      return;
    }
    setSaving(true);
    try {
      const created = await createSchedule({
        title: title.trim(),
        term: term.trim() || null,
        academicYear: academicYear.trim() || null,
        scheduleType: 'class',
        isActive: true,
      });
      onCreated?.(created.id, 'class');
      onClose();
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Failed to create class schedule.');
    } finally {
      setSaving(false);
    }
  };

  const validateOjtStep2 = (): boolean => {
    if (!ojtCompany.trim()) {
      setErrorMsg('Enter your OJT company or host site.');
      return false;
    }
    const reqHrs = Number.parseFloat(requiredHours);
    if (!Number.isFinite(reqHrs) || reqHrs <= 0) {
      setErrorMsg('Enter required OJT hours greater than 0.');
      return false;
    }
    const offHrs = Number.parseFloat(completedOffsetHours || '0');
    if (!Number.isFinite(offHrs) || offHrs < 0) {
      setErrorMsg('Already completed hours cannot be negative.');
      return false;
    }
    if (startDate && endDate && endDate < startDate) {
      setErrorMsg('Target end date must be on or after the start date.');
      return false;
    }
    setErrorMsg('');
    return true;
  };

  const handleOjtSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!validateOjtStep2()) {
      setStep(2);
      return;
    }
    const resolvedTitle =
      title.trim() ||
      [ojtCompany.trim(), ojtRole.trim()].filter(Boolean).join(' · ') ||
      'OJT / Internship';
    const preset = SHIFT_PATTERN_PRESETS[rotationPreset];

    if (dutyMode === 'fixed') {
      if (fixedDays.length === 0) {
        setErrorMsg('Select at least one duty day.');
        return;
      }
      if (netShiftMinutes <= 0) {
        setErrorMsg('Duty end time must allow positive shift hours after break deduction.');
        return;
      }
    } else {
      const patternIssue = validateShiftPattern({
        title: resolvedTitle,
        startDate,
        endDate,
        legend: preset.legend,
        pattern: preset.pattern,
      });
      if (patternIssue) {
        setErrorMsg(patternIssue);
        return;
      }
    }

    setSaving(true);
    try {
      const reqMins = Math.round(Number.parseFloat(requiredHours) * 60);
      const offMins = Math.round((Number.parseFloat(completedOffsetHours || '0') || 0) * 60);

      const { schedule } = await createOjtScheduleWithSetup({
        title: resolvedTitle,
        ojtCompany: ojtCompany.trim(),
        ojtRole: ojtRole.trim() || 'Intern',
        ojtSupervisor: ojtSupervisor.trim() || null,
        ojtRequiredMinutes: reqMins,
        ojtCompletedOffsetMinutes: offMins,
        ojtBreakMinutes: parsedBreak,
        startDate: startDate || null,
        endDate: endDate || null,
        isActive: true,
        dutyMode,
        fixedConfig:
          dutyMode === 'fixed'
            ? {
                daysOfWeek: fixedDays,
                startTime,
                endTime,
                entryTitle: ojtRole.trim() || `${ojtCompany.trim()} Duty`,
                location: ojtCompany.trim(),
              }
            : undefined,
        rotatingConfig:
          dutyMode === 'rotating'
            ? {
                startDate,
                endDate,
                weekStartsSunday: preset.weekStartsSunday,
                legend: preset.legend.map((l) => ({ ...l })),
                pattern: [...preset.pattern],
              }
            : undefined,
      });

      onCreated?.(schedule.id, 'ojt');
      onClose();
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Failed to create OJT schedule.');
    } finally {
      setSaving(false);
    }
  };

  const stepsMeta =
    scheduleType === 'ojt'
      ? [
          { num: 1 as const, label: '1. Type' },
          { num: 2 as const, label: '2. Site & Hours' },
          { num: 3 as const, label: '3. Work Days & Hours' },
        ]
      : [
          { num: 1 as const, label: '1. Type' },
          { num: 2 as const, label: '2. Term Details' },
        ];

  return (
    <NeoModal open={open} title="New Schedule Setup" wide dirty={dirty} onClose={onClose}>
      <div className="space-y-4">
        {/* Guided Setup Rail */}
        <nav aria-label="Setup steps" className="flex flex-wrap gap-2">
          {stepsMeta.map((s) => {
            const active = step === s.num;
            const completed = step > s.num;
            return (
              <button
                key={s.num}
                type="button"
                onClick={() => {
                  if (s.num <= step || (s.num === 3 && scheduleType === 'ojt' && validateOjtStep2())) {
                    setStep(s.num);
                    setErrorMsg('');
                  }
                }}
                className={`neo-touch-target inline-flex items-center gap-1.5 rounded-xl border-2 border-[var(--outline)] px-3 py-1.5 font-display text-xs font-bold cursor-pointer transition-colors ${
                  active
                    ? scheduleType === 'ojt'
                      ? 'bg-[var(--teal)] text-[#0F172A] neo-shadow-sm'
                      : 'bg-[var(--coral-cta)] text-white neo-shadow-sm'
                    : completed
                      ? 'bg-[var(--bg-subtle)] text-[var(--text-primary)]'
                      : 'bg-[var(--bg-surface)] text-[var(--text-muted)]'
                }`}
              >
                {completed && <Check className="h-3.5 w-3.5" aria-hidden="true" />}
                <span>{s.label}</span>
              </button>
            );
          })}
        </nav>

        {/* Step 1: 2-Way Schedule Type Selector */}
        {step === 1 && (
          <div className="space-y-4">
            <p className="text-sm text-[var(--text-muted)]">
              Choose how this schedule runs. Only one mode is active at a time.
            </p>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <button
                type="button"
                onClick={() => {
                  setScheduleType('class');
                  setStep(2);
                  setErrorMsg('');
                }}
                aria-pressed={scheduleType === 'class'}
                className={`rounded-2xl border-2 border-[var(--outline)] p-4 text-left transition-all cursor-pointer neo-shadow-sm ${
                  scheduleType === 'class'
                    ? 'bg-[var(--coral-soft)] ring-2 ring-[var(--coral)]'
                    : 'bg-[var(--bg-surface)] hover:bg-[var(--bg-subtle)]'
                }`}
              >
                <div className="flex items-center justify-between gap-2">
                  <div className="flex h-10 w-10 items-center justify-center rounded-xl border-2 border-[var(--outline)] bg-[var(--coral-cta)] text-white">
                    <GraduationCap className="h-5 w-5" aria-hidden="true" />
                  </div>
                  <NeoBadge tone="coral">Academic</NeoBadge>
                </div>
                <h3 className="font-display text-lg font-bold mt-3">Academic / Class</h3>
                <p className="text-xs text-[var(--text-muted)] mt-1">
                  Weekly courses, rooms, professors, attendance tracking, and GWA/GPA honors planner.
                </p>
              </button>

              <button
                type="button"
                onClick={() => {
                  setScheduleType('ojt');
                  setStep(2);
                  setErrorMsg('');
                }}
                aria-pressed={scheduleType === 'ojt'}
                className={`rounded-2xl border-2 border-[var(--outline)] p-4 text-left transition-all cursor-pointer neo-shadow-sm ${
                  scheduleType === 'ojt'
                    ? 'bg-[var(--teal-soft)] ring-2 ring-[var(--teal)]'
                    : 'bg-[var(--bg-surface)] hover:bg-[var(--bg-subtle)]'
                }`}
              >
                <div className="flex items-center justify-between gap-2">
                  <div className="flex h-10 w-10 items-center justify-center rounded-xl border-2 border-[var(--outline)] bg-[var(--teal)] text-[#0F172A]">
                    <Briefcase className="h-5 w-5" aria-hidden="true" />
                  </div>
                  <NeoBadge tone="teal">Hours Ring</NeoBadge>
                </div>
                <h3 className="font-display text-lg font-bold mt-3">OJT / Internship</h3>
                <p className="text-xs text-[var(--text-muted)] mt-1">
                  Required hours tracker, unpaid break deduction, daily duty punch, and rotating or fixed shifts.
                </p>
              </button>
            </div>
          </div>
        )}

        {/* Step 2 (Academic): Term Details */}
        {step === 2 && scheduleType === 'class' && (
          <form onSubmit={handleClassSubmit} className="space-y-4">
            <NeoInput
              label="Schedule Title"
              required
              value={title}
              onChange={(e) => {
                setTitle(e.target.value);
                if (errorMsg) setErrorMsg('');
              }}
              placeholder="e.g. 2nd Semester 2026-2027"
              errorText={errorMsg}
              autoFocus
            />
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <NeoInput
                label="Term (optional)"
                value={term}
                onChange={(e) => setTerm(e.target.value)}
                placeholder="e.g. 2nd Semester"
              />
              <NeoInput
                label="Academic Year (optional)"
                value={academicYear}
                onChange={(e) => setAcademicYear(e.target.value)}
                placeholder="e.g. 2026-2027"
              />
            </div>
            <div className="flex justify-between gap-2 pt-2">
              <NeoButton variant="secondary" onClick={() => setStep(1)}>
                <ArrowLeft className="h-4 w-4" aria-hidden="true" /> Change Type
              </NeoButton>
              <NeoButton type="submit" variant="primary" disabled={saving}>
                Create Class Schedule
              </NeoButton>
            </div>
          </form>
        )}

        {/* Step 2 (OJT): Site & Hours */}
        {step === 2 && scheduleType === 'ojt' && (
          <div className="space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <NeoInput
                label="Company / Host Site"
                required
                value={ojtCompany}
                onChange={(e) => {
                  setOjtCompany(e.target.value);
                  if (errorMsg) setErrorMsg('');
                }}
                placeholder="e.g. Acme Engineering Corp"
                autoFocus
              />
              <NeoInput
                label="Role / Position"
                value={ojtRole}
                onChange={(e) => setOjtRole(e.target.value)}
                placeholder="e.g. Software Engineer Intern"
              />
              <NeoInput
                label="Schedule Name (optional)"
                value={title}
                onChange={(e) => setTitle(e.target.value)}
                placeholder="Auto-named from site if blank"
              />
              <NeoInput
                label="Supervisor (optional)"
                value={ojtSupervisor}
                onChange={(e) => setOjtSupervisor(e.target.value)}
                placeholder="e.g. Engr. Reyes"
              />
            </div>

            <div className="space-y-2">
              <span className="block font-display text-xs font-bold uppercase tracking-wide text-[var(--text-muted)]">
                Required OJT Hours
              </span>
              <div className="flex flex-wrap gap-2">
                {OJT_HOUR_PRESETS.map((presetHrs) => {
                  const selected = Number.parseFloat(requiredHours) === presetHrs;
                  return (
                    <button
                      key={presetHrs}
                      type="button"
                      onClick={() => setRequiredHours(String(presetHrs))}
                      className={`neo-touch-target rounded-xl border-2 border-[var(--outline)] px-3 py-1.5 font-display text-xs font-bold cursor-pointer ${
                        selected
                          ? 'bg-[var(--teal)] text-[#0F172A] neo-shadow-sm'
                          : 'bg-[var(--bg-subtle)] text-[var(--text-primary)]'
                      }`}
                    >
                      {presetHrs} hrs
                    </button>
                  );
                })}
              </div>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
              <NeoInput
                label="Custom Required Hrs"
                type="number"
                min={1}
                step="0.5"
                value={requiredHours}
                onChange={(e) => setRequiredHours(e.target.value)}
              />
              <NeoInput
                label="Hours Already Done"
                type="number"
                min={0}
                step="0.5"
                value={completedOffsetHours}
                onChange={(e) => setCompletedOffsetHours(e.target.value)}
              />
              <NeoInput
                label="Lunch / Break Time (minutes)"
                type="number"
                min={0}
                max={240}
                step="15"
                value={breakMinutes}
                onChange={(e) => setBreakMinutes(e.target.value)}
              />
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <NeoInput
                label="Start Date (optional)"
                type="date"
                value={startDate}
                onChange={(e) => setStartDate(e.target.value)}
              />
              <NeoInput
                label="Target End Date (optional)"
                type="date"
                value={endDate}
                onChange={(e) => setEndDate(e.target.value)}
              />
            </div>

            {errorMsg && (
              <p className="text-xs font-semibold text-[var(--danger)]" role="alert">
                {errorMsg}
              </p>
            )}

            <div className="flex justify-between gap-2 pt-2">
              <NeoButton variant="secondary" onClick={() => setStep(1)}>
                <ArrowLeft className="h-4 w-4" aria-hidden="true" /> Change Type
              </NeoButton>
              <NeoButton
                variant="teal"
                onClick={() => {
                  if (validateOjtStep2()) setStep(3);
                }}
              >
                Next: Work Days & Hours <ArrowRight className="h-4 w-4" aria-hidden="true" />
              </NeoButton>
            </div>
          </div>
        )}

        {/* Step 3 (OJT): Duty Pattern */}
        {step === 3 && scheduleType === 'ojt' && (
          <form onSubmit={handleOjtSubmit} className="space-y-4">
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
              <button
                type="button"
                onClick={() => {
                  setDutyMode('fixed');
                  setErrorMsg('');
                }}
                aria-pressed={dutyMode === 'fixed'}
                className={`rounded-xl border-2 border-[var(--outline)] p-3 text-left cursor-pointer ${
                  dutyMode === 'fixed'
                    ? 'bg-[var(--teal-soft)] ring-2 ring-[var(--teal)] neo-shadow-sm'
                    : 'bg-[var(--bg-subtle)]'
                }`}
              >
                <p className="font-display text-sm font-bold">Same Days Every Week</p>
                <p className="text-xs text-[var(--text-muted)]">
                  Same weekdays & shift hours every week (e.g. Mon–Fri 8 AM–5 PM)
                </p>
              </button>
              <button
                type="button"
                onClick={() => {
                  setDutyMode('rotating');
                  setErrorMsg('');
                }}
                aria-pressed={dutyMode === 'rotating'}
                className={`rounded-xl border-2 border-[var(--outline)] p-3 text-left cursor-pointer ${
                  dutyMode === 'rotating'
                    ? 'bg-[var(--teal-soft)] ring-2 ring-[var(--teal)] neo-shadow-sm'
                    : 'bg-[var(--bg-subtle)]'
                }`}
              >
                <p className="font-display text-sm font-bold">Rotating Shifts (Hospital / Plant)</p>
                <p className="text-xs text-[var(--text-muted)]">
                  Hospital / plant rotations (8-Day D/S/N, 4-On/4-Off, Panama 2-2-3)
                </p>
              </button>
            </div>

            {dutyMode === 'fixed' ? (
              <div className="space-y-4">
                <div>
                  <span className="block font-display text-xs font-bold uppercase tracking-wide text-[var(--text-muted)] mb-2">
                    Duty Days
                  </span>
                  <div className="flex flex-wrap gap-1.5">
                    {WEEKDAYS.map((wd) => {
                      const active = fixedDays.includes(wd.iso);
                      return (
                        <button
                          key={wd.iso}
                          type="button"
                          onClick={() => toggleDay(wd.iso)}
                          aria-pressed={active}
                          className={`neo-touch-target rounded-xl border-2 border-[var(--outline)] px-3 py-1.5 font-display text-xs font-bold cursor-pointer ${
                            active
                              ? 'bg-[var(--teal)] text-[#0F172A] neo-shadow-sm'
                              : 'bg-[var(--bg-surface)] text-[var(--text-muted)]'
                          }`}
                        >
                          {wd.label}
                        </button>
                      );
                    })}
                  </div>
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  <NeoInput
                    label="Shift Time In"
                    type="time"
                    value={startTime}
                    onChange={(e) => setStartTime(e.target.value)}
                  />
                  <NeoInput
                    label="Shift Time Out"
                    type="time"
                    value={endTime}
                    onChange={(e) => setEndTime(e.target.value)}
                  />
                </div>

                <div className="flex flex-wrap items-center gap-2 rounded-xl border-2 border-[var(--border-soft)] bg-[var(--bg-subtle)] px-3.5 py-2.5 text-xs font-semibold">
                  <NeoBadge tone="teal">Net {formatMinutesAsHours(netShiftMinutes)} / day</NeoBadge>
                  <span>·</span>
                  <span>{formatMinutesAsHours(weeklyFixedMinutes)} / week after {parsedBreak}m break</span>
                </div>
              </div>
            ) : (
              <div className="space-y-4">
                <div>
                  <span className="block font-display text-xs font-bold uppercase tracking-wide text-[var(--text-muted)] mb-2">
                    Rotation Preset
                  </span>
                  <div className="grid grid-cols-1 sm:grid-cols-3 gap-2">
                    {(Object.keys(SHIFT_PATTERN_PRESETS) as RotationPresetKey[]).map((key) => {
                      const preset = SHIFT_PATTERN_PRESETS[key];
                      const selected = rotationPreset === key;
                      return (
                        <button
                          key={key}
                          type="button"
                          onClick={() => setRotationPreset(key)}
                          className={`rounded-xl border-2 border-[var(--outline)] p-2.5 text-left cursor-pointer ${
                            selected
                              ? 'bg-[var(--yellow-soft)] ring-2 ring-[var(--coral)] neo-shadow-sm'
                              : 'bg-[var(--bg-surface)]'
                          }`}
                        >
                          <p className="font-display text-xs font-bold">{preset.title}</p>
                          <p className="text-[11px] text-[var(--text-muted)] mt-0.5">
                            {preset.pattern.join(' · ')}
                          </p>
                        </button>
                      );
                    })}
                  </div>
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  <NeoInput
                    label="Cycle Start Date"
                    type="date"
                    required
                    value={startDate}
                    onChange={(e) => setStartDate(e.target.value)}
                  />
                  <NeoInput
                    label="Target End Date"
                    type="date"
                    required
                    value={endDate}
                    onChange={(e) => setEndDate(e.target.value)}
                  />
                </div>
              </div>
            )}

            {errorMsg && (
              <p className="text-xs font-semibold text-[var(--danger)]" role="alert">
                {errorMsg}
              </p>
            )}

            <div className="flex justify-between gap-2 pt-2">
              <NeoButton variant="secondary" onClick={() => setStep(2)}>
                <ArrowLeft className="h-4 w-4" aria-hidden="true" /> Back
              </NeoButton>
              <NeoButton type="submit" variant="teal" disabled={saving}>
                Start OJT Mode
              </NeoButton>
            </div>
          </form>
        )}
      </div>
    </NeoModal>
  );
}
