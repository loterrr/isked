import { useMemo, useState } from 'react';
import { useLocation, useNavigate } from 'react-router-dom';
import { AlertTriangle, ArrowLeft, Briefcase, GraduationCap, Plus, Save, ScanLine } from 'lucide-react';
import type { ExtractionResult, ExtractedEvent } from '../services/extraction/types';
import { createEmptyExtractedEvent, dayNameToNumber } from '../services/extraction/types';
import type { ImportRecord, ScheduleEntry, ScheduleType } from '../types/models';
import { newId, saveImportedSchedule } from '../data/repositories';
import { colorForCategory } from '../domain/colorUtils';
import { eventError } from '../domain/scheduleValidation';
import { detectAllConflicts } from '../domain/scheduleEngine';
import { useToast } from '../state/ToastContext';
import { NeoButton, NeoLinkButton } from '../components/neo/NeoButton';
import { NeoCard } from '../components/neo/NeoCard';
import { NeoInput } from '../components/neo/NeoInput';
import { EmptyState } from '../components/neo/EmptyState';
import { UnsavedChangesDialog } from '../components/neo/UnsavedChangesDialog';
import { ConflictBanner } from '../components/dashboard/ConflictBanner';
import { ScanZoomComparison } from '../components/scan/ScanZoomComparison';
import { ReviewEventCard } from '../components/scan/ReviewEventCard';

interface ImportReviewLocationState {
  extraction?: ExtractionResult;
  sourceImageDataUrl?: string | null;
  fileName?: string;
  sourceType?: ImportRecord['sourceType'];
}

