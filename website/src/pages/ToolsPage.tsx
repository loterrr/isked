import { useMemo } from 'react';
import { useLiveQuery } from 'dexie-react-hooks';
import { ArrowRight, Calculator, Timer, Repeat, CheckSquare } from 'lucide-react';
import { db } from '../data/db';
import { useOperationalSettings } from '../data/useOperationalSettings';
import { calculateGpa } from '../domain/gpaCalculator';
import { getScheduleType } from '../domain/ojtEngine';
import { formatDurationHm } from '../domain/timeUtils';
import { useStudyTimer } from '../state/StudyTimerContext';
import { NeoCard } from '../components/neo/NeoCard';
import { NeoBadge } from '../components/neo/NeoBadge';
import { NeoLinkButton } from '../components/neo/NeoButton';

export function ToolsPage() {
  const { state: timerState, formattedTime } = useStudyTimer();
  const settings = useOperationalSettings();
  const sessions = useLiveQuery(() => db.studySessions.toArray(), []);
  const grades = useLiveQuery(() => db.grades.toArray(), []);
  const assignments = useLiveQuery(() => db.assignments.toArray(), []);
  const shifts = useLiveQuery(() => db.shiftPatterns.toArray(), []);
  const schedules = useLiveQuery(() => db.schedules.toArray(), []);

  const isOjtMode = useMemo(
    () => (schedules ?? []).some((s) => s.isActive && getScheduleType(s) === 'ojt'),
    [schedules],
  );

  const totalStudyMinutes = useMemo(
    () => (sessions ?? []).reduce((sum, s) => sum + s.durationMinutes, 0),
    [sessions],
  );

  const gpaSummary = useMemo(
    () =>
      calculateGpa(
        (grades ?? []).map((g) => ({ grade: g.grade, units: g.units, isPassed: g.isPassed })),
        settings.gpa_scale_type,
      ),
    [grades, settings.gpa_scale_type],
  );

  const pendingTasks = (assignments ?? []).filter((a) => !a.isCompleted).length;
  const activeShifts = (shifts ?? []).filter((s) => s.isActive).length;

  return (
    <div className="space-y-6 max-w-5xl">
      <header>
        <h1 className="text-2xl sm:text-3xl font-bold font-display">
          {isOjtMode ? 'Duty & Focus Tools' : 'Tools'}
        </h1>
        <p className="text-xs sm:text-sm text-[var(--text-muted)]">
          {isOjtMode
            ? 'Focus timer, rotating work shifts, and tasks'
            : 'Study timer, grades & honors, work shifts, and tasks'}
        </p>
      </header>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
        {/* Study Timer Card */}
        <NeoCard padding="lg" className="flex flex-col justify-between gap-4">
          <div className="space-y-3">
            <div className="flex items-center justify-between gap-2">
              <div className="flex items-center gap-2.5">
                <div className="flex h-11 w-11 items-center justify-center rounded-xl border-2 border-[var(--coral)] bg-[var(--coral-soft)]">
                  <Timer className="h-6 w-6 text-[var(--coral)]" aria-hidden="true" />
                </div>
                <NeoBadge tone={timerState.status === 'running' ? 'teal' : 'coral'}>
                  {timerState.status === 'running' ? `ACTIVE · ${formattedTime}` : 'FOCUS TOOL'}
                </NeoBadge>
              </div>
            </div>

            <h2 className="font-display text-2xl font-bold">Study Timer</h2>
            <p className="text-sm text-[var(--text-muted)]">
              Stay focused with timed study sessions, breaks, and a stopwatch.
            </p>
          </div>

          <div className="space-y-3">
            <div className="flex items-center justify-between rounded-xl border-2 border-[var(--border-soft)] bg-[var(--bg-subtle)] px-3.5 py-2.5 text-sm">
              <span className="font-semibold text-[var(--text-muted)]">Total Studied</span>
              <span className="font-display font-bold">{formatDurationHm(totalStudyMinutes)}</span>
            </div>
            <NeoLinkButton
              to={timerState.status !== 'initial' ? '/study-timer/focus' : '/study-timer'}
              variant="primary"
              fullWidth
            >
              <span>{timerState.status !== 'initial' ? 'Open Active Timer' : 'Open Study Timer'}</span>
              <ArrowRight className="h-4 w-4" aria-hidden="true" />
            </NeoLinkButton>
          </div>
        </NeoCard>

        {/* GWA / GPA Calculator Card (hidden in OJT mode) */}
        {!isOjtMode && (
          <NeoCard padding="lg" className="flex flex-col justify-between gap-4">
            <div className="space-y-3">
              <div className="flex items-center justify-between gap-2">
                <div className="flex items-center gap-2.5">
                  <div className="flex h-11 w-11 items-center justify-center rounded-xl border-2 border-[var(--purple)] bg-[var(--purple-soft)]">
                    <Calculator className="h-6 w-6 text-[var(--purple)]" aria-hidden="true" />
                  </div>
                  <NeoBadge tone={gpaSummary.honorsStanding.includes('Cum Laude') ? 'yellow' : 'purple'}>
                    {gpaSummary.honorsStanding.includes('Cum Laude') ? 'HONORS STANDING' : 'ACADEMIC'}
                  </NeoBadge>
                </div>
              </div>

              <h2 className="font-display text-2xl font-bold">Grades & Honors</h2>
              <p className="text-sm text-[var(--text-muted)]">
                Track your course grades, term trends, and honors goals.
              </p>
            </div>

            <div className="space-y-3">
              <div className="flex items-center justify-between rounded-xl border-2 border-[var(--border-soft)] bg-[var(--bg-subtle)] px-3.5 py-2.5 text-sm">
                <span className="font-semibold text-[var(--text-muted)]">
                  {gpaSummary.scaleType === 'philippine' ? 'Current GWA' : 'Current GPA'}
                </span>
                <span className="font-display font-bold">
                  {gpaSummary.totalUnits > 0
                    ? `${gpaSummary.gpa.toFixed(2)} (${gpaSummary.totalUnits} units)`
                    : 'No grades yet'}
                </span>
              </div>
              <NeoLinkButton to="/grades" variant="yellow" fullWidth>
                <span>Open Grade Tracker</span>
                <ArrowRight className="h-4 w-4" aria-hidden="true" />
              </NeoLinkButton>
            </div>
          </NeoCard>
        )}

        {/* Rotating Shift Patterns Card */}
        <NeoCard padding="lg" className="flex flex-col justify-between gap-4">
          <div className="space-y-2">
            <div className="flex items-center gap-2.5">
              <div className="flex h-10 w-10 items-center justify-center rounded-xl border-2 border-[var(--outline)] bg-[var(--yellow-soft)]">
                <Repeat className="h-5 w-5 text-[#1E293B]" aria-hidden="true" />
              </div>
              <NeoBadge tone="yellow">{activeShifts} Active</NeoBadge>
            </div>
            <h2 className="font-display text-xl font-bold">Rotating Work Shifts</h2>
            <p className="text-sm text-[var(--text-muted)]">
              Build repeating shift schedules, edit single days, and export images.
            </p>
          </div>
          <NeoLinkButton to="/schedule/patterns" variant="secondary" fullWidth>
            <span>Open Shift Builder</span>
            <ArrowRight className="h-4 w-4" aria-hidden="true" />
          </NeoLinkButton>
        </NeoCard>

        {/* Deadlines Overview Card */}
        <NeoCard padding="lg" className="flex flex-col justify-between gap-4">
          <div className="space-y-2">
            <div className="flex items-center gap-2.5">
              <div className="flex h-10 w-10 items-center justify-center rounded-xl border-2 border-[var(--outline)] bg-[var(--teal-soft)]">
                <CheckSquare className="h-5 w-5 text-[#1E293B]" aria-hidden="true" />
              </div>
              <NeoBadge tone="teal">{pendingTasks} Pending</NeoBadge>
            </div>
            <h2 className="font-display text-xl font-bold">Tasks & Deadlines</h2>
            <p className="text-sm text-[var(--text-muted)]">
              Keep track of assignments, quizzes, exams, and projects.
            </p>
          </div>
          <NeoLinkButton to="/" variant="secondary" fullWidth>
            <span>Go to Dashboard</span>
            <ArrowRight className="h-4 w-4" aria-hidden="true" />
          </NeoLinkButton>
        </NeoCard>
      </div>
    </div>
  );
}
