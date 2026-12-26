import React, { useEffect, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import { useLiveQuery } from 'dexie-react-hooks';
import { ArrowLeft, Plus, Save, Trash2 } from 'lucide-react';
import { db } from '../data/db';
import { deleteScheduleCascade, updateSchedule } from '../data/repositories';
import { getScheduleType } from '../domain/ojtEngine';
import { dayNameShort, formatTimeRange } from '../domain/timeUtils';
import { argbIntToHex } from '../domain/colorUtils';
import { useToast } from '../state/ToastContext';
import { NeoCard } from '../components/neo/NeoCard';
import { NeoButton, NeoLinkButton } from '../components/neo/NeoButton';
import { NeoInput } from '../components/neo/NeoInput';
import { NeoModal } from '../components/neo/NeoModal';

export function ScheduleDetailPage() {
  const { id = '' } = useParams();
  const navigate = useNavigate();
  const { showToast } = useToast();

  const schedule = useLiveQuery(async () => (await db.schedules.get(id)) ?? null, [id]);
  const entries = useLiveQuery(
    () => db.scheduleEntries.where('scheduleId').equals(id).toArray(),
    [id],
  );
  const prefs = useLiveQuery(() => db.userPreferences.get(1), []);

  const [title, setTitle] = useState('');
  const [term, setTerm] = useState('');
  const [academicYear, setAcademicYear] = useState('');
  const [ojtCompany, setOjtCompany] = useState('');
  const [ojtRole, setOjtRole] = useState('');
  const [ojtSupervisor, setOjtSupervisor] = useState('');
  const [ojtRequiredHours, setOjtRequiredHours] = useState('486');
  const [ojtCompletedHours, setOjtCompletedHours] = useState('0');
  const [ojtBreakMinutes, setOjtBreakMinutes] = useState('60');
  const [startDate, setStartDate] = useState('');
  const [endDate, setEndDate] = useState('');
  const [metaError, setMetaError] = useState('');
  const [confirmDelete, setConfirmDelete] = useState(false);

  useEffect(() => {
    if (schedule) {
      setTitle(schedule.title);
      setTerm(schedule.term ?? '');
      setAcademicYear(schedule.academicYear ?? '');
      setOjtCompany(schedule.ojtCompany ?? '');
      setOjtRole(schedule.ojtRole ?? '');
      setOjtSupervisor(schedule.ojtSupervisor ?? '');
      setOjtRequiredHours(
        schedule.ojtRequiredMinutes ? String(Number((schedule.ojtRequiredMinutes / 60).toFixed(2))) : '486',
      );
      setOjtCompletedHours(
        schedule.ojtCompletedOffsetMinutes
          ? String(Number((schedule.ojtCompletedOffsetMinutes / 60).toFixed(2)))
          : '0',
      );
      setOjtBreakMinutes(String(schedule.ojtBreakMinutes ?? 60));
      setStartDate(schedule.startDate ?? '');
      setEndDate(schedule.endDate ?? '');
      setMetaError('');
    }
  }, [schedule]);

  if (schedule === undefined) {
    return <p className="text-sm text-[var(--text-muted)]">Loading schedule...</p>;
  }

  if (schedule === null) {
    return (
      <NeoCard padding="lg" className="max-w-lg">
        <h1 className="font-display text-xl font-bold">Schedule not found</h1>
        <NeoLinkButton to="/schedules/manage" variant="secondary" size="sm" className="mt-3">
          Back to Manage Schedules
        </NeoLinkButton>
      </NeoCard>
    );
  }

  const isOjt = getScheduleType(schedule) === 'ojt';

  const handleSaveMeta = async (event: React.FormEvent) => {
    event.preventDefault();
    if (!title.trim()) {
      setMetaError('Enter a schedule title.');
      return;
    }
    if (isOjt) {
      const parsedHours = Number.parseFloat(ojtRequiredHours);
      if (!Number.isFinite(parsedHours) || parsedHours <= 0) {
        setMetaError('Required OJT hours must be greater than 0.');
        return;
      }
      if (startDate && endDate && endDate < startDate) {
        setMetaError('Target end date must be on or after the start date.');
        return;
      }
      setMetaError('');
      const reqMins = Math.round(parsedHours * 60);
      const offMins = Math.max(0, Math.round((Number.parseFloat(ojtCompletedHours) || 0) * 60));
      const breakMins = Math.max(0, Number.parseInt(ojtBreakMinutes, 10) || 0);
      await updateSchedule(schedule.id, {
        title: title.trim(),
        ojtCompany: ojtCompany.trim() || null,
        ojtRole: ojtRole.trim() || null,
        ojtSupervisor: ojtSupervisor.trim() || null,
        ojtRequiredMinutes: reqMins,
        ojtCompletedOffsetMinutes: offMins,
        ojtBreakMinutes: breakMins,
        startDate: startDate || null,
        endDate: endDate || null,
      });
    } else {
      setMetaError('');
      await updateSchedule(schedule.id, {
        title: title.trim(),
        term: term.trim() || null,
        academicYear: academicYear.trim() || null,
      });
    }
    showToast('Schedule updated.', 'success');
  };

  const handleDelete = async () => {
    await deleteScheduleCascade(schedule.id);
    showToast('Schedule deleted.');
    navigate('/schedules/manage');
  };

  const use24h = prefs?.timeFormat === '24h';
  const sortedEntries = [...(entries ?? [])].sort((a, b) =>
    a.dayOfWeek !== b.dayOfWeek
      ? a.dayOfWeek - b.dayOfWeek
      : a.startTime.localeCompare(b.startTime),
  );

  return (
    <div className="space-y-6 max-w-4xl">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-3">
          <NeoLinkButton to="/schedules/manage" variant="secondary" size="sm" aria-label="Back to schedules">
            <ArrowLeft className="h-4 w-4" aria-hidden="true" />
          </NeoLinkButton>
          <h1 className="text-2xl sm:text-3xl font-bold font-display">{schedule.title}</h1>
        </div>
        <div className="flex items-center gap-2">
          <NeoLinkButton to={`/event/new/${schedule.id}`} variant="primary" size="sm">
            <Plus className="h-4 w-4" aria-hidden="true" /> {isOjt ? 'Add Duty' : 'Add Class'}
          </NeoLinkButton>
          <NeoButton variant="danger" size="sm" onClick={() => setConfirmDelete(true)}>
            <Trash2 className="h-4 w-4" aria-hidden="true" /> Delete
          </NeoButton>
        </div>
      </header>

      <NeoCard padding="md">
        <form onSubmit={handleSaveMeta} className="grid grid-cols-1 sm:grid-cols-3 gap-3 items-end">
          <NeoInput label="Title" required value={title} onChange={(e) => setTitle(e.target.value)} />
          {isOjt ? (
            <>
              <NeoInput label="Company / Site" value={ojtCompany} onChange={(e) => setOjtCompany(e.target.value)} />
              <NeoInput label="Role / Position" value={ojtRole} onChange={(e) => setOjtRole(e.target.value)} />
              <NeoInput label="Supervisor" value={ojtSupervisor} onChange={(e) => setOjtSupervisor(e.target.value)} />
              <NeoInput
                label="Required Hours"
                type="number"
                min={1}
                step="0.5"
                value={ojtRequiredHours}
                onChange={(e) => setOjtRequiredHours(e.target.value)}
              />
              <NeoInput
                label="Hours Already Done"
                type="number"
                min={0}
                step="0.5"
                value={ojtCompletedHours}
                onChange={(e) => setOjtCompletedHours(e.target.value)}
              />
              <NeoInput
                label="Lunch / Break (minutes)"
                type="number"
                min={0}
                max={240}
                value={ojtBreakMinutes}
                onChange={(e) => setOjtBreakMinutes(e.target.value)}
              />
              <NeoInput
                label="Start Date"
                type="date"
                value={startDate}
                onChange={(e) => {
                  setStartDate(e.target.value);
                  if (metaError) setMetaError('');
                }}
              />
              <NeoInput
                label="Target End Date"
                type="date"
                value={endDate}
                onChange={(e) => {
                  setEndDate(e.target.value);
                  if (metaError) setMetaError('');
                }}
              />
            </>
          ) : (
            <>
              <NeoInput label="Term" value={term} onChange={(e) => setTerm(e.target.value)} />
              <NeoInput
                label="Academic Year"
                value={academicYear}
                onChange={(e) => setAcademicYear(e.target.value)}
              />
            </>
          )}
          {metaError && (
            <p role="alert" className="sm:col-span-3 text-xs font-semibold text-[var(--danger)]">
              {metaError}
            </p>
          )}
          <div className="sm:col-span-3 flex justify-end">
            <NeoButton type="submit" variant="teal" size="sm">
              <Save className="h-4 w-4" aria-hidden="true" /> Save Details
            </NeoButton>
          </div>
        </form>
      </NeoCard>

      <section className="space-y-3">
        <h2 className="font-display text-xl font-bold">
          {isOjt ? `Duty Shifts (${sortedEntries.length})` : `Classes (${sortedEntries.length})`}
        </h2>
        {sortedEntries.length === 0 ? (
          <NeoCard padding="md" tone="subtle">
            <p className="text-sm text-[var(--text-muted)]">No classes in this schedule yet.</p>
          </NeoCard>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
            {sortedEntries.map((ev) => (
              <Link key={ev.id} to={`/event/${ev.id}`} className="block">
                <NeoCard padding="md" elevation="sm" className="hover:bg-[var(--bg-subtle)]">
                  <div className="flex items-center gap-2.5">
                    <span
                      className="h-3.5 w-3.5 shrink-0 rounded-full border-2 border-[var(--outline)]"
                      style={{ backgroundColor: argbIntToHex(ev.color) }}
                    />
                    <span className="font-display text-xs font-bold uppercase text-[var(--text-muted)]">
                      {dayNameShort(ev.dayOfWeek)}
                    </span>
                    <span className="text-xs font-semibold text-[var(--text-muted)]">
                      {formatTimeRange(ev.startTime, ev.endTime, use24h)}
                    </span>
                  </div>
                  <p className="font-display text-base font-bold mt-1">{ev.title}</p>
                  {ev.location && (
                    <p className="text-xs text-[var(--text-muted)] mt-0.5">{ev.location}</p>
                  )}
                </NeoCard>
              </Link>
            ))}
          </div>
        )}
      </section>

      <NeoModal open={confirmDelete} title="Delete schedule?" onClose={() => setConfirmDelete(false)}>
        <div className="space-y-4">
          <p className="text-sm text-[var(--text-muted)]">
            Permanently delete "{schedule.title}" and its {sortedEntries.length} classes?
          </p>
          <div className="flex justify-end gap-2">
            <NeoButton variant="danger" onClick={handleDelete}>
              Delete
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
