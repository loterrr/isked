import { RotateCcw } from 'lucide-react';
import {
  getEffectiveWeekdayRules,
  getIsoWeekdayForYmd,
  resolveShiftForDate,
} from '../../domain/shiftPatternEngine';
import { formatTimeRange } from '../../domain/timeUtils';
import type { AttendanceStatus, ShiftPatternSchedule } from '../../types/models';
import { NeoModal } from '../neo/NeoModal';
import { NeoButton } from '../neo/NeoButton';
import { NeoBadge } from '../neo/NeoBadge';

interface ShiftDayOverrideModalProps {
  open: boolean;
  dateYmd: string | null;
  schedule: ShiftPatternSchedule;
  use24h: boolean;
  onClose: () => void;
  onSelectCode: (ymd: string, code: string | null) => void;
  onLogAttendance?: (ymd: string, status: AttendanceStatus | null) => void;
}

export function ShiftDayOverrideModal({
  open,
  dateYmd,
  schedule,
  use24h,
  onClose,
  onSelectCode,
  onLogAttendance,
}: ShiftDayOverrideModalProps) {
  if (!dateYmd) return null;
  const resolved = resolveShiftForDate(schedule, dateYmd);
  const patternDefault = resolved ? schedule.pattern[resolved.cycleIndex] : null;
  const weekdayRules = getEffectiveWeekdayRules(schedule);
  const pinnedWeekdayCode = weekdayRules[String(getIsoWeekdayForYmd(dateYmd))] ?? null;
  const effectiveDefaultCode = pinnedWeekdayCode ?? patternDefault;
  const dayAttendance = schedule.attendanceLogs?.[dateYmd] ?? null;

  return (
    <NeoModal open={open} title={`Change Day · ${dateYmd}`} onClose={onClose}>
      <div className="space-y-4">
        {resolved && (
          <div className="flex flex-wrap items-center gap-2 text-sm">
            <span>Current shift:</span>
            <NeoBadge tone={resolved.isOverride ? 'coral' : 'neutral'}>
              {resolved.shift.code} · {resolved.shift.label}
              {resolved.isOverride
                ? ' (Override)'
                : resolved.isFixedWeeklyOff
                  ? ' (Fixed Weekly Off)'
                  : resolved.isFixedWeekdayRule
                    ? ' (Fixed Weekday Rule)'
                    : ' (Pattern)'}
            </NeoBadge>
          </div>
        )}

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
          {schedule.legend.map((item) => {
            const isSelected = resolved?.shift.code === item.code;
            return (
              <button
                key={item.code}
                type="button"
                onClick={() => {
                  onSelectCode(dateYmd, item.code);
                  onClose();
                }}
                className={`neo-touch-target flex items-center justify-between rounded-xl border-2 border-[#1E293B] p-3 text-left text-[#1E293B] cursor-pointer ${
                  isSelected ? 'ring-3 ring-[var(--coral)] neo-shadow-sm' : ''
                }`}
                style={{ backgroundColor: item.color }}
              >
                <div>
                  <p className="font-display font-bold text-sm">
                    {item.code} · {item.label}
                  </p>
                  <p className="text-xs opacity-80">
                    {item.isOff ? 'Day Off' : formatTimeRange(item.startTime, item.endTime, use24h)}
                  </p>
                </div>
                {effectiveDefaultCode === item.code && (
                  <span className="text-[10px] font-bold uppercase underline">Default</span>
                )}
              </button>
            );
          })}
        </div>

        {onLogAttendance && (
          <div className="space-y-2 border-t border-[var(--border-soft)] pt-3">
            <span className="block text-xs font-bold uppercase tracking-wide text-[var(--text-muted)]">
              Duty Attendance Log (OJT Credit)
            </span>
            <div className="flex flex-wrap gap-2">
              {(['attended', 'absent', 'cancelled'] as const).map((status) => (
                <NeoButton
                  key={status}
                  size="sm"
                  variant={
                    dayAttendance === status
                      ? status === 'attended'
                        ? 'teal'
                        : status === 'absent'
                          ? 'danger'
                          : 'yellow'
                      : 'secondary'
                  }
                  onClick={() => {
                    onLogAttendance(dateYmd, dayAttendance === status ? null : status);
                    onClose();
                  }}
                >
                  {status === 'attended' ? 'Present' : status === 'absent' ? 'Absent' : 'Day Off'}
                </NeoButton>
              ))}
            </div>
          </div>
        )}

        <div className="flex flex-wrap justify-between gap-2 pt-2">
          <NeoButton
            variant="secondary"
            size="sm"
            disabled={!resolved?.isOverride}
            onClick={() => {
              onSelectCode(dateYmd, null);
              onClose();
            }}
          >
            <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" /> Reset to Default
          </NeoButton>
          <NeoButton variant="ghost" size="sm" onClick={onClose}>
            Cancel
          </NeoButton>
        </div>
      </div>
    </NeoModal>
  );
}
