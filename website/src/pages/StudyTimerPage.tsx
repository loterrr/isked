import { useMemo, useState } from 'react';
import { useLiveQuery } from 'dexie-react-hooks';
import {
  ArrowLeft,
  Maximize2,
  Pause,
  Play,
  Plus,
  RotateCcw,
  Save,
  Trash2,
  Volume2,
} from 'lucide-react';
import { db } from '../data/db';
import { deleteStudySession } from '../data/repositories';
import { formatDurationHm } from '../domain/timeUtils';
import { previewChime } from '../services/audioChimeService';
import { useStudyTimer } from '../state/StudyTimerContext';
import { useToast } from '../state/ToastContext';
import type { StudyTimerMode } from '../types/models';
import { NeoButton, NeoLinkButton } from '../components/neo/NeoButton';
import { NeoCard } from '../components/neo/NeoCard';
import { NeoBadge } from '../components/neo/NeoBadge';

const MODES: Array<{ id: StudyTimerMode; label: string }> = [
  { id: 'pomodoro25', label: '25-Min Focus' },
  { id: 'deepFocus50', label: '50-Min Focus' },
  { id: 'custom', label: 'Custom' },
  { id: 'shortBreak5', label: '5-Min Break' },
  { id: 'longBreak15', label: '15-Min Break' },
  { id: 'stopwatch', label: 'Stopwatch' },
];

