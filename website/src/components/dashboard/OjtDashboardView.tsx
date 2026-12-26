import { useMemo } from 'react';
import { Link } from 'react-router-dom';
import {
  Briefcase,
  CheckCircle2,
  Clock,
  MapPin,
  Plus,
  Repeat,
  Settings2,
  UserCheck,
  XCircle,
} from 'lucide-react';
import { logAttendance, logShiftAttendance } from '../../data/repositories';
import {
  computeOjtProgress,
  formatMinutesAsHours,
  getOjtDutyMode,
  getShiftNetMinutes,
} from '../../domain/ojtEngine';
import { resolveShiftForDate } from '../../domain/shiftPatternEngine';
import {
  formatLocalDateKey,
  formatTimeDisplay,
  formatTimeRange,
  getWeekDateKeys,
  isoDayOfWeek,
} from '../../domain/timeUtils';
import type {
  Assignment,
  AttendanceLog,
  AttendanceStatus,
  Schedule,
  ScheduleEntry,
  ShiftPatternSchedule,
} from '../../types/models';
import { NeoBadge } from '../neo/NeoBadge';
import { NeoButton, NeoLinkButton } from '../neo/NeoButton';
import { NeoCard } from '../neo/NeoCard';
import { AssignmentCard } from './AssignmentCard';

interface OjtDashboardViewProps {
  schedule: Schedule;
  entries: ScheduleEntry[];
  attendanceLogs: AttendanceLog[];
  shiftPattern: ShiftPatternSchedule | null;
  assignments: Assignment[];
  now: Date;
  use24h: boolean;
  weekStartsMonday: boolean;
  onOpenTaskModal: () => void;
  onToggleAssignment: (item: Assignment) => void;
  onDeleteAssignment: (id: string) => void;
}

const WEEKDAY_SHORT = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

