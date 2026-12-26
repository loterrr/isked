import React, { useEffect, useState } from 'react';
import { NeoModal } from '../neo/NeoModal';
import { NeoInput } from '../neo/NeoInput';
import { NeoButton } from '../neo/NeoButton';
import { upsertAssignment } from '../../data/repositories';
import { formatLocalDateKey } from '../../domain/timeUtils';
import type { AssignmentType } from '../../types/models';

interface AddAssignmentModalProps {
  open: boolean;
  onClose: () => void;
  subjects: string[];
  activeScheduleId?: string | null;
}

export function AddAssignmentModal({
  open,
  onClose,
  subjects,
  activeScheduleId = null,
}: AddAssignmentModalProps) {
  const [title, setTitle] = useState('');
  const [subjectTitle, setSubjectTitle] = useState('');
  const [type, setType] = useState<AssignmentType>('assignment');
  const [dueDate, setDueDate] = useState(() => formatLocalDateKey(new Date()));
  const [dueTime, setDueTime] = useState('23:59');
  const [error, setError] = useState('');

  useEffect(() => {
    if (open) {
      setTitle('');
      setSubjectTitle('');
      setType('assignment');
      setDueDate(formatLocalDateKey(new Date()));
      setDueTime('23:59');
      setError('');
    }
  }, [open]);

  const dirty = title.trim().length > 0 || subjectTitle.trim().length > 0;

  const handleSubmit = async (event: React.FormEvent) => {
    event.preventDefault();
    if (!title.trim()) {
      setError('Enter a task title.');
      return;
    }
    const parsedDue = new Date(`${dueDate}T${dueTime}:00`);
    if (!dueDate || !dueTime || Number.isNaN(parsedDue.getTime())) {
      setError('Choose a valid due date and time.');
      return;
    }
    await upsertAssignment({
      title: title.trim(),
      subjectTitle: subjectTitle.trim() || null,
      dueDate: parsedDue.toISOString(),
      type,
      isCompleted: false,
      scheduleId: activeScheduleId,
    });
    onClose();
  };

  return (
    <NeoModal open={open} title="Add Deadline or Task" dirty={dirty} onClose={onClose}>
      <form onSubmit={handleSubmit} className="flex flex-col gap-4">
        <NeoInput
          label="Task Title"
          required
          value={title}
          onChange={(e) => {
            setTitle(e.target.value);
            if (error) setError('');
          }}
          placeholder="e.g. Lab 3 Submission"
          errorText={error}
          autoFocus
        />

        <div className="flex flex-col gap-1">
          <label htmlFor="task-subject" className="text-[13px] font-semibold">
            Subject (optional)
          </label>
          <input
            id="task-subject"
            list="isked-subject-suggestions"
            value={subjectTitle}
            onChange={(e) => setSubjectTitle(e.target.value)}
            placeholder="Select or type subject"
            className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3.5 py-2.5 text-sm"
          />
          <datalist id="isked-subject-suggestions">
            {subjects.map((sub) => (
              <option key={sub} value={sub} />
            ))}
          </datalist>
        </div>

        <div className="flex flex-col gap-1">
          <span className="text-[13px] font-semibold">Category</span>
          <div className="flex flex-wrap gap-2">
            {(['assignment', 'quiz', 'exam', 'project'] as AssignmentType[]).map((item) => (
              <button
                key={item}
                type="button"
                aria-pressed={type === item}
                onClick={() => setType(item)}
                className={`rounded-xl border-2 border-[var(--outline)] px-3 py-1.5 text-xs font-display font-bold uppercase cursor-pointer ${
                  type === item ? 'bg-[var(--coral-cta)] text-white' : 'bg-[var(--bg-subtle)]'
                }`}
              >
                {item}
              </button>
            ))}
          </div>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          <NeoInput
            label="Due Date"
            type="date"
            required
            value={dueDate}
            onChange={(e) => setDueDate(e.target.value)}
          />
          <NeoInput
            label="Due Time"
            type="time"
            required
            value={dueTime}
            onChange={(e) => setDueTime(e.target.value)}
          />
        </div>

        <div className="flex justify-end gap-2 pt-2">
          <NeoButton variant="secondary" onClick={onClose}>
            Cancel
          </NeoButton>
          <NeoButton type="submit" variant="primary">
            Save Task
          </NeoButton>
        </div>
      </form>
    </NeoModal>
  );
}
