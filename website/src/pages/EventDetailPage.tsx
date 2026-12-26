import { useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { useLiveQuery } from 'dexie-react-hooks';
import { ArrowLeft, Clock, Edit3, MapPin, Trash2, User } from 'lucide-react';
import { db } from '../data/db';
import { deleteEntryCascade } from '../data/repositories';
import { argbIntToHex } from '../domain/colorUtils';
import { dayName, formatLocalDateKey, formatTimeRange } from '../domain/timeUtils';
import { useToast } from '../state/ToastContext';
import { NeoCard } from '../components/neo/NeoCard';
import { NeoBadge } from '../components/neo/NeoBadge';
import { NeoButton, NeoLinkButton } from '../components/neo/NeoButton';
import { NeoModal } from '../components/neo/NeoModal';
import { AttendanceSelector } from '../components/schedule/AttendanceSelector';
import { AttendanceStatsCard } from '../components/schedule/AttendanceStatsCard';

export function EventDetailPage() {
  const { id = '' } = useParams();
  const navigate = useNavigate();
  const { showToast } = useToast();

  const entry = useLiveQuery(async () => (await db.scheduleEntries.get(id)) ?? null, [id]);
  const prefs = useLiveQuery(() => db.userPreferences.get(1), []);
  const logs = useLiveQuery(
    () => db.attendanceLogs.where('entryId').equals(id).toArray(),
    [id],
  );

  const [dateStr, setDateStr] = useState(() => formatLocalDateKey(new Date()));
  const [confirmDelete, setConfirmDelete] = useState(false);

  if (entry === undefined) {
    return <p className="text-sm text-[var(--text-muted)]">Loading class details...</p>;
  }

  if (entry === null) {
    return (
      <NeoCard padding="lg" className="max-w-lg">
        <h1 className="font-display text-xl font-bold">Class not found</h1>
        <NeoLinkButton to="/schedule" variant="secondary" size="sm" className="mt-3">
          Back to Schedule
        </NeoLinkButton>
      </NeoCard>
    );
  }

  const use24h = prefs?.timeFormat === '24h';
  const sortedLogs = [...(logs ?? [])].sort((a, b) => b.date.localeCompare(a.date));

  const handleDelete = async () => {
    await deleteEntryCascade(entry.id);
    showToast('Class deleted.');
    navigate('/schedule', { replace: true });
  };

  return (
    <div className="max-w-3xl space-y-5">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-3">
          <NeoLinkButton to="/schedule" variant="secondary" size="sm" aria-label="Back to schedule">
            <ArrowLeft className="h-4 w-4" aria-hidden="true" />
          </NeoLinkButton>
          <h1 className="text-2xl sm:text-3xl font-bold font-display">Class Details</h1>
        </div>
        <div className="flex items-center gap-2">
          <NeoLinkButton to={`/event/${entry.id}/edit`} variant="secondary" size="sm">
            <Edit3 className="h-4 w-4" aria-hidden="true" /> Edit
          </NeoLinkButton>
          <NeoButton variant="danger" size="sm" onClick={() => setConfirmDelete(true)}>
            <Trash2 className="h-4 w-4" aria-hidden="true" /> Delete
          </NeoButton>
        </div>
      </header>

      <NeoCard padding="lg" elevation="md" className="space-y-4">
        <div className="flex flex-wrap items-center gap-2">
          <span
            className="h-4 w-4 rounded-full border-2 border-[var(--outline)]"
            style={{ backgroundColor: argbIntToHex(entry.color) }}
          />
          <NeoBadge tone="coral">{entry.category}</NeoBadge>
          <NeoBadge tone="neutral">{dayName(entry.dayOfWeek)}</NeoBadge>
        </div>

        <h2 className="font-display text-2xl font-bold">{entry.title}</h2>

        <div className="flex flex-wrap gap-x-5 gap-y-2 text-sm text-[var(--text-muted)]">
          <span className="inline-flex items-center gap-1.5">
            <Clock className="h-4 w-4" aria-hidden="true" />
            {formatTimeRange(entry.startTime, entry.endTime, use24h)}
          </span>
          {entry.location && (
            <span className="inline-flex items-center gap-1.5">
              <MapPin className="h-4 w-4" aria-hidden="true" />
              {entry.location}
            </span>
          )}
          {entry.instructor && (
            <span className="inline-flex items-center gap-1.5">
              <User className="h-4 w-4" aria-hidden="true" />
              {entry.instructor}
            </span>
          )}
        </div>

        {entry.description && <p className="text-sm">{entry.description}</p>}
      </NeoCard>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
        <NeoCard padding="md" className="space-y-3">
          <div className="flex items-center justify-between gap-2">
            <h3 className="font-display text-base font-bold">Mark Attendance</h3>
            <input
              type="date"
              aria-label="Attendance date"
              value={dateStr}
              onChange={(e) => setDateStr(e.target.value)}
              className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-2.5 py-1 text-xs font-semibold"
            />
          </div>
          <AttendanceSelector entryId={entry.id} dateStr={dateStr} />
          {sortedLogs.length > 0 && (
            <div className="pt-2 border-t border-[var(--border-soft)]">
              <p className="text-xs font-semibold text-[var(--text-muted)] mb-1.5">
                Recent Attendance ({sortedLogs.length})
              </p>
              <ul className="space-y-1 text-xs">
                {sortedLogs.slice(0, 6).map((log) => (
                  <li key={log.id} className="flex justify-between">
                    <span>{log.date}</span>
                    <span className="font-bold uppercase">{log.status}</span>
                  </li>
                ))}
              </ul>
            </div>
          )}
        </NeoCard>

        <AttendanceStatsCard entryId={entry.id} title="Attendance Summary" />
      </div>

      <NeoModal open={confirmDelete} title="Delete class?" onClose={() => setConfirmDelete(false)}>
        <div className="space-y-4">
          <p className="text-sm text-[var(--text-muted)]">
            Delete <strong>{entry.title}</strong> and all its attendance records?
          </p>
          <div className="flex justify-end gap-2">
            <NeoButton variant="danger" onClick={handleDelete}>
              Delete Class
            </NeoButton>
            <NeoButton variant="secondary" autoFocus onClick={() => setConfirmDelete(false)}>
              Cancel
            </NeoButton>
          </div>
        </div>
      </NeoModal>
    </div>
  );
}
