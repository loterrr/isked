import { useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { useLiveQuery } from 'dexie-react-hooks';
import {
  ScanLine,
  Plus,
  CalendarDays,
  Clock,
  MapPin,
  Briefcase,
  ChevronRight,
  ArrowLeft,
  GraduationCap,
} from 'lucide-react';
import { db } from '../data/db';
import {
  deleteAssignment,
  toggleAssignmentCompleted,
} from '../data/repositories';
import { loadSampleSchedule } from '../data/sampleSchedule';
import {
  computeScheduleState,
  detectAllConflicts,
  getCurrentFreeTime,
} from '../domain/scheduleEngine';
import { getScheduleType } from '../domain/ojtEngine';
import { resolveActiveShiftAt } from '../domain/shiftPatternEngine';
import {
  formatLocalDateKey,
  formatTimeRange,
  greeting,
} from '../domain/timeUtils';
import { argbIntToHex } from '../domain/colorUtils';
import { useToast } from '../state/ToastContext';
import { IskedLogo } from '../components/neo/IskedLogo';
import { NeoCard } from '../components/neo/NeoCard';
import { NeoBadge } from '../components/neo/NeoBadge';
import { NeoButton, NeoLinkButton } from '../components/neo/NeoButton';
import { NextClassCard } from '../components/dashboard/NextClassCard';
import { FreeTimeCard } from '../components/dashboard/FreeTimeCard';
import { DayStatsCard } from '../components/dashboard/DayStatsCard';
import { ConflictBanner } from '../components/dashboard/ConflictBanner';
import { ActiveShiftBanner } from '../components/dashboard/ActiveShiftBanner';
import { AssignmentCard } from '../components/dashboard/AssignmentCard';
import { AddAssignmentModal } from '../components/dashboard/AddAssignmentModal';
import { AttendanceSelector } from '../components/schedule/AttendanceSelector';
import { AttendanceStatsCard } from '../components/schedule/AttendanceStatsCard';
import { OjtDashboardView } from '../components/dashboard/OjtDashboardView';
import { ScheduleSetupModal } from '../components/schedule/ScheduleSetupModal';

export function DashboardPage() {
  const { showToast } = useToast();
  const [now, setNow] = useState(() => new Date());
  const [taskModalOpen, setTaskModalOpen] = useState(false);
  const [ojtSetupOpen, setOjtSetupOpen] = useState(false);
  const [welcomeStep, setWelcomeStep] = useState<'root' | 'class'>('root');

  const schedules = useLiveQuery(() => db.schedules.toArray(), []);
  const allEntries = useLiveQuery(() => db.scheduleEntries.toArray(), []);
  const assignments = useLiveQuery(
    () => db.assignments.orderBy('dueDate').toArray(),
    [],
  );
  const shiftPatterns = useLiveQuery(() => db.shiftPatterns.toArray(), []);
  const attendanceLogs = useLiveQuery(() => db.attendanceLogs.toArray(), []);
  const prefs = useLiveQuery(() => db.userPreferences.get(1), []);

  const isLoading =
    schedules === undefined ||
    allEntries === undefined ||
    assignments === undefined ||
    shiftPatterns === undefined ||
    attendanceLogs === undefined;

  const use24h = prefs?.timeFormat === '24h';
  const weekStartsMonday = prefs?.weekStartsMonday ?? true;
  const activeSchedules = useMemo(
    () => (schedules ?? []).filter((s) => s.isActive),
    [schedules],
  );
  const activeScheduleIds = useMemo(
    () => new Set(activeSchedules.map((s) => s.id)),
    [activeSchedules],
  );
  const activeEntries = useMemo(
    () => (allEntries ?? []).filter((e) => activeScheduleIds.has(e.scheduleId)),
    [allEntries, activeScheduleIds],
  );

  const scheduleState = useMemo(
    () => computeScheduleState(now, activeEntries),
    [now, activeEntries],
  );
  const allConflicts = useMemo(
    () => detectAllConflicts(activeEntries),
    [activeEntries],
  );
  const currentFreeSlot = useMemo(
    () => getCurrentFreeTime(now, activeEntries),
    [now, activeEntries],
  );
  const shiftStatus = useMemo(
    () => resolveActiveShiftAt(now, shiftPatterns ?? []),
    [now, shiftPatterns],
  );

  const todayKey = formatLocalDateKey(now);
  const subjects = useMemo(
    () => Array.from(new Set(activeEntries.map((e) => e.title))).sort(),
    [activeEntries],
  );

  const hasAnyData =
    (schedules?.length ?? 0) > 0 ||
    (allEntries?.length ?? 0) > 0 ||
    (shiftPatterns?.length ?? 0) > 0;

  const currentSchedule = activeSchedules[0] ?? null;
  const isOjtMode = getScheduleType(currentSchedule) === 'ojt';

  useEffect(() => {
    const intervalMs = isOjtMode ? 60_000 : 1_000;
    const id = window.setInterval(() => setNow(new Date()), intervalMs);
    return () => window.clearInterval(id);
  }, [isOjtMode]);
  const ojtShiftPattern = useMemo(() => {
    if (!isOjtMode || !currentSchedule?.ojtShiftPatternId) return null;
    return (shiftPatterns ?? []).find((p) => p.id === currentSchedule.ojtShiftPatternId) ?? null;
  }, [isOjtMode, currentSchedule, shiftPatterns]);
  const semesterBadge = currentSchedule
    ? isOjtMode
      ? `OJT · ${currentSchedule.ojtCompany || currentSchedule.title}`
      : [currentSchedule.term, currentSchedule.academicYear].filter(Boolean).join(' · ') ||
        currentSchedule.title
    : 'No active schedule';

  const dateLabel = new Intl.DateTimeFormat('en-US', {
    weekday: 'long',
    month: 'long',
    day: 'numeric',
  }).format(now);

  const handleLoadSample = async () => {
    await loadSampleSchedule();
    showToast('Sample semester loaded with classes, grades & tasks!', 'success');
  };

  if (isLoading) {
    return (
      <div className="space-y-4">
        <div className="h-16 rounded-2xl neo-border bg-[var(--bg-subtle)] animate-pulse" />
        <div className="h-44 rounded-2xl neo-border bg-[var(--bg-subtle)] animate-pulse" />
      </div>
    );
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <header className="flex flex-wrap items-center justify-between gap-4">
        <div className="flex items-center gap-3.5">
          <IskedLogo size={46} className="md:hidden" />
          <div>
            <p className="text-xs sm:text-sm font-semibold text-[var(--text-muted)]">
              {greeting(now)} · {dateLabel}
            </p>
            <h1 className="text-2xl sm:text-3xl font-bold font-display leading-tight">
              {isOjtMode ? 'OJT Dashboard' : 'Dashboard'}
            </h1>
          </div>
        </div>

        {hasAnyData && (
          <div className="flex flex-wrap items-center gap-2">
            <Link
              to="/schedules/manage"
              aria-label={`Switch schedule: ${semesterBadge}`}
              className="inline-flex items-center gap-1.5 rounded-full border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-1 text-xs font-display font-bold hover:bg-[var(--bg-subtle)] transition-colors"
            >
              <span
                className={`h-2 w-2 rounded-full ${isOjtMode ? 'bg-[var(--teal)]' : 'bg-[var(--coral)]'}`}
                aria-hidden="true"
              />
              <span>{semesterBadge}</span>
              <span className="text-[var(--text-muted)]">· Switch</span>
              <ChevronRight className="h-3.5 w-3.5 text-[var(--text-muted)]" aria-hidden="true" />
            </Link>
            <NeoButton size="sm" variant="yellow" onClick={() => setTaskModalOpen(true)}>
              <Plus className="h-4 w-4" aria-hidden="true" /> {isOjtMode ? 'Add Deliverable' : 'Add Task'}
            </NeoButton>
            {!isOjtMode && (
              <NeoLinkButton to="/event/new" size="sm" variant="secondary">
                <Plus className="h-4 w-4" aria-hidden="true" /> Add Class
              </NeoLinkButton>
            )}
          </div>
        )}
      </header>

      {/* First-Run Quick-Start Empty State */}
      {!hasAnyData && (
        <NeoCard elevation="lg" padding="lg" tone="yellow">
          <div className="flex flex-col gap-5">
            <div className="flex items-start justify-between gap-4">
              <div>
                <NeoBadge tone="coral">Works Without Internet · No Account Needed</NeoBadge>
                <h2 className="font-display text-2xl sm:text-3xl font-bold mt-2">
                  Welcome to iSked
                </h2>
                <p className="text-sm text-[#334155] mt-1 max-w-2xl">
                  Choose what you want to track first. Everything stays saved on your device.
                </p>
              </div>
              <IskedLogo size={56} className="hidden sm:block" />
            </div>

            {welcomeStep === 'root' ? (
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <button
                  type="button"
                  onClick={() => setWelcomeStep('class')}
                  className="neo-touch-target flex flex-col items-start gap-2 rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] p-5 text-left neo-shadow-sm hover:bg-[var(--coral-soft)] transition-colors cursor-pointer"
                >
                  <div className="flex items-center gap-2 font-display text-lg font-bold">
                    <GraduationCap className="h-5 w-5 text-[var(--coral-ink)]" aria-hidden="true" />
                    <span>Class Schedule</span>
                  </div>
                  <p className="text-xs sm:text-sm text-[var(--text-muted)]">
                    Weekly classes, rooms, attendance, and tasks.
                  </p>
                </button>

                <button
                  type="button"
                  onClick={() => setOjtSetupOpen(true)}
                  className="neo-touch-target flex flex-col items-start gap-2 rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] p-5 text-left neo-shadow-sm hover:bg-[var(--teal-soft)] transition-colors cursor-pointer"
                >
                  <div className="flex items-center gap-2 font-display text-lg font-bold">
                    <Briefcase className="h-5 w-5 text-[var(--teal-ink)]" aria-hidden="true" />
                    <span>OJT / Internship</span>
                  </div>
                  <p className="text-xs sm:text-sm text-[var(--text-muted)]">
                    Track duty hours, shifts, and internship progress.
                  </p>
                </button>
              </div>
            ) : (
              <div className="space-y-3">
                <div className="flex items-center justify-between gap-2">
                  <p className="font-display text-sm font-bold text-[#1E293B]">
                    How would you like to add your classes?
                  </p>
                  <NeoButton size="sm" variant="secondary" onClick={() => setWelcomeStep('root')}>
                    <ArrowLeft className="h-3.5 w-3.5" aria-hidden="true" /> Back
                  </NeoButton>
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  <Link
                    to="/import"
                    className="neo-touch-target flex flex-col items-start gap-1.5 rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] p-4 text-left neo-shadow-sm hover:bg-[var(--coral-soft)] transition-colors"
                  >
                    <div className="flex items-center gap-2 font-display text-base font-bold">
                      <ScanLine className="h-4 w-4 text-[var(--coral-ink)]" aria-hidden="true" />
                      <span>Scan a photo of my schedule</span>
                    </div>
                    <span className="text-xs font-semibold text-[var(--coral-ink)]">
                      Recommended · Read classes from a screenshot or study load
                    </span>
                  </Link>

                  <Link
                    to="/event/new"
                    className="neo-touch-target flex flex-col items-start gap-1.5 rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] p-4 text-left neo-shadow-sm hover:bg-[var(--bg-subtle)] transition-colors"
                  >
                    <div className="flex items-center gap-2 font-display text-base font-bold">
                      <CalendarDays className="h-4 w-4" aria-hidden="true" />
                      <span>Add classes one by one</span>
                    </div>
                    <span className="text-xs text-[var(--text-muted)]">
                      Enter subject name, day, and time manually
                    </span>
                  </Link>
                </div>
              </div>
            )}

            <div className="flex flex-wrap items-center gap-x-5 gap-y-2 pt-1 text-xs font-semibold text-[#334155]">
              <button
                type="button"
                onClick={handleLoadSample}
                className="underline hover:text-[#1E293B] cursor-pointer"
              >
                Try an example schedule
              </button>
              <Link to="/settings" className="underline hover:text-[#1E293B]">
                Restore a saved backup
              </Link>
            </div>
          </div>
        </NeoCard>
      )}

      {!isOjtMode && shiftStatus && (
        <ActiveShiftBanner now={now} status={shiftStatus} use24h={use24h} />
      )}
      {!isOjtMode && <ConflictBanner conflicts={allConflicts} use24h={use24h} />}

      {isOjtMode && currentSchedule ? (
        <OjtDashboardView
          schedule={currentSchedule}
          entries={activeEntries}
          attendanceLogs={attendanceLogs}
          shiftPattern={ojtShiftPattern}
          assignments={assignments}
          now={now}
          use24h={use24h}
          weekStartsMonday={weekStartsMonday}
          onOpenTaskModal={() => setTaskModalOpen(true)}
          onToggleAssignment={(target) => {
            void toggleAssignmentCompleted(target.id, !target.isCompleted);
          }}
          onDeleteAssignment={(id) => {
            const target = assignments.find((a) => a.id === id);
            void deleteAssignment(id);
            if (target) {
              showToast('Deliverable deleted.', 'info', {
                label: 'Undo',
                onClick: () => {
                  void db.assignments.put(target);
                },
              });
            }
          }}
        />
      ) : (hasAnyData || assignments.length > 0) && (
        <div className="grid grid-cols-1 lg:grid-cols-[1.55fr_1fr] gap-6 items-start">
          {/* Left column: Hero countdown, free slot, today's timeline */}
          <div className="space-y-5">
            <NextClassCard now={now} state={scheduleState} use24h={use24h} />
            <FreeTimeCard
              currentFreeSlot={currentFreeSlot}
              upcomingSlots={scheduleState.freeTimeSlots}
              use24h={use24h}
            />

            <section aria-labelledby="today-timeline-heading" className="space-y-3">
              <div className="flex items-center justify-between gap-2">
                <h2 id="today-timeline-heading" className="font-display text-xl font-bold">
                  Today’s Classes ({scheduleState.todayEvents.length})
                </h2>
                <Link
                  to="/schedule"
                  className="text-xs font-display font-bold text-[var(--coral-ink)] hover:underline"
                >
                  View Weekly Grid
                </Link>
              </div>

              {scheduleState.todayEvents.length === 0 ? (
                <NeoCard padding="md" tone="subtle">
                  <p className="text-sm text-[var(--text-muted)]">
                    No classes scheduled today. Enjoy the breather or open your weekly schedule.
                  </p>
                </NeoCard>
              ) : (
                <div className="space-y-3">
                  {scheduleState.todayEvents.map((ev) => {
                    const isCurrent = scheduleState.currentEvent?.id === ev.id;
                    return (
                      <NeoCard
                        key={ev.id}
                        padding="md"
                        elevation="sm"
                        tone={isCurrent ? 'coral' : 'default'}
                        className="flex flex-col gap-3"
                      >
                        <div className="flex items-start justify-between gap-3">
                          <div className="flex items-start gap-3 min-w-0">
                            <span
                              className="mt-1 h-3.5 w-3.5 shrink-0 rounded-full border-2 border-[var(--outline)]"
                              style={{ backgroundColor: argbIntToHex(ev.color) }}
                              aria-hidden="true"
                            />
                            <div className="min-w-0">
                              <h3 className="font-display text-base sm:text-lg font-bold leading-snug">
                                <Link to={`/event/${ev.id}`} className="hover:underline">
                                  {ev.title}
                                </Link>
                              </h3>
                              <div className="mt-1 flex flex-wrap gap-x-3 gap-y-1 text-xs font-medium text-[var(--text-muted)]">
                                <span className="inline-flex items-center gap-1">
                                  <Clock className="h-3.5 w-3.5" aria-hidden="true" />
                                  {formatTimeRange(ev.startTime, ev.endTime, use24h)}
                                </span>
                                {ev.location && (
                                  <span className="inline-flex items-center gap-1">
                                    <MapPin className="h-3.5 w-3.5" aria-hidden="true" />
                                    {ev.location}
                                  </span>
                                )}
                              </div>
                            </div>
                          </div>
                          {isCurrent && <NeoBadge tone="coral">Now</NeoBadge>}
                        </div>

                        <AttendanceSelector entryId={ev.id} dateStr={todayKey} compact />
                      </NeoCard>
                    );
                  })}
                </div>
              )}
            </section>
          </div>

          {/* Right column: Day stats, attendance overview, deadlines */}
          <div className="space-y-5">
            <DayStatsCard stats={scheduleState.dayStats} />
            <AttendanceStatsCard hideWhenEmpty />

            <section aria-labelledby="deadlines-heading" className="space-y-3">
              <div className="flex items-center justify-between gap-2">
                <h2 id="deadlines-heading" className="font-display text-xl font-bold">
                  Deadlines & Tasks ({assignments.filter((a) => !a.isCompleted).length})
                </h2>
                <NeoButton size="sm" variant="primary" onClick={() => setTaskModalOpen(true)}>
                  <Plus className="h-3.5 w-3.5" aria-hidden="true" /> New
                </NeoButton>
              </div>

              {assignments.length === 0 ? (
                <NeoCard padding="md" tone="subtle">
                  <p className="text-sm text-[var(--text-muted)]">
                    No assignments, exams, or quizzes added yet.
                  </p>
                </NeoCard>
              ) : (
                <div className="space-y-2.5">
                  {assignments.map((item) => (
                    <AssignmentCard
                      key={item.id}
                      item={item}
                      onToggle={(target) => {
                        void toggleAssignmentCompleted(target.id, !target.isCompleted);
                      }}
                      onDelete={() => {
                        void deleteAssignment(item.id);
                        showToast('Task deleted.', 'info', {
                          label: 'Undo',
                          onClick: () => {
                            void db.assignments.put(item);
                          },
                        });
                      }}
                    />
                  ))}
                </div>
              )}
            </section>
          </div>
        </div>
      )}

      <AddAssignmentModal
        open={taskModalOpen}
        onClose={() => setTaskModalOpen(false)}
        subjects={subjects}
        activeScheduleId={currentSchedule?.id ?? null}
      />
      <ScheduleSetupModal
        open={ojtSetupOpen}
        initialType="ojt"
        onClose={() => setOjtSetupOpen(false)}
        onCreated={(_id, type) => {
          showToast(
            type === 'ojt' ? 'OJT mode activated!' : 'Class schedule created.',
            'success',
          );
        }}
      />
    </div>
  );
}