export function OjtDashboardView({
  schedule,
  entries,
  attendanceLogs,
  shiftPattern,
  assignments,
  now,
  use24h,
  weekStartsMonday,
  onOpenTaskModal,
  onToggleAssignment,
  onDeleteAssignment,
}: OjtDashboardViewProps) {
  const todayYmd = formatLocalDateKey(now);
  const todayDate = useMemo(() => {
    const [y, m, d] = todayYmd.split('-').map((n) => Number.parseInt(n, 10));
    return new Date(y, m - 1, d);
  }, [todayYmd]);
  const todayIso = isoDayOfWeek(todayDate);
  const mode = getOjtDutyMode(schedule);
  const breakMinutes = Math.max(0, schedule.ojtBreakMinutes ?? 0);

  const progress = useMemo(
    () =>
      computeOjtProgress({
        schedule,
        entries,
        attendanceLogs,
        shiftPattern,
        today: todayDate,
      }),
    [schedule, entries, attendanceLogs, shiftPattern, todayDate],
  );

  const todayFixedEntries = useMemo(
    () =>
      entries
        .filter((e) => e.dayOfWeek === todayIso)
        .sort((a, b) => a.startTime.localeCompare(b.startTime)),
    [entries, todayIso],
  );

  const todayRotating = useMemo(
    () => (mode === 'rotating' && shiftPattern ? resolveShiftForDate(shiftPattern, todayYmd) : null),
    [mode, shiftPattern, todayYmd],
  );

  const fixedLogMap = useMemo(() => {
    const map = new Map<string, AttendanceStatus>();
    for (const log of attendanceLogs) {
      map.set(`${log.entryId}|${log.date}`, log.status);
    }
    return map;
  }, [attendanceLogs]);

  const weekKeys = useMemo(
    () => getWeekDateKeys(todayDate, weekStartsMonday),
    [todayDate, weekStartsMonday],
  );

  const radius = 52;
  const circumference = 2 * Math.PI * radius;
  const strokeOffset = circumference * (1 - progress.percentComplete / 100);
  const roundedPct = Math.round(progress.percentComplete);

  const handleFixedPunch = async (entryId: string, status: AttendanceStatus) => {
    await logAttendance(entryId, todayYmd, status);
  };

  const handleRotatingPunch = async (status: AttendanceStatus) => {
    if (!shiftPattern) return;
    const current = shiftPattern.attendanceLogs?.[todayYmd];
    await logShiftAttendance(shiftPattern.id, todayYmd, current === status ? null : status);
  };

  return (
    <div className="space-y-6">
      <div className="grid grid-cols-1 lg:grid-cols-[1.35fr_1fr] gap-5 items-start">
        {/* Bento 1: Circular OJT Hours Ring + Progress Summary */}
        <NeoCard padding="lg" tone="teal" className="space-y-4">
          <p className="text-xs font-bold uppercase tracking-wide text-[#1E293B]/75">
            Hours Progress
          </p>
          <div className="flex flex-wrap items-start justify-between gap-4">
            <div className="flex items-center gap-4">
              <div className="relative h-32 w-32 shrink-0 flex items-center justify-center">
                <svg className="h-32 w-32 -rotate-90" viewBox="0 0 128 128" aria-hidden="true">
                  <circle
                    cx="64"
                    cy="64"
                    r={radius}
                    fill="var(--bg-surface)"
                    stroke="var(--outline)"
                    strokeWidth="10"
                    opacity="0.2"
                  />
                  <circle
                    cx="64"
                    cy="64"
                    r={radius}
                    fill="transparent"
                    stroke="var(--outline)"
                    strokeWidth="10"
                    strokeLinecap="round"
                    strokeDasharray={circumference}
                    strokeDashoffset={strokeOffset}
                  />
                </svg>
                <div className="absolute inset-0 flex flex-col items-center justify-center text-center">
                  <span className="font-display text-2xl font-bold leading-none">{roundedPct}%</span>
                  <span className="text-[11px] font-bold uppercase tracking-wide text-[var(--text-muted)]">
                    Done
                  </span>
                </div>
              </div>

              <div className="space-y-1 min-w-0">
                <div className="flex flex-wrap items-center gap-1.5">
                  <NeoBadge tone="teal">
                    <Briefcase className="h-3 w-3 mr-1" aria-hidden="true" /> OJT Active
                  </NeoBadge>
                  <NeoBadge tone="neutral">
                    {mode === 'rotating' ? 'Rotating' : 'Fixed Weekly'}
                  </NeoBadge>
                </div>
                <h2 className="font-display text-xl sm:text-2xl font-bold leading-tight">
                  {schedule.ojtCompany || schedule.title}
                </h2>
                <p className="text-xs sm:text-sm font-semibold text-[#1E293B]/80">
                  {[schedule.ojtRole, schedule.ojtSupervisor ? `Sup: ${schedule.ojtSupervisor}` : null]
                    .filter(Boolean)
                    .join(' · ')}
                </p>
              </div>
            </div>

            <NeoLinkButton to={`/schedules/${schedule.id}`} variant="secondary" size="sm">
              <Settings2 className="h-4 w-4" aria-hidden="true" /> Edit OJT Info
            </NeoLinkButton>
          </div>

          <div className="grid grid-cols-2 sm:grid-cols-4 gap-2.5">
            <div className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2">
              <p className="text-[11px] font-bold uppercase text-[var(--text-muted)]">Completed</p>
              <p className="font-display text-base font-bold">
                {formatMinutesAsHours(progress.completedMinutes)}
              </p>
            </div>
            <div className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2">
              <p className="text-[11px] font-bold uppercase text-[var(--text-muted)]">Required</p>
              <p className="font-display text-base font-bold">
                {formatMinutesAsHours(progress.requiredMinutes)}
              </p>
            </div>
            <div className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2">
              <p className="text-[11px] font-bold uppercase text-[var(--text-muted)]">Remaining</p>
              <p className="font-display text-base font-bold">
                {formatMinutesAsHours(progress.remainingMinutes)}
              </p>
            </div>
            <div className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2">
              <p className="text-[11px] font-bold uppercase text-[var(--text-muted)]">Est. Finish</p>
              <p className="font-display text-base font-bold">
                {progress.estimatedFinishDate ?? '—'}
              </p>
            </div>
          </div>

          <p className="text-xs font-semibold text-[#1E293B]/80">
            Pace: {formatMinutesAsHours(progress.weeklyCapacityMinutes)}/wk · {progress.attendedDaysCount}{' '}
            duty days logged · {breakMinutes}m lunch / break deducted per shift
          </p>
        </NeoCard>

        {/* Bento 2: Today's Duty Punch Card */}
        <NeoCard padding="lg" className="space-y-4">
          <div className="flex items-center justify-between gap-2">
            <div>
              <p className="text-xs font-bold uppercase tracking-wide text-[var(--text-muted)]">
                Today&apos;s Duty
              </p>
              <h2 className="font-display text-xl font-bold">
                {mode === 'rotating'
                  ? todayRotating
                    ? `${todayRotating.shift.code} · ${todayRotating.shift.label}`
                    : 'No Rotating Shift Today'
                  : todayFixedEntries.length > 0
                    ? `${todayFixedEntries.length} Duty Window${todayFixedEntries.length > 1 ? 's' : ''}`
                    : 'Rest / Off Day'}
              </h2>
            </div>
            {mode === 'rotating' && shiftPattern && (
              <NeoLinkButton to="/schedule/patterns" variant="yellow" size="sm">
                <Repeat className="h-4 w-4" aria-hidden="true" /> Sheet
              </NeoLinkButton>
            )}
          </div>

          {mode === 'rotating' ? (
            todayRotating && !todayRotating.shift.isOff ? (
              (() => {
                const status = shiftPattern?.attendanceLogs?.[todayYmd];
                const netMins = getShiftNetMinutes(
                  todayRotating.shift.startTime,
                  todayRotating.shift.endTime,
                  breakMinutes,
                );
                return (
                  <div className="space-y-3 rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-subtle)] p-3.5">
                    <div className="flex flex-wrap items-center justify-between gap-2 text-xs font-semibold">
                      <span className="inline-flex items-center gap-1">
                        <Clock className="h-3.5 w-3.5" aria-hidden="true" />
                        {formatTimeRange(
                          todayRotating.shift.startTime,
                          todayRotating.shift.endTime,
                          use24h,
                        )}
                      </span>
                      <NeoBadge tone="teal">+{formatMinutesAsHours(netMins)} credit</NeoBadge>
                    </div>
                    <div className="flex flex-wrap gap-2">
                      <NeoButton
                        size="sm"
                        aria-pressed={status === 'attended'}
                        variant={status === 'attended' ? 'teal' : 'secondary'}
                        onClick={() => void handleRotatingPunch('attended')}
                      >
                        <UserCheck className="h-4 w-4" aria-hidden="true" /> Present
                      </NeoButton>
                      <NeoButton
                        size="sm"
                        aria-pressed={status === 'absent'}
                        variant={status === 'absent' ? 'danger' : 'secondary'}
                        onClick={() => void handleRotatingPunch('absent')}
                      >
                        <XCircle className="h-4 w-4" aria-hidden="true" /> Absent
                      </NeoButton>
                      <NeoButton
                        size="sm"
                        aria-pressed={status === 'cancelled'}
                        variant={status === 'cancelled' ? 'yellow' : 'secondary'}
                        onClick={() => void handleRotatingPunch('cancelled')}
                      >
                        Day Off
                      </NeoButton>
                    </div>
                  </div>
                );
              })()
            ) : (
              <NeoCard padding="md" tone="subtle">
                <p className="text-sm text-[var(--text-muted)]">
                  Scheduled rest day today. Enjoy your recovery time or edit an override on the shift sheet.
                </p>
              </NeoCard>
            )
          ) : todayFixedEntries.length === 0 ? (
            <NeoCard padding="md" tone="subtle">
              <p className="text-sm text-[var(--text-muted)]">
                No fixed duty shift scheduled today. Enjoy your off day!
              </p>
            </NeoCard>
          ) : (
            <div className="space-y-3">
              {todayFixedEntries.map((entry) => {
                const status = fixedLogMap.get(`${entry.id}|${todayYmd}`);
                const netMins = getShiftNetMinutes(entry.startTime, entry.endTime, breakMinutes);
                return (
                  <div
                    key={entry.id}
                    className="space-y-2.5 rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-subtle)] p-3.5"
                  >
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <div>
                        <p className="font-display text-sm font-bold">{entry.title}</p>
                        <div className="flex flex-wrap gap-3 text-xs text-[var(--text-muted)] mt-0.5">
                          <span className="inline-flex items-center gap-1">
                            <Clock className="h-3.5 w-3.5" aria-hidden="true" />
                            {formatTimeRange(entry.startTime, entry.endTime, use24h)}
                          </span>
                          {entry.location && (
                            <span className="inline-flex items-center gap-1">
                              <MapPin className="h-3.5 w-3.5" aria-hidden="true" />
                              {entry.location}
                            </span>
                          )}
                        </div>
                      </div>
                      <NeoBadge tone="teal">+{formatMinutesAsHours(netMins)}</NeoBadge>
                    </div>

                    <div className="flex flex-wrap gap-2">
                      <NeoButton
                        size="sm"
                        aria-pressed={status === 'attended'}
                        variant={status === 'attended' ? 'teal' : 'secondary'}
                        onClick={() => void handleFixedPunch(entry.id, 'attended')}
                      >
                        <CheckCircle2 className="h-4 w-4" aria-hidden="true" /> Present
                      </NeoButton>
                      <NeoButton
                        size="sm"
                        aria-pressed={status === 'absent'}
                        variant={status === 'absent' ? 'danger' : 'secondary'}
                        onClick={() => void handleFixedPunch(entry.id, 'absent')}
                      >
                        <XCircle className="h-4 w-4" aria-hidden="true" /> Absent
                      </NeoButton>
                      <NeoButton
                        size="sm"
                        aria-pressed={status === 'cancelled'}
                        variant={status === 'cancelled' ? 'yellow' : 'secondary'}
                        onClick={() => void handleFixedPunch(entry.id, 'cancelled')}
                      >
                        Day Off
                      </NeoButton>
                    </div>
                  </div>
                );
              })}
            </div>
          )}
        </NeoCard>
      </div>

      {/* Bento 3: 7-Day Duty Strip */}
      <NeoCard padding="md" className="space-y-3">
        <div className="flex items-center justify-between gap-2">
          <h2 className="font-display text-lg font-bold">This Week&apos;s Duty Strip</h2>
          <Link to="/schedule" className="text-xs font-display font-bold text-[var(--teal-ink)] hover:underline">
            Full Timetable
          </Link>
        </div>

        <div className="grid grid-cols-2 sm:grid-cols-4 md:grid-cols-7 gap-2">
          {weekKeys.map((ymd) => {
            const [y, m, d] = ymd.split('-').map((n) => Number.parseInt(n, 10));
            const dt = new Date(y, m - 1, d);
            const iso = isoDayOfWeek(dt);
            const isToday = ymd === todayYmd;

            let label = 'OFF';
            let status: AttendanceStatus | undefined;

            if (mode === 'rotating' && shiftPattern) {
              const resolved = resolveShiftForDate(shiftPattern, ymd);
              label = resolved
                ? resolved.shift.isOff
                  ? 'OFF'
                  : `${resolved.shift.code} · ${formatTimeDisplay(resolved.shift.startTime, use24h)}`
                : 'OFF';
              status = shiftPattern.attendanceLogs?.[ymd];
            } else {
              const dayEntries = entries
                .filter((e) => e.dayOfWeek === iso)
                .sort((a, b) => a.startTime.localeCompare(b.startTime));
              if (dayEntries.length > 0) {
                const range = formatTimeRange(dayEntries[0].startTime, dayEntries[0].endTime, use24h);
                label = dayEntries.length > 1 ? `${range} (+${dayEntries.length - 1})` : range;
                status = fixedLogMap.get(`${dayEntries[0].id}|${ymd}`);
              }
            }

            return (
              <div
                key={ymd}
                className={`rounded-xl border-2 px-2.5 py-2 text-xs ${
                  isToday
                    ? 'border-[var(--outline)] bg-[var(--yellow-soft)] neo-shadow-sm'
                    : status === 'attended'
                      ? 'border-[var(--outline)] bg-[var(--teal-soft)]'
                      : status === 'absent'
                        ? 'border-[var(--outline)] bg-[var(--coral-soft)]'
                        : 'border-[var(--border-soft)] bg-[var(--bg-subtle)]'
                }`}
              >
                <div className="flex items-center justify-between font-display font-bold">
                  <span>{WEEKDAY_SHORT[iso]} {d}</span>
                  {status === 'attended' && <span aria-label="Attended">✓</span>}
                  {status === 'absent' && <span aria-label="Absent">✕</span>}
                </div>
                <p className="mt-1 font-semibold text-[11px] truncate">{label}</p>
              </div>
            );
          })}
        </div>
      </NeoCard>

      {/* Bento 4: OJT Tasks & Deliverables */}
      <section aria-labelledby="ojt-deliverables-heading" className="space-y-3">
        <div className="flex items-center justify-between gap-2">
          <h2 id="ojt-deliverables-heading" className="font-display text-xl font-bold">
            OJT Tasks &amp; Deliverables ({assignments.filter((a) => !a.isCompleted).length})
          </h2>
          <NeoButton size="sm" variant="teal" onClick={onOpenTaskModal}>
            <Plus className="h-4 w-4" aria-hidden="true" /> Add Deliverable
          </NeoButton>
        </div>

        {assignments.length === 0 ? (
          <NeoCard padding="md" tone="subtle">
            <p className="text-sm text-[var(--text-muted)]">
              No deliverables yet. Add your weekly reports, supervisor evaluations, or DTR deadlines.
            </p>
          </NeoCard>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
            {assignments.slice(0, 6).map((item) => (
              <AssignmentCard
                key={item.id}
                item={item}
                onToggle={onToggleAssignment}
                onDelete={onDeleteAssignment}
              />
            ))}
          </div>
        )}
      </section>
    </div>
  );
}