export function StudyTimerPage() {
  const { showToast } = useToast();
  const {
    state,
    formattedTime,
    progress,
    selectSubject,
    setMode,
    setCustomMinutes,
    addMinutes,
    start,
    pause,
    reset,
    endEarlyAndSave,
    retryCompletedSession,
  } = useStudyTimer();

  const entries = useLiveQuery(() => db.scheduleEntries.toArray(), []);
  const sessions = useLiveQuery(() => db.studySessions.toArray(), []);
  const [customMinsInput, setCustomMinsInput] = useState('30');

  const sortedSessions = useMemo(
    () => [...(sessions ?? [])].sort((a, b) => b.completedAt.localeCompare(a.completedAt)),
    [sessions],
  );
  const subjects = useMemo(() => {
    const names = new Set<string>(['General Study']);
    for (const e of entries ?? []) names.add(e.title);
    return Array.from(names);
  }, [entries]);

  const totalMinutes = useMemo(
    () => sortedSessions.reduce((sum, s) => sum + s.durationMinutes, 0),
    [sortedSessions],
  );

  const lockedControls =
    state.status === 'running' ||
    state.status === 'paused' ||
    state.isSavingSession ||
    state.sessionSaveFailed;

  const radius = 92;
  const circumference = 2 * Math.PI * radius;
  const dashOffset = circumference * (1 - Math.min(1, Math.max(0, progress)));

  return (
    <div className="space-y-6 max-w-5xl">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-3">
          <NeoLinkButton to="/tools" variant="secondary" size="sm" aria-label="Back to tools">
            <ArrowLeft className="h-4 w-4" aria-hidden="true" />
          </NeoLinkButton>
          <div>
            <h1 className="text-2xl sm:text-3xl font-bold font-display">Study Timer</h1>
            <p className="text-xs sm:text-sm text-[var(--text-muted)]">
              Focus timer, breaks, stopwatch, and study history
            </p>
          </div>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <NeoButton size="sm" variant="secondary" onClick={previewChime}>
            <Volume2 className="h-4 w-4" aria-hidden="true" /> Test Alert Sound
          </NeoButton>
          <NeoLinkButton to="/study-timer/focus" size="sm" variant="yellow">
            <Maximize2 className="h-4 w-4" aria-hidden="true" /> Distraction-Free Mode
          </NeoLinkButton>
        </div>
      </header>

      {state.sessionSaveFailed && (
        <NeoCard padding="md" tone="danger" className="flex flex-wrap items-center justify-between gap-3" role="alert">
          <p className="text-sm font-bold text-[var(--danger)]">
            Last completed session failed to save to IndexedDB. Retry before resetting.
          </p>
          <NeoButton size="sm" variant="danger" onClick={() => void retryCompletedSession()}>
            Retry Save
          </NeoButton>
        </NeoCard>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-[1.2fr_1fr] gap-6 items-start">
        {/* Timer Main Card */}
        <NeoCard elevation="lg" padding="lg" className="flex flex-col items-center gap-5">
          {/* Mode selector pills */}
          <div className="flex flex-wrap justify-center gap-1.5" role="group" aria-label="Timer mode">
            {MODES.map((m) => (
              <button
                key={m.id}
                type="button"
                aria-pressed={state.mode === m.id}
                disabled={lockedControls}
                onClick={() => setMode(m.id)}
                className={`rounded-xl border-2 border-[var(--outline)] px-3 py-1.5 font-display text-xs font-bold cursor-pointer disabled:opacity-50 ${
                  state.mode === m.id ? 'bg-[var(--coral-cta)] text-white neo-shadow-sm' : 'bg-[var(--bg-subtle)]'
                }`}
              >
                {m.label}
              </button>
            ))}
          </div>

          {state.mode === 'custom' && (
            <div className="flex items-center gap-2">
              <label htmlFor="custom-minutes" className="text-xs font-semibold">
                Minutes (1–180):
              </label>
              <input
                id="custom-minutes"
                type="number"
                min={1}
                max={180}
                disabled={lockedControls}
                value={customMinsInput}
                onChange={(e) => setCustomMinsInput(e.target.value)}
                className="w-20 rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-2.5 py-1 text-sm font-bold"
              />
              <NeoButton
                size="sm"
                variant="secondary"
                disabled={lockedControls}
                onClick={() => {
                  const parsed = Number.parseInt(customMinsInput, 10);
                  if (!Number.isFinite(parsed) || parsed < 1 || parsed > 180) {
                    showToast('Enter between 1 and 180 minutes.', 'error');
                    return;
                  }
                  setCustomMinutes(parsed);
                  setCustomMinsInput(String(parsed));
                }}
              >
                Set
              </NeoButton>
            </div>
          )}

          {/* Circular Progress Dial */}
          <div className="relative flex items-center justify-center">
            <svg width="220" height="220" viewBox="0 0 220 220" aria-hidden="true">
              <circle
                cx="110"
                cy="110"
                r={radius}
                fill="var(--bg-subtle)"
                stroke="var(--outline)"
                strokeWidth="12"
              />
              <circle
                cx="110"
                cy="110"
                r={radius}
                fill="none"
                stroke="var(--coral)"
                strokeWidth="12"
                strokeLinecap="round"
                strokeDasharray={circumference}
                strokeDashoffset={dashOffset}
                transform="rotate(-90 110 110)"
              />
            </svg>
            <div className="absolute inset-0 flex flex-col items-center justify-center text-center px-6">
              <NeoBadge tone={state.status === 'running' ? 'teal' : 'neutral'}>
                {state.status.toUpperCase()}
              </NeoBadge>
              <span className="font-display text-4xl sm:text-5xl font-bold mt-2 tabular-nums">
                {formattedTime}
              </span>
              <span className="text-xs font-semibold text-[var(--text-muted)] truncate max-w-[160px] mt-1">
                {state.selectedSubject}
              </span>
            </div>
          </div>

          {/* Subject tag selector */}
          <div className="w-full max-w-sm flex flex-col gap-1">
            <label htmlFor="timer-subject" className="text-xs font-semibold">
              What are you studying?
            </label>
            <select
              id="timer-subject"
              disabled={lockedControls}
              value={state.selectedSubject}
              onChange={(e) => {
                const chosen = e.target.value;
                const matched = (entries ?? []).find((item) => item.title === chosen);
                selectSubject(chosen, { entryId: matched?.id ?? null });
              }}
              className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2 text-sm font-semibold disabled:opacity-50"
            >
              {subjects.map((sub) => (
                <option key={sub} value={sub}>
                  {sub}
                </option>
              ))}
            </select>
          </div>

          {/* Action buttons */}
          <div className="flex flex-wrap justify-center gap-2">
            {state.status === 'running' ? (
              <NeoButton variant="yellow" onClick={pause}>
                <Pause className="h-4 w-4" aria-hidden="true" /> Pause
              </NeoButton>
            ) : (
              <NeoButton variant="primary" onClick={start}>
                <Play className="h-4 w-4" aria-hidden="true" />{' '}
                {state.status === 'paused' ? 'Resume' : 'Start'}
              </NeoButton>
            )}

            {state.mode !== 'stopwatch' && state.status !== 'completed' && (
              <NeoButton variant="secondary" onClick={() => addMinutes(5)}>
                <Plus className="h-4 w-4" aria-hidden="true" /> 5m
              </NeoButton>
            )}

            {(state.status === 'running' || state.status === 'paused') && (
              <NeoButton
                variant="teal"
                onClick={async () => {
                  try {
                    const saved = await endEarlyAndSave();
                    showToast(
                      saved
                        ? 'Study session saved!'
                        : 'Timer ended (under 1 min or break — not logged).',
                      saved ? 'success' : 'info',
                    );
                  } catch (err) {
                    showToast(err instanceof Error ? err.message : 'Save failed', 'error');
                  }
                }}
              >
                <Save className="h-4 w-4" aria-hidden="true" /> Finish & Save
              </NeoButton>
            )}

            <NeoButton variant="ghost" onClick={reset}>
              <RotateCcw className="h-4 w-4" aria-hidden="true" /> Reset
            </NeoButton>
          </div>
        </NeoCard>

        {/* History column */}
        <div className="space-y-4">
          <NeoCard padding="md" tone="teal" className="flex items-center justify-between">
            <div>
              <p className="text-xs font-bold uppercase">Total Logged Study</p>
              <p className="font-display text-2xl font-bold">{formatDurationHm(totalMinutes)}</p>
            </div>
            <NeoBadge tone="neutral">
              {sortedSessions.length} {sortedSessions.length === 1 ? 'Session' : 'Sessions'}
            </NeoBadge>
          </NeoCard>

          <NeoCard padding="md" className="space-y-3">
            <h2 className="font-display text-lg font-bold">Recent Focus Sessions</h2>
            {sortedSessions.length === 0 ? (
              <p className="text-sm text-[var(--text-muted)]">
                Complete or finish a focus timer to log study minutes here.
              </p>
            ) : (
              <ul className="space-y-2 max-h-[360px] overflow-auto pr-1">
                {sortedSessions.slice(0, 20).map((s) => (
                  <li
                    key={s.id}
                    className="flex items-center justify-between gap-2 rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-subtle)] px-3 py-2 text-xs"
                  >
                    <div className="min-w-0">
                      <p className="font-display font-bold truncate">{s.subjectTitle}</p>
                      <p className="text-[var(--text-muted)]">
                        {s.durationMinutes} min · {new Date(s.completedAt).toLocaleString()}
                      </p>
                    </div>
                    <button
                      type="button"
                      aria-label={`Delete ${s.subjectTitle} session`}
                      onClick={() => {
                        void deleteStudySession(s.id);
                        showToast('Study session deleted.', 'info', {
                          label: 'Undo',
                          onClick: () => {
                            void db.studySessions.put(s);
                          },
                        });
                      }}
                      className="neo-touch-target rounded-lg p-1 text-[var(--danger)] hover:bg-[var(--danger-soft)] cursor-pointer"
                    >
                      <Trash2 className="h-3.5 w-3.5" aria-hidden="true" />
                    </button>
                  </li>
                ))}
              </ul>
            )}
          </NeoCard>
        </div>
      </div>
    </div>
  );
}
