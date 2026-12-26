import { Coffee } from 'lucide-react';
import { NeoCard } from '../neo/NeoCard';
import { formatDurationHm, formatTimeRange } from '../../domain/timeUtils';
import type { FreeTimeSlot } from '../../domain/scheduleEngine';

interface FreeTimeCardProps {
  currentFreeSlot: FreeTimeSlot | null;
  upcomingSlots: FreeTimeSlot[];
  use24h: boolean;
}

export function FreeTimeCard({ currentFreeSlot, upcomingSlots, use24h }: FreeTimeCardProps) {
  const slot = currentFreeSlot ?? upcomingSlots[0] ?? null;
  if (!slot) return null;

  return (
    <NeoCard padding="md" tone="teal" elevation="sm" className="flex items-center justify-between gap-3">
      <div className="flex items-center gap-3">
        <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)]">
          <Coffee className="h-5 w-5" aria-hidden="true" />
        </div>
        <div>
          <p className="font-display text-sm font-bold">
            {currentFreeSlot ? 'Free Time Right Now' : 'Next Break'}
          </p>
          <p className="text-xs text-[var(--text-muted)]">
            {formatTimeRange(slot.startTime, slot.endTime, use24h)}
          </p>
        </div>
      </div>
      <span className="font-display text-lg font-bold">
        {formatDurationHm(slot.durationMinutes)}
      </span>
    </NeoCard>
  );
}
