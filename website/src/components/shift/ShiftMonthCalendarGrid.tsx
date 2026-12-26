import { generateMonthGrids } from '../../domain/shiftPatternEngine';
import type { ShiftPatternSchedule } from '../../types/models';

interface ShiftMonthCalendarGridProps {
  schedule: ShiftPatternSchedule;
  onSelectDay: (ymd: string) => void;
}

export function ShiftMonthCalendarGrid({
  schedule,
  onSelectDay,
}: ShiftMonthCalendarGridProps) {
  const grids = generateMonthGrids(schedule);
  const weekdays = schedule.weekStartsSunday
    ? ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
    : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  if (grids.length === 0) {
    return (
      <p className="text-sm text-[var(--text-muted)]">
        Choose a valid start and end date range to generate the multi-month calendar sheet.
      </p>
    );
  }

  return (
    <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
      {grids.map((grid) => (
        <section
          key={grid.label}
          aria-label={grid.label}
          className="overflow-hidden rounded-2xl neo-border bg-[#FFFDF9] neo-shadow-sm text-[#1E293B]"
        >
          <header className="bg-[#131F33] px-3 py-2 text-center font-display text-sm font-bold tracking-wider text-white">
            {grid.label}
          </header>

          <div className="grid grid-cols-7 border-b border-[#CBD5E1] bg-[#F1F5F9] text-center text-[11px] font-bold text-[#334155]">
            {weekdays.map((wd) => (
              <div key={wd} className="py-1.5">
                {wd}
              </div>
            ))}
          </div>

          <div className="grid grid-cols-7">
            {grid.weeks.flat().map((cell) => {
              const inRange = cell.inCurrentMonth && cell.resolved !== null;
              if (!inRange) {
                return (
                  <div
                    key={`${grid.label}-${cell.date}`}
                    className="h-12 border border-[#E2E8F0] bg-white p-1 text-[11px] text-[#94A3B8]"
                  >
                    {cell.dayOfMonth}
                  </div>
                );
              }

              const resolved = cell.resolved!;
              return (
                <button
                  key={`${grid.label}-${cell.date}`}
                  type="button"
                  onClick={() => onSelectDay(cell.date)}
                  aria-label={`${cell.date} ${resolved.shift.label} (${resolved.shift.code})${
                    resolved.isOverride
                      ? ' override'
                      : resolved.isFixedWeeklyOff
                        ? ' fixed off'
                        : resolved.isFixedWeekdayRule
                          ? ' fixed weekday'
                          : ''
                  }`}
                  className="relative h-12 border border-[#CBD5E1] p-1 text-left transition-transform hover:z-10 hover:scale-[1.03] hover:ring-2 hover:ring-[#1E293B] cursor-pointer"
                  style={{ backgroundColor: resolved.shift.color }}
                >
                  <span className="block text-[10px] font-semibold leading-none text-[#1E293B]">
                    {cell.dayOfMonth}
                  </span>
                  <span className="mt-1 block text-center font-display text-sm font-bold leading-none text-[#1E293B]">
                    {resolved.shift.code}
                  </span>
                  {resolved.isOverride && (
                    <span
                      title="Custom day override"
                      className="absolute right-1 top-1 h-2 w-2 rounded-full bg-[#FF5A36] border border-[#1E293B]"
                    />
                  )}
                </button>
              );
            })}
          </div>
        </section>
      ))}
    </div>
  );
}
