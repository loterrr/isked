import { Copy, Trash2 } from 'lucide-react';
import type { ExtractedEvent } from '../../services/extraction/types';
import { dayNameToNumber } from '../../services/extraction/types';
import { eventError } from '../../domain/scheduleValidation';
import { NeoCard } from '../neo/NeoCard';
import { NeoBadge } from '../neo/NeoBadge';

interface ReviewEventCardProps {
  index: number;
  event: ExtractedEvent;
  onChange: (next: ExtractedEvent) => void;
  onDuplicate: () => void;
  onDelete: () => void;
}

const DAYS = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const CATEGORIES = ['class', 'lecture', 'lab', 'tutorial', 'seminar', 'workshop', 'internship', 'shift'];

export function ReviewEventCard({
  index,
  event,
  onChange,
  onDuplicate,
  onDelete,
}: ReviewEventCardProps) {
  const issue = eventError({
    title: event.title,
    weekday: dayNameToNumber(event.day),
    start: event.startTime,
    end: event.endTime,
  });
  const needsCheck = issue !== null || event.needsReview;

  return (
    <NeoCard padding="md" elevation="sm" tone={issue ? 'coral' : 'default'} className="space-y-3">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="flex items-center gap-2">
          <span className="font-display text-xs font-bold text-[var(--text-muted)]">
            #{index + 1}
          </span>
          <NeoBadge tone={issue ? 'danger' : needsCheck ? 'yellow' : 'teal'}>
            {issue ? 'Invalid' : needsCheck ? 'Check Fields' : `${Math.round(event.confidence * 100)}% Match`}
          </NeoBadge>
        </div>

        <div className="flex items-center gap-1.5">
          <button
            type="button"
            onClick={onDuplicate}
            aria-label={`Duplicate row ${index + 1}`}
            className="neo-touch-target rounded-lg border-2 border-[var(--outline)] bg-[var(--bg-subtle)] p-1.5 hover:bg-[var(--yellow-soft)] cursor-pointer"
          >
            <Copy className="h-3.5 w-3.5" aria-hidden="true" />
          </button>
          <button
            type="button"
            onClick={onDelete}
            aria-label={`Delete row ${index + 1}`}
            className="neo-touch-target rounded-lg border-2 border-[var(--outline)] bg-[var(--bg-subtle)] p-1.5 text-[var(--danger)] hover:bg-[var(--danger-soft)] cursor-pointer"
          >
            <Trash2 className="h-3.5 w-3.5" aria-hidden="true" />
          </button>
        </div>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
        <div className="sm:col-span-2 flex flex-col gap-1">
          <label htmlFor={`rev-title-${index}`} className="text-xs font-semibold">
            Subject Title
          </label>
          <input
            id={`rev-title-${index}`}
            type="text"
            value={event.title ?? ''}
            onChange={(e) => onChange({ ...event, title: e.target.value, needsReview: false })}
            className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2 text-sm font-semibold"
          />
        </div>

        <div className="flex flex-col gap-1">
          <label htmlFor={`rev-day-${index}`} className="text-xs font-semibold">
            Day
          </label>
          <select
            id={`rev-day-${index}`}
            value={event.day ?? ''}
            onChange={(e) => onChange({ ...event, day: e.target.value || null, needsReview: false })}
            className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2 text-sm"
          >
            <option value="">Select day...</option>
            {DAYS.map((d) => (
              <option key={d} value={d}>
                {d}
              </option>
            ))}
          </select>
        </div>

        <div className="flex flex-col gap-1">
          <label htmlFor={`rev-cat-${index}`} className="text-xs font-semibold">
            Category
          </label>
          <select
            id={`rev-cat-${index}`}
            value={event.category ?? 'class'}
            onChange={(e) => onChange({ ...event, category: e.target.value })}
            className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2 text-sm"
          >
            {CATEGORIES.map((c) => (
              <option key={c} value={c}>
                {c}
              </option>
            ))}
          </select>
        </div>

        <div className="flex flex-col gap-1">
          <label htmlFor={`rev-start-${index}`} className="text-xs font-semibold">
            Start Time
          </label>
          <input
            id={`rev-start-${index}`}
            type="time"
            value={event.startTime ?? ''}
            onChange={(e) =>
              onChange({ ...event, startTime: e.target.value || null, needsReview: false })
            }
            className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2 text-sm"
          />
        </div>

        <div className="flex flex-col gap-1">
          <label htmlFor={`rev-end-${index}`} className="text-xs font-semibold">
            End Time
          </label>
          <input
            id={`rev-end-${index}`}
            type="time"
            value={event.endTime ?? ''}
            onChange={(e) =>
              onChange({ ...event, endTime: e.target.value || null, needsReview: false })
            }
            className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2 text-sm"
          />
        </div>

        <div className="flex flex-col gap-1">
          <label htmlFor={`rev-loc-${index}`} className="text-xs font-semibold">
            Location (optional)
          </label>
          <input
            id={`rev-loc-${index}`}
            type="text"
            value={event.location ?? ''}
            onChange={(e) => onChange({ ...event, location: e.target.value || null })}
            className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2 text-sm"
          />
        </div>

        <div className="flex flex-col gap-1">
          <label htmlFor={`rev-instr-${index}`} className="text-xs font-semibold">
            Instructor (optional)
          </label>
          <input
            id={`rev-instr-${index}`}
            type="text"
            value={event.instructor ?? ''}
            onChange={(e) => onChange({ ...event, instructor: e.target.value || null })}
            className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2 text-sm"
          />
        </div>
      </div>

      {issue && (
        <p className="text-xs font-bold text-[var(--danger)]" role="alert">
          {issue}
        </p>
      )}
    </NeoCard>
  );
}
