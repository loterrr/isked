import React, { useEffect, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { useLiveQuery } from 'dexie-react-hooks';
import { ArrowLeft, Save } from 'lucide-react';
import { db } from '../data/db';
import { createSchedule, upsertEntry } from '../data/repositories';
import { EVENT_PALETTE, argbIntToHex } from '../domain/colorUtils';
import { eventError, timeMinutes } from '../domain/scheduleValidation';
import { dayName, minutesToTimeString } from '../domain/timeUtils';
import { useToast } from '../state/ToastContext';
import { NeoCard } from '../components/neo/NeoCard';
import { NeoInput } from '../components/neo/NeoInput';
import { NeoButton, NeoLinkButton } from '../components/neo/NeoButton';
import { UnsavedChangesDialog } from '../components/neo/UnsavedChangesDialog';

const CATEGORIES = [
  'class',
  'lecture',
  'lab',
  'tutorial',
  'seminar',
  'workshop',
  'meeting',
  'shift',
  'ojt',
  'internship',
];

export function EventFormPage() {
  const { id, scheduleId: routeScheduleId } = useParams();
  const isEditing = Boolean(id);
  const navigate = useNavigate();
  const { showToast } = useToast();

  const existing = useLiveQuery(
    async () => (id ? ((await db.scheduleEntries.get(id)) ?? null) : null),
    [id],
  );
  const schedules = useLiveQuery(() => db.schedules.toArray(), []);

  const [title, setTitle] = useState('');
  const [scheduleId, setScheduleId] = useState(routeScheduleId ?? '');
  const [dayOfWeek, setDayOfWeek] = useState(1);
  const [startTime, setStartTime] = useState('08:00');
  const [endTime, setEndTime] = useState('09:30');
  const [location, setLocation] = useState('');
  const [instructor, setInstructor] = useState('');
  const [category, setCategory] = useState('class');
  const [color, setColor] = useState<number>(EVENT_PALETTE[0]);
  const [description, setDescription] = useState('');
  const [errorMsg, setErrorMsg] = useState('');
  const [dirty, setDirty] = useState(false);
  const [leavePromptOpen, setLeavePromptOpen] = useState(false);
  const [moreOpen, setMoreOpen] = useState(false);

  useEffect(() => {
    if (existing) {
      setTitle(existing.title);
      setScheduleId(existing.scheduleId);
      setDayOfWeek(existing.dayOfWeek);
      setStartTime(existing.startTime);
      setEndTime(existing.endTime);
      setLocation(existing.location ?? '');
      setInstructor(existing.instructor ?? '');
      setCategory(existing.category);
      setColor(existing.color);
      setDescription(existing.description ?? '');
      setMoreOpen(Boolean(existing.description?.trim()) || existing.category !== 'class');
      setDirty(false);
    }
  }, [existing]);

  useEffect(() => {
    if (!isEditing && !scheduleId && schedules && schedules.length > 0) {
      const preferred = schedules.find((s) => s.isActive) ?? schedules[0];
      setScheduleId(preferred.id);
    }
  }, [isEditing, scheduleId, schedules]);

  const applyDurationPreset = (minutes: number) => {
    const startMin = timeMinutes(startTime);
    if (startMin === null) return;
    const clampedEnd = Math.min(23 * 60 + 55, startMin + minutes);
    setEndTime(minutesToTimeString(clampedEnd));
    setDirty(true);
  };

  const handleBack = () => {
    if (dirty) {
      setLeavePromptOpen(true);
      return;
    }
    navigate(-1);
  };

  const handleSubmit = async (event: React.FormEvent) => {
    event.preventDefault();
    const validationError = eventError({
      title,
      weekday: dayOfWeek,
      start: startTime,
      end: endTime,
    });
    if (validationError) {
      setErrorMsg(validationError);
      return;
    }

    let targetScheduleId = scheduleId;
    if (!targetScheduleId) {
      const created = await createSchedule({ title: 'My Class Schedule', isActive: true });
      targetScheduleId = created.id;
    }

    const saved = await upsertEntry({
      id: existing?.id,
      scheduleId: targetScheduleId,
      title: title.trim(),
      description: description.trim() || null,
      dayOfWeek,
      startTime,
      endTime,
      location: location.trim() || null,
      instructor: instructor.trim() || null,
      category,
      color,
      recurrenceRule: existing?.recurrenceRule ?? null,
      isAllDay: false,
    });

    setDirty(false);
    showToast(isEditing ? 'Class updated!' : 'Class added!', 'success');
    navigate(`/event/${saved.id}`, { replace: true });
  };

  if (isEditing && existing === undefined) {
    return <p className="text-sm text-[var(--text-muted)]">Loading class...</p>;
  }

  if (isEditing && existing === null) {
    return (
      <NeoCard padding="lg" className="max-w-lg">
        <h1 className="font-display text-xl font-bold">Class not found</h1>
        <NeoLinkButton to="/schedule" variant="secondary" size="sm" className="mt-3">
          Back to Schedule
        </NeoLinkButton>
      </NeoCard>
    );
  }

  return (
    <div className="max-w-2xl space-y-5">
      <header className="flex items-center gap-3">
        <NeoButton variant="secondary" size="sm" onClick={handleBack} aria-label="Go back">
          <ArrowLeft className="h-4 w-4" aria-hidden="true" />
        </NeoButton>
        <h1 className="text-2xl sm:text-3xl font-bold font-display">
          {isEditing ? 'Edit Class' : 'Add Class'}
        </h1>
      </header>

      <NeoCard padding="lg">
        <form onSubmit={handleSubmit} className="space-y-4">
          <NeoInput
            label="Class Name"
            required
            value={title}
            onChange={(e) => {
              setTitle(e.target.value);
              setDirty(true);
              if (errorMsg) setErrorMsg('');
            }}
            placeholder="e.g. CS 201 · Data Structures"
            autoFocus
          />

          <div className="flex flex-col gap-1">
            <span className="text-[13px] font-semibold">Day of Week</span>
            <div className="flex flex-wrap gap-1.5">
              {[1, 2, 3, 4, 5, 6, 7].map((d) => (
                <button
                  key={d}
                  type="button"
                  aria-pressed={dayOfWeek === d}
                  onClick={() => {
                    setDayOfWeek(d);
                    setDirty(true);
                  }}
                  className={`neo-touch-target rounded-xl border-2 border-[var(--outline)] px-3 py-1.5 text-xs font-display font-bold cursor-pointer ${
                    dayOfWeek === d
                      ? 'bg-[var(--coral-cta)] text-white neo-shadow-sm'
                      : 'bg-[var(--bg-subtle)]'
                  }`}
                >
                  {dayName(d).slice(0, 3)}
                </button>
              ))}
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <NeoInput
              label="Start Time"
              type="time"
              required
              value={startTime}
              onChange={(e) => {
                setStartTime(e.target.value);
                setDirty(true);
                if (errorMsg) setErrorMsg('');
              }}
            />
            <NeoInput
              label="End Time"
              type="time"
              required
              value={endTime}
              onChange={(e) => {
                setEndTime(e.target.value);
                setDirty(true);
                if (errorMsg) setErrorMsg('');
              }}
            />
          </div>

          <div className="flex flex-wrap items-center gap-2 text-xs">
            <span className="font-semibold text-[var(--text-muted)]">Quick duration:</span>
            {[
              { label: '1h', mins: 60 },
              { label: '1.5h', mins: 90 },
              { label: '2h', mins: 120 },
              { label: '3h', mins: 180 },
            ].map((preset) => (
              <button
                key={preset.label}
                type="button"
                onClick={() => applyDurationPreset(preset.mins)}
                className="rounded-lg border-2 border-[var(--outline)] bg-[var(--bg-subtle)] px-2.5 py-1 font-display font-bold hover:bg-[var(--yellow-soft)] cursor-pointer"
              >
                {preset.label}
              </button>
            ))}
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <NeoInput
              label="Room / Location (optional)"
              value={location}
              onChange={(e) => {
                setLocation(e.target.value);
                setDirty(true);
              }}
              placeholder="e.g. CCS Room 304"
            />
            <NeoInput
              label="Teacher / Instructor (optional)"
              value={instructor}
              onChange={(e) => {
                setInstructor(e.target.value);
                setDirty(true);
              }}
              placeholder="e.g. Prof. Elena Santos"
            />
          </div>

          <details
            open={moreOpen}
            onToggle={(e) => setMoreOpen(e.currentTarget.open)}
            className="rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-subtle)] p-4"
          >
            <summary className="cursor-pointer font-display text-sm font-bold select-none">
              More options (color, type, notes)
            </summary>
            <div className="mt-4 space-y-4">
              {schedules && schedules.length > 0 && (
                <div className="flex flex-col gap-1">
                  <label htmlFor="entry-schedule" className="text-[13px] font-semibold">
                    Schedule
                  </label>
                  <select
                    id="entry-schedule"
                    value={scheduleId}
                    onChange={(e) => {
                      setScheduleId(e.target.value);
                      setDirty(true);
                    }}
                    className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3.5 py-2.5 text-sm"
                  >
                    {schedules.map((s) => (
                      <option key={s.id} value={s.id}>
                        {s.title}
                      </option>
                    ))}
                  </select>
                </div>
              )}

              <div className="flex flex-col gap-1">
                <span className="text-[13px] font-semibold">Category</span>
                <div className="flex flex-wrap gap-1.5">
                  {CATEGORIES.map((cat) => (
                    <button
                      key={cat}
                      type="button"
                      aria-pressed={category === cat}
                      onClick={() => {
                        setCategory(cat);
                        setDirty(true);
                      }}
                      className={`rounded-xl border-2 border-[var(--outline)] px-3 py-1 text-xs font-display font-bold uppercase cursor-pointer ${
                        category === cat ? 'bg-[var(--yellow)] text-[#1E293B]' : 'bg-[var(--bg-surface)]'
                      }`}
                    >
                      {cat}
                    </button>
                  ))}
                </div>
              </div>

              <div className="flex flex-col gap-1.5">
                <span className="text-[13px] font-semibold">Block Color</span>
                <div className="flex flex-wrap gap-2">
                  {EVENT_PALETTE.map((swatch) => {
                    const hex = argbIntToHex(swatch);
                    const selected = (color >>> 0) === (swatch >>> 0);
                    return (
                      <button
                        key={hex}
                        type="button"
                        aria-label={`Select color ${hex}`}
                        aria-pressed={selected}
                        onClick={() => {
                          setColor(swatch);
                          setDirty(true);
                        }}
                        className={`h-9 w-9 rounded-full border-2 border-[var(--outline)] cursor-pointer transition-transform ${
                          selected ? 'scale-110 ring-3 ring-[var(--outline)] ring-offset-2' : ''
                        }`}
                        style={{ backgroundColor: hex }}
                      />
                    );
                  })}
                </div>
              </div>

              <div className="flex flex-col gap-1">
                <label htmlFor="entry-notes" className="text-[13px] font-semibold">
                  Notes (optional)
                </label>
                <textarea
                  id="entry-notes"
                  rows={2}
                  value={description}
                  onChange={(e) => {
                    setDescription(e.target.value);
                    setDirty(true);
                  }}
                  className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3.5 py-2 text-sm"
                />
              </div>
            </div>
          </details>

          {errorMsg && (
            <p role="alert" className="rounded-xl border-2 border-[var(--danger)] bg-[var(--danger-soft)] px-3.5 py-2 text-sm font-semibold text-[var(--danger)]">
              {errorMsg}
            </p>
          )}

          <div className="flex justify-end gap-2 pt-2">
            <NeoButton variant="secondary" onClick={handleBack}>
              Cancel
            </NeoButton>
            <NeoButton type="submit" variant="primary">
              <Save className="h-4 w-4" aria-hidden="true" /> Save Class
            </NeoButton>
          </div>
        </form>
      </NeoCard>

      <UnsavedChangesDialog
        open={leavePromptOpen}
        onStay={() => setLeavePromptOpen(false)}
        onDiscard={() => {
          setLeavePromptOpen(false);
          navigate(-1);
        }}
      />
    </div>
  );
}
