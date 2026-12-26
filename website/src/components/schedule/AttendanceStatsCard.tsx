import { useLiveQuery } from 'dexie-react-hooks';
import { db } from '../../data/db';
import { computeAttendanceStats } from '../../data/repositories';
import { NeoCard } from '../neo/NeoCard';

interface AttendanceStatsCardProps {
  entryId?: string;
  title?: string;
  hideWhenEmpty?: boolean;
}

export function AttendanceStatsCard({
  entryId,
  title = 'Attendance Summary',
  hideWhenEmpty = false,
}: AttendanceStatsCardProps) {
  const logs = useLiveQuery(async () => {
    if (entryId) {
      return db.attendanceLogs.where('entryId').equals(entryId).toArray();
    }
    const activeSchedules = await db.schedules.filter((s) => s.isActive).toArray();
    if (activeSchedules.length === 0) return [];
    const activeScheduleIds = new Set(activeSchedules.map((s) => s.id));
    const activeEntries = await db.scheduleEntries
      .filter((e) => activeScheduleIds.has(e.scheduleId))
      .toArray();
    if (activeEntries.length === 0) return [];
    const activeEntryIds = new Set(activeEntries.map((e) => e.id));
    return db.attendanceLogs.filter((l) => activeEntryIds.has(l.entryId)).toArray();
  }, [entryId]);

  const stats = computeAttendanceStats(logs ?? []);

  if (hideWhenEmpty && stats.totalLogged === 0 && stats.cancelled === 0) {
    return null;
  }

  return (
    <NeoCard padding="md" className="flex flex-col gap-3">
      <div className="flex items-center justify-between gap-2">
        <h3 className="font-display text-base font-bold">{title}</h3>
        <span className="font-display text-xl font-bold text-[var(--teal-ink)]">
          {stats.totalLogged > 0 ? `${Math.round(stats.attendanceRate)}%` : '—'}
        </span>
      </div>

      <div className="h-3 w-full overflow-hidden rounded-full border-2 border-[var(--outline)] bg-[var(--bg-subtle)]">
        <div
          className="h-full bg-[var(--teal)] transition-all"
          style={{
            width: `${stats.totalLogged > 0 ? Math.min(100, Math.max(0, stats.attendanceRate)) : 0}%`,
          }}
        />
      </div>

      <div className="grid grid-cols-3 gap-2 text-center text-xs">
        <div className="rounded-xl border-2 border-[var(--outline)] bg-[var(--teal-soft)] px-2 py-1.5">
          <p className="font-display font-bold text-sm">{stats.attended}</p>
          <p className="text-[var(--text-muted)]">Present</p>
        </div>
        <div className="rounded-xl border-2 border-[var(--outline)] bg-[var(--danger-soft)] px-2 py-1.5">
          <p className="font-display font-bold text-sm">{stats.absent}</p>
          <p className="text-[var(--text-muted)]">Absent</p>
        </div>
        <div className="rounded-xl border-2 border-[var(--outline)] bg-[var(--yellow-soft)] px-2 py-1.5">
          <p className="font-display font-bold text-sm">{stats.cancelled}</p>
          <p className="text-[var(--text-muted)]">No Class</p>
        </div>
      </div>
    </NeoCard>
  );
}
