import { Check, X as Cross, Ban } from 'lucide-react';
import { useLiveQuery } from 'dexie-react-hooks';
import { db } from '../../data/db';
import { logAttendance } from '../../data/repositories';
import type { AttendanceStatus } from '../../types/models';

interface AttendanceSelectorProps {
  entryId: string;
  dateStr: string;
  compact?: boolean;
}

const OPTIONS: Array<{
  status: AttendanceStatus;
  label: string;
  activeBg: string;
  Icon: typeof Check;
}> = [
  { status: 'attended', label: 'Present', activeBg: 'bg-[var(--teal)] text-[#1E293B]', Icon: Check },
  { status: 'absent', label: 'Absent', activeBg: 'bg-[var(--danger)] text-white', Icon: Cross },
  { status: 'cancelled', label: 'No Class', activeBg: 'bg-[var(--yellow)] text-[#1E293B]', Icon: Ban },
];

export function AttendanceSelector({ entryId, dateStr, compact = false }: AttendanceSelectorProps) {
  const log = useLiveQuery(
    () => db.attendanceLogs.where('[entryId+date]').equals([entryId, dateStr]).first(),
    [entryId, dateStr],
  );

  return (
    <div className="flex flex-wrap items-center gap-1.5" role="group" aria-label="Mark attendance">
      {OPTIONS.map(({ status, label, activeBg, Icon }) => {
        const selected = log?.status === status;
        return (
          <button
            key={status}
            type="button"
            aria-pressed={selected}
            onClick={() => {
              void logAttendance(entryId, dateStr, status);
            }}
            className={`neo-touch-target inline-flex items-center gap-1 rounded-xl border-2 border-[var(--outline)] font-display font-bold transition-colors cursor-pointer ${
              compact ? 'px-2.5 py-1 text-[11px]' : 'px-3 py-1.5 text-xs'
            } ${selected ? `${activeBg} neo-shadow-sm` : 'bg-[var(--bg-surface)] text-[var(--text-primary)] hover:bg-[var(--bg-subtle)]'}`}
          >
            <Icon className="h-3.5 w-3.5" aria-hidden="true" />
            <span>{label}</span>
          </button>
        );
      })}
    </div>
  );
}
