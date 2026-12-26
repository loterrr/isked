import { Link } from 'react-router-dom';
import { Clock, MapPin, User, Sparkles, CheckCircle2, CalendarPlus } from 'lucide-react';
import { NeoCard } from '../neo/NeoCard';
import { NeoBadge } from '../neo/NeoBadge';
import { NeoLinkButton } from '../neo/NeoButton';
import { dayName, formatCountdown, formatTimeRange } from '../../domain/timeUtils';
import {
  timeUntilEndMs,
  timeUntilNextMs,
  type ScheduleState,
} from '../../domain/scheduleEngine';
import { argbIntToHex } from '../../domain/colorUtils';

interface NextClassCardProps {
  now: Date;
  state: ScheduleState;
  use24h: boolean;
}

export function NextClassCard({ now, state, use24h }: NextClassCardProps) {
  if (state.currentEvent) {
    const ev = state.currentEvent;
    const remaining = timeUntilEndMs(now, ev) ?? 0;
    return (
      <NeoCard elevation="lg" padding="lg" tone="coral">
        <div className="flex flex-wrap items-center justify-between gap-2 mb-3">
          <NeoBadge tone="coral">Right Now</NeoBadge>
          <span className="font-display text-sm font-bold text-[var(--text-primary)]">
            Ends in {formatCountdown(remaining)}
          </span>
        </div>

        <div className="flex items-start gap-3">
          <span
            className="mt-1.5 h-4 w-4 shrink-0 rounded-full border-2 border-[var(--outline)]"
            style={{ backgroundColor: argbIntToHex(ev.color) }}
            aria-hidden="true"
          />
          <div className="min-w-0 flex-1">
            <h2 className="font-display text-2xl sm:text-3xl font-bold leading-tight">
              <Link to={`/event/${ev.id}`} className="hover:underline">
                {ev.title}
              </Link>
            </h2>
            <div className="mt-2 flex flex-wrap gap-x-4 gap-y-1.5 text-sm font-medium text-[var(--text-muted)]">
              <span className="inline-flex items-center gap-1.5">
                <Clock className="h-4 w-4" aria-hidden="true" />
                {formatTimeRange(ev.startTime, ev.endTime, use24h)}
              </span>
              {ev.location && (
                <span className="inline-flex items-center gap-1.5">
                  <MapPin className="h-4 w-4" aria-hidden="true" />
                  {ev.location}
                </span>
              )}
              {ev.instructor && (
                <span className="inline-flex items-center gap-1.5">
                  <User className="h-4 w-4" aria-hidden="true" />
                  {ev.instructor}
                </span>
              )}
            </div>
          </div>
        </div>
      </NeoCard>
    );
  }

  if (state.nextEvent) {
    const ev = state.nextEvent;
    const until = timeUntilNextMs(now, ev) ?? 0;
    return (
      <NeoCard elevation="lg" padding="lg" tone="yellow">
        <div className="flex flex-wrap items-center justify-between gap-2 mb-3">
          <NeoBadge tone="yellow">Up Next Today</NeoBadge>
          <span className="font-display text-sm font-bold text-[#1E293B] bg-[var(--yellow)] border-2 border-[var(--outline)] rounded-full px-3 py-0.5">
            Starts in {formatCountdown(until)}
          </span>
        </div>

        <h2 className="font-display text-2xl sm:text-3xl font-bold leading-tight">
          <Link to={`/event/${ev.id}`} className="hover:underline">
            {ev.title}
          </Link>
        </h2>
        <div className="mt-2 flex flex-wrap gap-x-4 gap-y-1.5 text-sm font-medium text-[var(--text-muted)]">
          <span className="inline-flex items-center gap-1.5">
            <Clock className="h-4 w-4" aria-hidden="true" />
            {formatTimeRange(ev.startTime, ev.endTime, use24h)}
          </span>
          {ev.location && (
            <span className="inline-flex items-center gap-1.5">
              <MapPin className="h-4 w-4" aria-hidden="true" />
              {ev.location}
            </span>
          )}
        </div>
      </NeoCard>
    );
  }

  if (state.isDoneForToday) {
    return (
      <NeoCard elevation="md" padding="lg" tone="teal">
        <div className="flex items-start justify-between gap-3">
          <div>
            <NeoBadge tone="teal">Done for Today</NeoBadge>
            <h2 className="font-display text-2xl font-bold mt-2">
              {state.completedEvents.length} classes completed today
            </h2>
            {state.nextDayFirstEvent && state.nextDayOfWeek && (
              <p className="text-sm font-medium mt-1">
                Next up on {dayName(state.nextDayOfWeek)}:{' '}
                <strong>{state.nextDayFirstEvent.title}</strong> at{' '}
                {formatTimeRange(
                  state.nextDayFirstEvent.startTime,
                  state.nextDayFirstEvent.endTime,
                  use24h,
                )}
              </p>
            )}
          </div>
          <CheckCircle2 className="h-9 w-9 shrink-0 text-[#1E293B]" aria-hidden="true" />
        </div>
      </NeoCard>
    );
  }

  return (
    <NeoCard elevation="md" padding="lg" tone="default">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <NeoBadge tone="neutral">
            <Sparkles className="h-3 w-3" aria-hidden="true" /> Free Day
          </NeoBadge>
          <h2 className="font-display text-2xl font-bold mt-2">No Classes Today</h2>
          {state.nextDayFirstEvent && state.nextDayOfWeek ? (
            <p className="text-sm text-[var(--text-muted)] mt-1">
              Next class: <strong>{state.nextDayFirstEvent.title}</strong> ({dayName(state.nextDayOfWeek)})
            </p>
          ) : (
            <p className="text-sm text-[var(--text-muted)] mt-1">
              Add a class or check your rotating shift schedule.
            </p>
          )}
        </div>
        <NeoLinkButton to="/event/new" variant="secondary" size="sm">
          <CalendarPlus className="h-4 w-4" aria-hidden="true" /> Add Class
        </NeoLinkButton>
      </div>
    </NeoCard>
  );
}
