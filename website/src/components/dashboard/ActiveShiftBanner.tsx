import { Link } from 'react-router-dom';
import { Repeat, ArrowRight } from 'lucide-react';
import { NeoCard } from '../neo/NeoCard';
import { NeoBadge } from '../neo/NeoBadge';
import { formatCountdown, formatTimeRange } from '../../domain/timeUtils';
import type { ActiveShiftStatus } from '../../domain/shiftPatternEngine';

interface ActiveShiftBannerProps {
  now: Date;
  status: ActiveShiftStatus;
  use24h: boolean;
}

export function ActiveShiftBanner({ now, status, use24h }: ActiveShiftBannerProps) {
  const { schedule, todayResolved, current, upcomingToday, nextWorking } = status;

  return (
    <NeoCard padding="md" elevation="sm" className="flex flex-wrap items-center justify-between gap-3">
      <div className="flex items-center gap-3 min-w-0">
        <div
          className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl border-2 border-[#1E293B] font-display text-lg font-bold text-[#1E293B]"
          style={{
            backgroundColor: current?.shift.color ?? todayResolved?.shift.color ?? '#E2E8F0',
          }}
        >
          {current?.shift.code ?? todayResolved?.shift.code ?? <Repeat className="h-5 w-5" />}
        </div>

        <div className="min-w-0">
          <div className="flex flex-wrap items-center gap-2">
            <NeoBadge tone={current ? 'teal' : 'neutral'}>
              {current
                ? current.isCarryOver
                  ? 'Overnight Shift Active'
                  : 'On Shift Now'
                : upcomingToday
                  ? 'Shift Later Today'
                  : 'Shift Off Today'}
            </NeoBadge>
            <span className="text-xs font-semibold text-[var(--text-muted)] truncate">
              {schedule.title}
            </span>
          </div>

          <p className="font-display font-bold text-base mt-1">
            {current ? (
              <>
                {current.shift.label} ({formatTimeRange(current.shift.startTime, current.shift.endTime, use24h)}) · Ends in{' '}
                {formatCountdown(current.endAt.getTime() - now.getTime())}
              </>
            ) : upcomingToday ? (
              <>
                {upcomingToday.shift.label} ({formatTimeRange(upcomingToday.shift.startTime, upcomingToday.shift.endTime, use24h)}) · Starts in{' '}
                {formatCountdown(upcomingToday.startAt.getTime() - now.getTime())}
              </>
            ) : nextWorking ? (
              <>
                Rest Day · Next shift: {nextWorking.shift.label} ({nextWorking.shift.code}) on {nextWorking.date}
              </>
            ) : (
              'Outside shift date range'
            )}
          </p>
        </div>
      </div>

      <Link
        to="/schedule/patterns"
        className="inline-flex items-center gap-1.5 rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-subtle)] px-3 py-1.5 text-xs font-display font-bold hover:bg-[var(--yellow-soft)]"
      >
        <span>Full Sheet</span>
        <ArrowRight className="h-3.5 w-3.5" aria-hidden="true" />
      </Link>
    </NeoCard>
  );
}
