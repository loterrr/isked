import { CheckSquare, Square, Trash2 } from 'lucide-react';
import { NeoBadge } from '../neo/NeoBadge';
import type { Assignment } from '../../types/models';

interface AssignmentCardProps {
  item: Assignment;
  onToggle: (item: Assignment) => void;
  onDelete: (id: string) => void;
}

const TYPE_TONE: Record<Assignment['type'], 'coral' | 'danger' | 'yellow' | 'purple'> = {
  assignment: 'coral',
  exam: 'danger',
  quiz: 'yellow',
  project: 'purple',
};

export function AssignmentCard({ item, onToggle, onDelete }: AssignmentCardProps) {
  const due = new Date(item.dueDate);
  const dueFormatted = Number.isNaN(due.getTime())
    ? item.dueDate
    : new Intl.DateTimeFormat('en-US', {
        month: 'short',
        day: 'numeric',
        hour: 'numeric',
        minute: '2-digit',
      }).format(due);

  return (
    <div
      className={`flex items-start gap-3 rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] p-3 neo-shadow-sm ${
        item.isCompleted ? 'opacity-65' : ''
      }`}
    >
      <button
        type="button"
        onClick={() => onToggle(item)}
        aria-label={item.isCompleted ? `Mark ${item.title} incomplete` : `Mark ${item.title} complete`}
        className="neo-touch-target mt-0.5 shrink-0 cursor-pointer text-[var(--text-primary)]"
      >
        {item.isCompleted ? (
          <CheckSquare className="h-5 w-5 text-[var(--teal)]" aria-hidden="true" />
        ) : (
          <Square className="h-5 w-5" aria-hidden="true" />
        )}
      </button>

      <div className="min-w-0 flex-1">
        <div className="flex items-center gap-1.5 mb-1 min-w-0">
          <NeoBadge tone={TYPE_TONE[item.type]} className="shrink-0">
            {item.type}
          </NeoBadge>
          {item.subjectTitle && (
            <span className="text-xs font-semibold text-[var(--text-muted)] truncate">
              {item.subjectTitle}
            </span>
          )}
        </div>
        <p className={`text-sm font-bold leading-snug ${item.isCompleted ? 'line-through' : ''}`}>
          {item.title}
        </p>
        <p className="text-xs text-[var(--text-muted)] mt-0.5">Due {dueFormatted}</p>
      </div>

      <button
        type="button"
        onClick={() => onDelete(item.id)}
        aria-label={`Delete ${item.title}`}
        className="neo-touch-target shrink-0 rounded-lg p-1.5 text-[var(--text-muted)] hover:bg-[var(--danger-soft)] hover:text-[var(--danger)] cursor-pointer"
      >
        <Trash2 className="h-4 w-4" aria-hidden="true" />
      </button>
    </div>
  );
}