export function ImportReviewPage() {
  const location = useLocation();
  const navigate = useNavigate();
  const { showToast } = useToast();
  const state = location.state as ImportReviewLocationState | null;

  const [scheduleTitle, setScheduleTitle] = useState('Imported Schedule');
  const [scheduleType, setScheduleType] = useState<ScheduleType>('class');
  const [ojtCompany, setOjtCompany] = useState('');
  const [ojtRequiredHours, setOjtRequiredHours] = useState('486');
  const [term, setTerm] = useState('');
  const [academicYear, setAcademicYear] = useState('');
  const [rows, setRows] = useState<Array<{ rowId: string; event: ExtractedEvent }>>(() =>
    (state?.extraction?.events ?? []).map((event) => ({ rowId: newId(), event })),
  );
  const events = useMemo(() => rows.map((r) => r.event), [rows]);
  const [dirty, setDirty] = useState(Boolean(state?.extraction));
  const [leavePrompt, setLeavePrompt] = useState(false);

  const previewConflicts = useMemo(() => {
    const validEntries: ScheduleEntry[] = events
      .map((ev, idx): ScheduleEntry | null => {
        const dow = dayNameToNumber(ev.day);
        if (
          !dow ||
          eventError({ title: ev.title, weekday: dow, start: ev.startTime, end: ev.endTime }) !==
            null
        ) {
          return null;
        }
        return {
          id: `preview-${idx}`,
          scheduleId: 'preview',
          title: ev.title!,
          description: null,
          dayOfWeek: dow,
          startTime: ev.startTime!,
          endTime: ev.endTime!,
          location: ev.location,
          instructor: ev.instructor,
          category: ev.category ?? 'class',
          color: ev.color ?? colorForCategory(ev.category, idx),
          recurrenceRule: null,
          isAllDay: false,
          createdAt: '',
          updatedAt: '',
        };
      })
      .filter((x): x is ScheduleEntry => x !== null);
    return detectAllConflicts(validEntries);
  }, [events]);

  const extraction = state?.extraction;

  if (!extraction) {
    return (
      <EmptyState
        icon={<ScanLine className="h-7 w-7" aria-hidden="true" />}
        title="Scan Results Unavailable"
        subtitle="Select an image or paste schedule text on the Scan page before reviewing."
      >
        <NeoLinkButton to="/import" variant="primary">
          Scan or Import Schedule
        </NeoLinkButton>
      </EmptyState>
    );
  }

  const handleBack = () => {
    if (dirty) {
      setLeavePrompt(true);
      return;
    }
    navigate('/import');
  };

  const handleSave = async () => {
    if (!scheduleTitle.trim()) {
      showToast('Enter a schedule title.', 'error');
      return;
    }
    if (events.length === 0) {
      showToast('Add at least one class before saving.', 'error');
      return;
    }
    for (let i = 0; i < events.length; i++) {
      const ev = events[i];
      const err = eventError({
        title: ev.title,
        weekday: dayNameToNumber(ev.day),
        start: ev.startTime,
        end: ev.endTime,
      });
      if (err) {
        showToast(`Row #${i + 1}: ${err}`, 'error');
        return;
      }
    }

    const reqMins =
      scheduleType === 'ojt'
        ? Math.max(60, Math.round((Number.parseFloat(ojtRequiredHours) || 486) * 60))
        : null;

    await saveImportedSchedule({
      schedule: {
        title: scheduleTitle.trim(),
        description: `Imported via ${extraction.modelName}`,
        academicYear: scheduleType === 'class' ? academicYear.trim() || null : null,
        term: scheduleType === 'class' ? term.trim() || null : null,
        startDate: null,
        endDate: null,
        isActive: true,
        scheduleType,
        ojtCompany: scheduleType === 'ojt' ? ojtCompany.trim() || null : null,
        ojtRequiredMinutes: reqMins,
        ojtCompletedOffsetMinutes: scheduleType === 'ojt' ? 0 : null,
        ojtBreakMinutes: scheduleType === 'ojt' ? 60 : null,
        ojtDutyMode: scheduleType === 'ojt' ? 'fixed' : null,
      },
      entries: events.map((ev, idx) => ({
        title: ev.title!.trim(),
        description: null,
        dayOfWeek: dayNameToNumber(ev.day)!,
        startTime: ev.startTime!,
        endTime: ev.endTime!,
        location: ev.location,
        instructor: ev.instructor,
        category: ev.category ?? (scheduleType === 'ojt' ? 'ojt' : 'class'),
        color: ev.color ?? colorForCategory(ev.category, idx),
        recurrenceRule: null,
        isAllDay: false,
      })),
      importRecord: {
        fileName: state.fileName ?? 'schedule_import',
        sourceType: state.sourceType ?? 'text',
        processingStatus: 'completed',
        rawText: extraction.rawText,
        confidence: extraction.overallConfidence,
      },
    });

    setDirty(false);
    showToast(`Saved ${events.length} classes to "${scheduleTitle.trim()}"!`, 'success');
    navigate('/schedule', { replace: true });
  };

  const hasSourceImage = Boolean(state.sourceImageDataUrl);

  return (
    <div className="space-y-5">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-3">
          <NeoButton variant="secondary" size="sm" onClick={handleBack} aria-label="Back to scan">
            <ArrowLeft className="h-4 w-4" aria-hidden="true" />
          </NeoButton>
          <div>
            <h1 className="text-2xl sm:text-3xl font-bold font-display">Check Your Classes</h1>
            <p className="text-xs text-[var(--text-muted)]">
              Make sure the subjects, days, and times look right before saving.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-2">
          <NeoButton
            variant="secondary"
            size="sm"
            onClick={() => {
              setRows((prev) => [
                ...prev,
                {
                  rowId: newId(),
                  event: createEmptyExtractedEvent({
                    title: '',
                    day: 'Monday',
                    startTime: '08:00',
                    endTime: '09:30',
                  }),
                },
              ]);
              setDirty(true);
            }}
          >
            <Plus className="h-4 w-4" aria-hidden="true" /> Add Row
          </NeoButton>
          <NeoButton variant="primary" size="sm" onClick={handleSave}>
            <Save className="h-4 w-4" aria-hidden="true" /> Save Schedule
          </NeoButton>
        </div>
      </header>

      <div className={hasSourceImage ? 'grid grid-cols-1 lg:grid-cols-[1fr_1.2fr] gap-5 items-start' : 'space-y-5'}>
        {hasSourceImage && state.sourceImageDataUrl && (
          <div className="lg:sticky lg:top-5">
            <ScanZoomComparison imageDataUrl={state.sourceImageDataUrl} />
          </div>
        )}

        <div className="space-y-4">
          <NeoCard padding="md" className="space-y-3">
            <div className="flex flex-wrap items-center gap-2" role="group" aria-label="Schedule Type">
              <span className="font-display text-xs font-bold uppercase tracking-wide text-[var(--text-muted)] mr-1">
                Schedule Type:
              </span>
              <button
                type="button"
                aria-pressed={scheduleType === 'class'}
                onClick={() => setScheduleType('class')}
                className={`neo-touch-target inline-flex items-center gap-1.5 rounded-xl border-2 border-[var(--outline)] px-3 py-1.5 font-display text-xs font-bold cursor-pointer ${
                  scheduleType === 'class'
                    ? 'bg-[var(--coral-cta)] text-white neo-shadow-sm'
                    : 'bg-[var(--bg-subtle)] text-[var(--text-primary)]'
                }`}
              >
                <GraduationCap className="h-3.5 w-3.5" aria-hidden="true" /> Classes
              </button>
              <button
                type="button"
                aria-pressed={scheduleType === 'ojt'}
                onClick={() => setScheduleType('ojt')}
                className={`neo-touch-target inline-flex items-center gap-1.5 rounded-xl border-2 border-[var(--outline)] px-3 py-1.5 font-display text-xs font-bold cursor-pointer ${
                  scheduleType === 'ojt'
                    ? 'bg-[var(--teal)] text-[#0F172A] neo-shadow-sm'
                    : 'bg-[var(--bg-subtle)] text-[var(--text-primary)]'
                }`}
              >
                <Briefcase className="h-3.5 w-3.5" aria-hidden="true" /> OJT / Internship
              </button>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
              <NeoInput
                label="Schedule Title"
                required
                value={scheduleTitle}
                onChange={(e) => {
                  setScheduleTitle(e.target.value);
                  setDirty(true);
                }}
              />
              {scheduleType === 'ojt' ? (
                <>
                  <NeoInput
                    label="Company / Site (optional)"
                    value={ojtCompany}
                    onChange={(e) => {
                      setOjtCompany(e.target.value);
                      setDirty(true);
                    }}
                    placeholder="Acme Corp"
                  />
                  <NeoInput
                    label="Required OJT Hours"
                    type="number"
                    min={1}
                    step="1"
                    value={ojtRequiredHours}
                    onChange={(e) => {
                      setOjtRequiredHours(e.target.value);
                      setDirty(true);
                    }}
                  />
                </>
              ) : (
                <>
                  <NeoInput
                    label="Term (optional)"
                    value={term}
                    onChange={(e) => {
                      setTerm(e.target.value);
                      setDirty(true);
                    }}
                    placeholder="1st Semester"
                  />
                  <NeoInput
                    label="Academic Year (optional)"
                    value={academicYear}
                    onChange={(e) => {
                      setAcademicYear(e.target.value);
                      setDirty(true);
                    }}
                    placeholder="2026-2027"
                  />
                </>
              )}
            </div>
          </NeoCard>

          {extraction.warnings.length > 0 && (
            <NeoCard padding="md" tone="yellow" className="flex items-start gap-2.5 text-xs">
              <AlertTriangle className="h-4 w-4 shrink-0 mt-0.5" aria-hidden="true" />
              <ul className="space-y-1">
                {extraction.warnings.slice(0, 5).map((w, i) => (
                  <li key={i}>{w}</li>
                ))}
              </ul>
            </NeoCard>
          )}

          <ConflictBanner conflicts={previewConflicts} />

          <div className="space-y-3">
            {rows.map((row, idx) => (
              <ReviewEventCard
                key={row.rowId}
                index={idx}
                event={row.event}
                onChange={(next) => {
                  setRows((prev) =>
                    prev.map((item) => (item.rowId === row.rowId ? { ...item, event: next } : item)),
                  );
                  setDirty(true);
                }}
                onDuplicate={() => {
                  setRows((prev) => [
                    ...prev.slice(0, idx + 1),
                    {
                      rowId: newId(),
                      event: { ...row.event, fieldConfidence: { ...row.event.fieldConfidence } },
                    },
                    ...prev.slice(idx + 1),
                  ]);
                  setDirty(true);
                }}
                onDelete={() => {
                  setRows((prev) => prev.filter((item) => item.rowId !== row.rowId));
                  setDirty(true);
                }}
              />
            ))}
          </div>
        </div>
      </div>

      <UnsavedChangesDialog
        open={leavePrompt}
        onStay={() => setLeavePrompt(false)}
        onDiscard={() => {
          setLeavePrompt(false);
          navigate('/import');
        }}
      />
    </div>
  );
}
