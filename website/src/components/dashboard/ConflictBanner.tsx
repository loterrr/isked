import { AlertTriangle } from 'lucide-react';
import { NeoCard } from '../neo/NeoCard';
import { dayNameShort, formatTimeRange } from '../../domain/timeUtils';
import type { ScheduleConflict } from '../../domain/scheduleEngine';

interface ConflictBannerProps {
  conflicts: ScheduleConflict[];
  use24h?: boolean;
}

export function ConflictBanner({ conflicts, use24h = false }: ConflictBannerProps) {
  if (conflicts.length === 0) return null;

  return (
    <NeoCard
      padding="md"
      elevation="sm"
      tone="danger"
      className="border-[var(--outline)] flex items-start gap-3"
      role="alert"
    >
      <AlertTriangle className="h-5 w-5 shrink-0 text-[var(--danger)] mt-0.5" aria-hidden="true" />
      <div className="min-w-0 flex-1 text-sm">
        <p className="font-display font-bold">
          {conflicts.length} schedule {conflicts.length === 1 ? 'conflict' : 'conflicts'} detected
        </p>
        <ul className="mt-1 space-y-1 text-xs text-[var(--text-primary)]">
          {conflicts.slice(0, 3).map((c) => (
            <li key={`${c.eventA.id}-${c.eventB.id}`}>
              <strong>{dayNameShort(c.eventA.dayOfWeek)}</strong>: {c.eventA.title} (
              {formatTimeRange(c.eventA.startTime, c.eventA.endTime, use24h)}) overlaps{' '}
              {c.eventB.title} by {c.overlapMinutes}m
            </li>
          ))}
        </ul>
      </div>
    </NeoCard>
  );
}
