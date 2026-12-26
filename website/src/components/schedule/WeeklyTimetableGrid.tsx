import { useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { MapPin } from 'lucide-react';
import type { ScheduleEntry } from '../../types/models';
import { argbIntToHex, softFillForArgb } from '../../domain/colorUtils';
import {
  dayNameShort,
  formatTimeDisplay,
  formatTimeRange,
  isoDayOfWeek,
  timeStringToMinutes,
} from '../../domain/timeUtils';

interface WeeklyTimetableGridProps {
  entries: ScheduleEntry[];
  use24h: boolean;
  weekStartsMonday: boolean;
  includeWeekend?: boolean;
}

interface PositionedEntry {
  entry: ScheduleEntry;
  startMin: number;
  endMin: number;
  col: number;
  colCount: number;
}

// Partition a day's entries into overlap components so parallel events render side-by-side.
function assignDayColumns(dayEntries: ScheduleEntry[]): PositionedEntry[] {
  if (dayEntries.length === 0) return [];
  const items = dayEntries
    .map((entry) => {
      const startMin = timeStringToMinutes(entry.startTime);
      const endMin = Math.max(startMin + 20, timeStringToMinutes(entry.endTime));
      return { entry, startMin, endMin };
    })
    .sort((a, b) => a.startMin - b.startMin || b.endMin - a.endMin);

  const placed: PositionedEntry[] = [];
  let cluster: Array<{ item: (typeof items)[number]; col: number }> = [];
  let clusterColEnds: number[] = [];
  let clusterMaxEnd = -1;

  const flushCluster = () => {
    const colCount = Math.max(1, clusterColEnds.length);
    for (const member of cluster) {
      placed.push({
        entry: member.item.entry,
        startMin: member.item.startMin,
        endMin: member.item.endMin,
        col: member.col,
        colCount,
      });
    }
    cluster = [];
    clusterColEnds = [];
    clusterMaxEnd = -1;
  };

  for (const item of items) {
    if (cluster.length > 0 && item.startMin >= clusterMaxEnd) {
      flushCluster();
    }
    let assignedCol = clusterColEnds.findIndex((end) => end <= item.startMin);
    if (assignedCol === -1) {
      assignedCol = clusterColEnds.length;
      clusterColEnds.push(item.endMin);
    } else {
      clusterColEnds[assignedCol] = item.endMin;
    }
    clusterMaxEnd = Math.max(clusterMaxEnd, item.endMin);
    cluster.push({ item, col: assignedCol });
  }
  flushCluster();
  return placed;
}

export function WeeklyTimetableGrid({
  entries,
  use24h,
  weekStartsMonday,
  includeWeekend,
}: WeeklyTimetableGridProps) {
  const [density, setDensity] = useState<'fit' | 'expanded'>('fit');
  const [now, setNow] = useState(() => new Date());
  const showWeekend = includeWeekend ?? entries.some((e) => e.dayOfWeek > 5);

  useEffect(() => {
    const id = window.setInterval(() => setNow(new Date()), 60_000);
    return () => window.clearInterval(id);
  }, []);

  const days = useMemo(() => {
    if (showWeekend) {
      return weekStartsMonday ? [1, 2, 3, 4, 5, 6, 7] : [7, 1, 2, 3, 4, 5, 6];
    }
    return [1, 2, 3, 4, 5];
  }, [showWeekend, weekStartsMonday]);

  const { startHour, endHour } = useMemo(() => {
    if (entries.length === 0) return { startHour: 7, endHour: 19 };
    let minMin = 24 * 60;
    let maxMin = 0;
    for (const e of entries) {
      const s = timeStringToMinutes(e.startTime);
      const end = Math.max(s + 20, timeStringToMinutes(e.endTime));
      minMin = Math.min(minMin, s);
      maxMin = Math.max(maxMin, end);
    }
    let sHr = Math.max(0, Math.floor(minMin / 60));
    let eHr = Math.min(24, Math.ceil(maxMin / 60));
    while (eHr - sHr < 8 && (sHr > 0 || eHr < 24)) {
      if (eHr < 24) eHr += 1;
      if (eHr - sHr < 8 && sHr > 0) sHr -= 1;
    }
    return { startHour: sHr, endHour: eHr };
  }, [entries]);

  const totalHours = Math.max(4, endHour - startHour);
  const startMinBound = startHour * 60;
  const spanMinutes = totalHours * 60;

  const positionedByDay = useMemo(() => {
    const map = new Map<number, PositionedEntry[]>();
    for (const dow of days) {
      map.set(
        dow,
        assignDayColumns(entries.filter((e) => e.dayOfWeek === dow)),
      );
    }
    return map;
  }, [days, entries]);

  const todayDow = isoDayOfWeek(now);
  const nowMinutes = now.getHours() * 60 + now.getMinutes();
  const showNowLine = nowMinutes >= startMinBound && nowMinutes <= endHour * 60;
  const nowTopPct = ((nowMinutes - startMinBound) / spanMinutes) * 100;

  const bodyStyle =
    density === 'fit'
      ? {
          height: 'clamp(380px, calc(100dvh - 195px), 760px)',
          minHeight: `${totalHours * 22}px`,
          gridTemplateColumns: `64px repeat(${days.length}, minmax(0, 1fr))`,
        }
      : {
          height: `${totalHours * 56}px`,
          gridTemplateColumns: `64px repeat(${days.length}, minmax(0, 1fr))`,
        };

  return (
    <div
      className={`overflow-x-auto rounded-2xl neo-border bg-[var(--bg-surface)] neo-shadow ${
        density === 'expanded' ? 'max-h-[calc(100dvh-195px)] overflow-y-auto' : ''
      }`}
    >
      <div className="min-w-[680px]">
        {/* Day headers */}
        <div
          className={`grid border-b-2 border-[var(--outline)] bg-[var(--bg-subtle)] ${
            density === 'expanded' ? 'sticky top-0 z-30' : ''
          }`}
          style={{ gridTemplateColumns: `64px repeat(${days.length}, minmax(0, 1fr))` }}
        >
          <div className="sticky left-0 z-20 flex items-center justify-center bg-[var(--bg-subtle)] p-1 border-r border-[var(--border-soft)]">
            <button
              type="button"
              aria-pressed={density === 'expanded'}
              onClick={() => setDensity((prev) => (prev === 'fit' ? 'expanded' : 'fit'))}
              title="Toggle Fit vs Expanded row height"
              className={`rounded-lg border border-[var(--outline)] px-2 py-0.5 font-display text-[11px] font-bold uppercase cursor-pointer transition-colors ${
                density === 'expanded'
                  ? 'bg-[var(--coral-cta)] text-white'
                  : 'bg-[var(--bg-surface)] text-[var(--text-primary)] hover:bg-[var(--yellow)] hover:text-[#1E293B]'
              }`}
            >
              {density === 'fit' ? 'Fit' : 'Expanded'}
            </button>
          </div>
          {days.map((dow) => (
            <div
              key={dow}
              className={`border-l-2 border-[var(--outline)] py-1.5 px-2 text-center font-display text-xs sm:text-sm font-bold uppercase ${
                dow === todayDow ? 'bg-[var(--coral-cta)] text-white' : ''
              }`}
            >
              {dayNameShort(dow)}
            </div>
          ))}
        </div>

        {/* Time rows + day columns */}
        <div className="relative grid" style={bodyStyle}>
          {/* Time labels */}
          <div className="sticky left-0 z-20 relative bg-[var(--bg-subtle)] border-r border-[var(--border-soft)]">
            {Array.from({ length: totalHours }, (_, i) => {
              const hr = startHour + i;
              const label = formatTimeDisplay(`${String(hr).padStart(2, '0')}:00`, use24h);
              return (
                <div
                  key={hr}
                  className="absolute inset-x-0 flex items-start justify-end px-1.5 pt-0.5 text-[10px] font-semibold leading-none text-[var(--text-muted)]"
                  style={{
                    top: `${(i / totalHours) * 100}%`,
                    height: `${(1 / totalHours) * 100}%`,
                  }}
                >
                  {label}
                </div>
              );
            })}
          </div>

          {/* Day columns */}
          {days.map((dow) => {
            const placedEntries = positionedByDay.get(dow) ?? [];
            return (
              <div key={dow} className="relative border-l-2 border-[var(--outline)]">
                {Array.from({ length: totalHours }, (_, i) => (
                  <div
                    key={i}
                    className="border-b border-dashed border-[var(--border-soft)]"
                    style={{ height: `${(1 / totalHours) * 100}%` }}
                  />
                ))}

                {placedEntries.map(({ entry: ev, startMin, endMin, col, colCount }) => {
                  const topPct = ((startMin - startMinBound) / spanMinutes) * 100;
                  const heightPct = ((endMin - startMin) / spanMinutes) * 100;
                  const accent = argbIntToHex(ev.color);
                  const fill = softFillForArgb(ev.color);
                  const isVirtualShift = ev.id.startsWith('shift_');
                  const showLocation =
                    Boolean(ev.location) &&
                    endMin - startMin >= (density === 'fit' ? 90 : 60);

                  const blockContent = (
                    <div
                      className={`h-full w-full overflow-hidden rounded-xl border-2 border-[#1E293B] text-[#1E293B] neo-shadow-sm flex flex-col justify-between ${
                        density === 'fit' ? 'p-1' : 'p-1.5'
                      }`}
                      style={{
                        backgroundColor: isVirtualShift ? accent : fill,
                        borderLeftWidth: '5px',
                        borderLeftColor: isVirtualShift ? '#1E293B' : accent,
                      }}
                    >
                      <div className="min-w-0">
                        <p className="font-display text-xs font-bold leading-tight truncate">
                          {ev.title}
                        </p>
                        <p className="text-[10px] font-semibold text-[#334155] truncate mt-0.5">
                          {formatTimeRange(ev.startTime, ev.endTime, use24h)}
                        </p>
                      </div>
                      {showLocation && (
                        <p className="inline-flex items-center gap-0.5 text-[10px] text-[#334155] truncate">
                          <MapPin className="h-2.5 w-2.5 shrink-0" aria-hidden="true" />
                          <span className="truncate">{ev.location}</span>
                        </p>
                      )}
                    </div>
                  );

                  const posStyle: React.CSSProperties = {
                    top: `${topPct}%`,
                    height: `calc(${heightPct}% - 2px)`,
                    minHeight: '22px',
                    left: `calc(${(col / colCount) * 100}% + 3px)`,
                    width: `calc(${100 / colCount}% - 6px)`,
                  };

                  return isVirtualShift ? (
                    <Link
                      key={ev.id}
                      to="/schedule/patterns"
                      className="absolute z-10 block hover:z-20"
                      style={posStyle}
                    >
                      {blockContent}
                    </Link>
                  ) : (
                    <Link
                      key={ev.id}
                      to={`/event/${ev.id}`}
                      className="absolute z-10 block hover:z-20"
                      style={posStyle}
                    >
                      {blockContent}
                    </Link>
                  );
                })}
              </div>
            );
          })}

          {showNowLine && (
            <div
              aria-hidden="true"
              className="pointer-events-none absolute inset-x-0 z-20 flex items-center"
              style={{ top: `${nowTopPct}%` }}
            >
              <span className="ml-[60px] h-2.5 w-2.5 rounded-full bg-[var(--coral)] border border-[var(--outline)]" />
              <div className="h-0.5 flex-1 bg-[var(--coral)]" />
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
