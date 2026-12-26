import { useState } from 'react';
import { useLiveQuery } from 'dexie-react-hooks';
import { ArrowLeft, Briefcase, GraduationCap, Plus, Trash2, Eye } from 'lucide-react';
import { db } from '../data/db';
import {
  deleteScheduleCascade,
  toggleScheduleActive,
} from '../data/repositories';
import { formatMinutesAsHours, getScheduleType } from '../domain/ojtEngine';
import { useToast } from '../state/ToastContext';
import { NeoCard } from '../components/neo/NeoCard';
import { NeoButton, NeoLinkButton } from '../components/neo/NeoButton';
import { NeoBadge } from '../components/neo/NeoBadge';
import { NeoToggle } from '../components/neo/NeoToggle';
import { NeoModal } from '../components/neo/NeoModal';
import { ScheduleSetupModal } from '../components/schedule/ScheduleSetupModal';

export function ManageSchedulesPage() {
  const { showToast } = useToast();
  const schedules = useLiveQuery(
    () => db.schedules.orderBy('createdAt').reverse().toArray(),
    [],
  );
  const allEntries = useLiveQuery(() => db.scheduleEntries.toArray(), []);

  const [createOpen, setCreateOpen] = useState(false);
  const [deleteTargetId, setDeleteTargetId] = useState<string | null>(null);

  const countBySchedule = new Map<string, number>();
  for (const e of allEntries ?? []) {
    countBySchedule.set(e.scheduleId, (countBySchedule.get(e.scheduleId) ?? 0) + 1);
  }

  const confirmDelete = async () => {
    if (!deleteTargetId) return;
    await deleteScheduleCascade(deleteTargetId);
    setDeleteTargetId(null);
    showToast('Schedule deleted.');
  };

  return (
    <div className="space-y-5 max-w-4xl">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-3">
          <NeoLinkButton to="/schedule" variant="secondary" size="sm" aria-label="Back to schedule">
            <ArrowLeft className="h-4 w-4" aria-hidden="true" />
          </NeoLinkButton>
          <div>
            <h1 className="text-2xl sm:text-3xl font-bold font-display">Manage Schedules</h1>
            <p className="text-xs sm:text-sm text-[var(--text-muted)]">
              Switch between your class semesters or OJT schedules.
            </p>
          </div>
        </div>
        <NeoButton variant="primary" size="sm" onClick={() => setCreateOpen(true)}>
          <Plus className="h-4 w-4" aria-hidden="true" /> New Schedule
        </NeoButton>
      </header>

      {schedules === undefined ? (
        <div className="h-28 rounded-2xl neo-border bg-[var(--bg-subtle)] animate-pulse" />
      ) : schedules.length === 0 ? (
        <NeoCard padding="lg">
          <p className="text-sm text-[var(--text-muted)]">
            No schedules created yet. Click New Schedule to start.
          </p>
        </NeoCard>
      ) : (
        <div className="space-y-3">
          {schedules.map((sched) => {
            const count = countBySchedule.get(sched.id) ?? 0;
            const isOjt = getScheduleType(sched) === 'ojt';
            return (
              <NeoCard key={sched.id} padding="md" elevation="sm" className="flex flex-col gap-3">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div>
                    <div className="flex flex-wrap items-center gap-2">
                      <h2 className="font-display text-xl font-bold">{sched.title}</h2>
                      <NeoBadge tone={isOjt ? 'teal' : 'coral'}>
                        {isOjt ? (
                          <span className="inline-flex items-center gap-1">
                            <Briefcase className="h-3 w-3" aria-hidden="true" /> OJT
                          </span>
                        ) : (
                          <span className="inline-flex items-center gap-1">
                            <GraduationCap className="h-3 w-3" aria-hidden="true" /> Academic
                          </span>
                        )}
                      </NeoBadge>
                      <NeoBadge tone={sched.isActive ? 'yellow' : 'neutral'}>
                        {sched.isActive ? 'Active' : 'Paused'}
                      </NeoBadge>
                    </div>
                    <p className="text-xs text-[var(--text-muted)] mt-1">
                      {isOjt
                        ? [
                            sched.ojtCompany,
                            sched.ojtRole,
                            sched.ojtRequiredMinutes
                              ? `${formatMinutesAsHours(sched.ojtRequiredMinutes)} goal`
                              : null,
                            sched.ojtDutyMode === 'rotating'
                              ? 'Rotating Shifts'
                              : `${count} duty shifts`,
                          ]
                            .filter(Boolean)
                            .join(' · ')
                        : [sched.term, sched.academicYear, `${count} classes`]
                            .filter(Boolean)
                            .join(' · ')}
                    </p>
                  </div>

                  <div className="flex flex-wrap items-center gap-2">
                    <NeoLinkButton to={`/schedules/${sched.id}`} variant="secondary" size="sm">
                      <Eye className="h-4 w-4" aria-hidden="true" /> Details
                    </NeoLinkButton>
                    <NeoButton
                      variant="danger"
                      size="sm"
                      onClick={() => setDeleteTargetId(sched.id)}
                      aria-label={`Delete ${sched.title}`}
                    >
                      <Trash2 className="h-4 w-4" aria-hidden="true" />
                    </NeoButton>
                  </div>
                </div>

                <NeoToggle
                  id={`sched-active-${sched.id}`}
                  label="Show on Home & Schedule"
                  checked={sched.isActive}
                  onChange={(checked) => {
                    void toggleScheduleActive(sched.id, checked);
                  }}
                />
              </NeoCard>
            );
          })}
        </div>
      )}

      <ScheduleSetupModal
        open={createOpen}
        onClose={() => setCreateOpen(false)}
        onCreated={(_id, createdType) => {
          showToast(
            createdType === 'ojt' ? 'OJT schedule activated!' : 'Class schedule created.',
            'success',
          );
        }}
      />

      <NeoModal
        open={deleteTargetId !== null}
        title="Delete schedule?"
        onClose={() => setDeleteTargetId(null)}
      >
        <div className="space-y-4">
          <p className="text-sm text-[var(--text-muted)]">
            This permanently deletes this schedule, all its classes, and their attendance logs.
            Saved grades and tasks will remain unlinked.
          </p>
          <div className="flex justify-end gap-2">
            <NeoButton variant="danger" onClick={confirmDelete}>
              Delete Schedule
            </NeoButton>
            <NeoButton variant="secondary" autoFocus onClick={() => setDeleteTargetId(null)}>
              Cancel
            </NeoButton>
          </div>
        </div>
      </NeoModal>
    </div>
  );
}
