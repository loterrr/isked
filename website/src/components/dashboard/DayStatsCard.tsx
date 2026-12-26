import { NeoCard } from '../neo/NeoCard';
import { formatDurationHm } from '../../domain/timeUtils';
import type { DayStats } from '../../domain/scheduleEngine';

export function DayStatsCard({ stats }: { stats: DayStats }) {
  return (
    <NeoCard padding="md" className="flex flex-col gap-3">
      <h3 className="font-display text-base font-bold">Today&apos;s Summary</h3>
      <div className="grid grid-cols-3 gap-2 text-center">
        <div className="rounded-xl border-2 border-[var(--outline)] bg-[var(--coral-soft)] p-2.5">
          <p className="font-display text-xl font-bold">{stats.classCount}</p>
          <p className="text-xs text-[var(--text-muted)]">Classes</p>
        </div>
        <div className="rounded-xl border-2 border-[var(--outline)] bg-[var(--yellow-soft)] p-2.5">
          <p className="font-display text-xl font-bold">
            {formatDurationHm(stats.scheduledTimeMinutes)}
          </p>
          <p className="text-xs text-[var(--text-muted)]">Class Time</p>
        </div>
        <div className="rounded-xl border-2 border-[var(--outline)] bg-[var(--teal-soft)] p-2.5">
          <p className="font-display text-xl font-bold">
            {formatDurationHm(stats.freeTimeMinutes)}
          </p>
          <p className="text-xs text-[var(--text-muted)]">Breaks</p>
        </div>
      </div>
    </NeoCard>
  );
}
