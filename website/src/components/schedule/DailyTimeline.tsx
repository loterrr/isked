import { useState } from 'react';
import { Link } from 'react-router-dom';
import { Clock, MapPin, User } from 'lucide-react';
import type { ScheduleEntry } from '../../types/models';
import { argbIntToHex } from '../../domain/colorUtils';
import {
  dayName,
  dayNameShort,
  formatTimeRange,
  getWeekDateKeys,
  isoDayOfWeek,
  timeStringToMinutes,
} from '../../domain/timeUtils';
import { NeoCard } from '../neo/NeoCard';
import { NeoBadge } from '../neo/NeoBadge';
import { AttendanceSelector } from './AttendanceSelector';

interface DailyTimelineProps {
  entries: ScheduleEntry[];
  use24h: boolean;
  weekStartsMonday: boolean;
}

export function DailyTimeline({ entries, use24h, weekStartsMonday }: DailyTimelineProps) {
  const [selectedDay, setSelectedDay] = useState<number>(() => isoDayOfWeek(new Date()));

  const weekDates = getWeekDateKeys(new Date(), weekStartsMonday);
  const daysOrder = weekStartsMonday ? [1, 2, 3, 4, 5, 6, 7] : [7, 1, 2, 3, 4, 5, 6];
  const selectedIdx = daysOrder.indexOf(selectedDay);
  const selectedDateKey = weekDates[selectedIdx >= 0 ? selectedIdx : 0];

  const dayEvents = entries
    .filter((e) => e.dayOfWeek === selectedDay)
    .sort((a, b) => timeStringToMinutes(a.startTime) - timeStringToMinutes(b.startTime));

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap gap-2" role="group" aria-label="Select weekday">
        {daysOrder.map((dow) => {
          const count = entries.filter((e) => e.dayOfWeek === dow).length;
          const active = selectedDay === dow;
          return (
            <button
              key={dow}
              type="button"
              aria-pressed={active}
              onClick={() => setSelectedDay(dow)}
              className={`neo-touch-target inline-flex items-center gap-1.5 rounded-xl border-2 border-[var(--outline)] px-3.5 py-2 font-display text-xs sm:text-sm font-bold cursor-pointer ${
                active
                  ? 'bg-[var(--coral-cta)] text-white neo-shadow-sm'
                  : 'bg-[var(--bg-surface)] hover:bg-[var(--bg-subtle)]'
              }`}
            >
              <span>{dayNameShort(dow)}</span>
              {count > 0 && (
                <span className="rounded-full bg-black/15 px-1.5 py-0.5 text-[10px]">
                  {count}
                </span>
              )}
            </button>
          );
        })}
      </div>

      <h2 className="font-display text-lg font-bold">
        {dayName(selectedDay)} ({dayEvents.length})
      </h2>

      {dayEvents.length === 0 ? (
        <NeoCard padding="md" tone="subtle">
          <p className="text-sm text-[var(--text-muted)]">
            No classes or shifts scheduled on {dayName(selectedDay)}.
          </p>
        </NeoCard>
      ) : (
        <div className="space-y-3">
          {dayEvents.map((ev) => {
            const isVirtualShift = ev.id.startsWith('shift_');
            return (
              <NeoCard key={ev.id} padding="md" elevation="sm" className="flex flex-col gap-3">
                <div className="flex items-start justify-between gap-3">
                  <div className="flex items-start gap-3 min-w-0">
                    <span
                      className="mt-1 h-4 w-4 shrink-0 rounded-full border-2 border-[var(--outline)]"
                      style={{ backgroundColor: argbIntToHex(ev.color) }}
                      aria-hidden="true"
                    />
                    <div className="min-w-0">
                      <h3 className="font-display text-lg font-bold">
                        <Link
                          to={isVirtualShift ? '/schedule/patterns' : `/event/${ev.id}`}
                          className="hover:underline"
                        >
                          {ev.title}
                        </Link>
                      </h3>
                      <div className="mt-1 flex flex-wrap gap-x-4 gap-y-1 text-xs font-medium text-[var(--text-muted)]">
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
                        {ev.instructor && (
                          <span className="inline-flex items-center gap-1">
                            <User className="h-3.5 w-3.5" aria-hidden="true" />
                            {ev.instructor}
                          </span>
                        )}
                      </div>
                    </div>
                  </div>
                  <NeoBadge tone={isVirtualShift ? 'teal' : 'neutral'}>{ev.category}</NeoBadge>
                </div>

                {!isVirtualShift && (
                  <AttendanceSelector entryId={ev.id} dateStr={selectedDateKey} compact />
                )}
              </NeoCard>
            );
          })}
        </div>
      )}
    </div>
  );
}
