import { useEffect, useMemo, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import { useLiveQuery } from 'dexie-react-hooks';
import {
  Calendar,
  List,
  Plus,
  Download,
  FolderCog,
  Repeat,
  MoreHorizontal,
} from 'lucide-react';
import { db } from '../data/db';
import { detectAllConflicts } from '../domain/scheduleEngine';
import { getScheduleType } from '../domain/ojtEngine';
import { expandPatternEntriesForWeek } from '../domain/shiftPatternEngine';
import { formatLocalDateKey, getWeekDateKeys } from '../domain/timeUtils';
import type { ScheduleViewType } from '../types/models';
import { NeoTabs } from '../components/neo/NeoTabs';
import { NeoButton, NeoLinkButton } from '../components/neo/NeoButton';
import { NeoCard } from '../components/neo/NeoCard';
import { EmptyState } from '../components/neo/EmptyState';
import { ConflictBanner } from '../components/dashboard/ConflictBanner';
import { WeeklyTimetableGrid } from '../components/schedule/WeeklyTimetableGrid';
import { DailyTimeline } from '../components/schedule/DailyTimeline';
import { ExportPosterModal } from '../components/schedule/ExportPosterModal';

export function SchedulePage() {
  const schedules = useLiveQuery(() => db.schedules.toArray(), []);
  const allEntries = useLiveQuery(() => db.scheduleEntries.toArray(), []);
  const shiftPatterns = useLiveQuery(() => db.shiftPatterns.toArray(), []);
  const prefs = useLiveQuery(() => db.userPreferences.get(1), []);

  const [userView, setUserView] = useState<ScheduleViewType | null>(null);
  const [posterOpen, setPosterOpen] = useState(false);
  const [moreOpen, setMoreOpen] = useState(false);
  const moreMenuRef = useRef<HTMLDivElement>(null);
  const [todayKey, setTodayKey] = useState(() => formatLocalDateKey(new Date()));

  useEffect(() => {
    const id = window.setInterval(() => {
      setTodayKey(formatLocalDateKey(new Date()));
    }, 60_000);
    return () => window.clearInterval(id);
  }, []);

  useEffect(() => {
    if (!moreOpen) return;
    const handlePointerDown = (event: MouseEvent) => {
      if (moreMenuRef.current && !moreMenuRef.current.contains(event.target as Node)) {
        setMoreOpen(false);
      }
    };
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        setMoreOpen(false);
      }
    };
    document.addEventListener('mousedown', handlePointerDown);
    document.addEventListener('keydown', handleKeyDown);
    return () => {
      document.removeEventListener('mousedown', handlePointerDown);
      document.removeEventListener('keydown', handleKeyDown);
    };
  }, [moreOpen]);
  const view: ScheduleViewType =
    userView ?? (prefs?.defaultScheduleView === 'day' ? 'day' : 'week');

  const use24h = prefs?.timeFormat === '24h';
  const weekStartsMonday = prefs?.weekStartsMonday ?? true;

  const activeSchedules = useMemo(
    () => (schedules ?? []).filter((s) => s.isActive),
    [schedules],
  );
  const activeIds = useMemo(() => new Set(activeSchedules.map((s) => s.id)), [activeSchedules]);
  const activeClassEntries = useMemo(
    () => (allEntries ?? []).filter((e) => activeIds.has(e.scheduleId)),
    [allEntries, activeIds],
  );

  const weekShiftEntries = useMemo(() => {
    const [y, m, d] = todayKey.split('-').map((n) => Number.parseInt(n, 10));
    return expandPatternEntriesForWeek(
      shiftPatterns ?? [],
      getWeekDateKeys(new Date(y, m - 1, d), weekStartsMonday),
    );
  }, [shiftPatterns, weekStartsMonday, todayKey]);

  const combinedEntries = useMemo(
    () => [...activeClassEntries, ...weekShiftEntries],
    [activeClassEntries, weekShiftEntries],
  );

  const conflicts = useMemo(
    () => detectAllConflicts(activeClassEntries),
    [activeClassEntries],
  );

  const isLoading = schedules === undefined || allEntries === undefined || shiftPatterns === undefined;

  const isOjtMode = activeSchedules.some((s) => getScheduleType(s) === 'ojt');
  const scheduleTitle = activeSchedules[0]?.title ?? (isOjtMode ? 'OJT Schedule' : 'Weekly Schedule');

  return (
    <div className="space-y-3">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl sm:text-3xl font-bold font-display">
            {isOjtMode ? 'Duty Timetable' : 'Schedule'}
          </h1>
          <p className="text-xs sm:text-sm text-[var(--text-muted)]">
            {activeSchedules.length > 0
              ? `${scheduleTitle} · ${activeClassEntries.length} ${isOjtMode ? 'duty shifts' : 'classes'}`
              : 'Manage your weekly classes and rotating shifts'}
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <NeoTabs<ScheduleViewType>
            value={view}
            onChange={setUserView}
            ariaLabel="Schedule view mode"
            items={[
              { id: 'week', label: 'Week', icon: <Calendar className="h-4 w-4" aria-hidden="true" /> },
              { id: 'day', label: 'Day', icon: <List className="h-4 w-4" aria-hidden="true" /> },
            ]}
          />
          <NeoLinkButton to="/event/new" variant="primary" size="sm">
            <Plus className="h-4 w-4" aria-hidden="true" /> {isOjtMode ? 'Add Duty' : 'Add Class'}
          </NeoLinkButton>
          <div className="relative" ref={moreMenuRef}>
            <NeoButton
              variant="secondary"
              size="sm"
              aria-haspopup="menu"
              aria-expanded={moreOpen}
              onClick={() => setMoreOpen((prev) => !prev)}
            >
              <MoreHorizontal className="h-4 w-4" aria-hidden="true" /> More
            </NeoButton>
            {moreOpen && (
              <div
                role="menu"
                aria-label="More schedule actions"
                className="absolute right-0 mt-2 w-56 rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] p-1.5 neo-shadow-md z-30 flex flex-col gap-1"
              >
                <button
                  type="button"
                  role="menuitem"
                  disabled={combinedEntries.length === 0}
                  onClick={() => {
                    setMoreOpen(false);
                    setPosterOpen(true);
                  }}
                  className="neo-touch-target flex w-full items-center gap-2 rounded-xl px-3 py-2 text-left font-display text-xs font-bold text-[var(--text-primary)] hover:bg-[var(--bg-subtle)] disabled:opacity-45 disabled:cursor-not-allowed cursor-pointer"
                >
                  <Download className="h-4 w-4 shrink-0" aria-hidden="true" />
                  <span>Save as Image</span>
                </button>
                <Link
                  to="/schedules/manage"
                  role="menuitem"
                  onClick={() => setMoreOpen(false)}
                  className="neo-touch-target flex w-full items-center gap-2 rounded-xl px-3 py-2 font-display text-xs font-bold text-[var(--text-primary)] hover:bg-[var(--bg-subtle)]"
                >
                  <FolderCog className="h-4 w-4 shrink-0" aria-hidden="true" />
                  <span>Switch Schedule</span>
                </Link>
                <Link
                  to="/schedule/patterns"
                  role="menuitem"
                  onClick={() => setMoreOpen(false)}
                  className="neo-touch-target flex w-full items-center gap-2 rounded-xl px-3 py-2 font-display text-xs font-bold text-[var(--text-primary)] hover:bg-[var(--bg-subtle)]"
                >
                  <Repeat className="h-4 w-4 shrink-0" aria-hidden="true" />
                  <span>Rotating Work Shifts</span>
                </Link>
              </div>
            )}
          </div>
        </div>
      </header>

      <ConflictBanner conflicts={conflicts} use24h={use24h} />

      {weekShiftEntries.length > 0 && (
        <NeoCard padding="sm" tone="teal" className="flex flex-wrap items-center justify-between gap-2 px-3 py-1.5 text-xs">
          <span className="font-semibold">
            Showing {weekShiftEntries.length} active rotating shift blocks for this week alongside your classes.
          </span>
          <Link to="/schedule/patterns" className="font-display font-bold underline">
            Open Multi-Month Sheet
          </Link>
        </NeoCard>
      )}

      {isLoading ? (
        <div className="h-96 rounded-2xl neo-border bg-[var(--bg-subtle)] animate-pulse" />
      ) : combinedEntries.length === 0 ? (
        <EmptyState
          icon={<Calendar className="h-7 w-7" aria-hidden="true" />}
          title="No Classes or Shifts Yet"
          subtitle="Add a class manually, scan a study load, or create a repeating N-day shift schedule."
        >
          <div className="flex flex-wrap justify-center gap-2 pt-1">
            <NeoLinkButton to="/event/new" variant="primary">
              Add First Class
            </NeoLinkButton>
            <NeoLinkButton to="/schedule/patterns" variant="yellow">
              Build Shift Pattern
            </NeoLinkButton>
          </div>
        </EmptyState>
      ) : view === 'week' ? (
        <WeeklyTimetableGrid
          entries={combinedEntries}
          use24h={use24h}
          weekStartsMonday={weekStartsMonday}
        />
      ) : (
        <DailyTimeline
          entries={combinedEntries}
          use24h={use24h}
          weekStartsMonday={weekStartsMonday}
        />
      )}

      <ExportPosterModal
        open={posterOpen}
        onClose={() => setPosterOpen(false)}
        entries={combinedEntries}
        scheduleTitle={scheduleTitle}
        use24h={use24h}
      />
    </div>
  );
}
