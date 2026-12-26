import { useEffect, useMemo, useState } from 'react';
import { useLiveQuery } from 'dexie-react-hooks';
import { ArrowLeft, Edit3, Plus, SlidersHorizontal, Trash2 } from 'lucide-react';
import { db } from '../data/db';
import { deleteGrade } from '../data/repositories';
import { useOperationalSettings } from '../data/useOperationalSettings';
import { calculateGpa, computeProgressionTrend } from '../domain/gpaCalculator';
import type { Grade } from '../types/models';
import { useToast } from '../state/ToastContext';
import { NeoButton, NeoLinkButton } from '../components/neo/NeoButton';
import { NeoCard } from '../components/neo/NeoCard';
import { NeoBadge } from '../components/neo/NeoBadge';
import { GpaHeroCard } from '../components/grades/GpaHeroCard';
import { GpaProgressionChart } from '../components/grades/GpaProgressionChart';
import { WhatIfSimulatorCard } from '../components/grades/WhatIfSimulatorCard';
import { AddGradeModal } from '../components/grades/AddGradeModal';
import { ScaleSelectorModal } from '../components/grades/ScaleSelectorModal';

export function GradesPage() {
  const { showToast } = useToast();
  const settings = useOperationalSettings();
  const grades = useLiveQuery(() => db.grades.toArray(), []);

  const [selectedTerm, setSelectedTerm] = useState<string>('all');
  const [gradeModalOpen, setGradeModalOpen] = useState(false);
  const [editingGrade, setEditingGrade] = useState<Grade | null>(null);
  const [scaleModalOpen, setScaleModalOpen] = useState(false);

  const scaleType = settings.gpa_scale_type;
  const allGrades = useMemo(
    () =>
      [...(grades ?? [])].sort((a, b) => b.createdAt.localeCompare(a.createdAt)),
    [grades],
  );

  const summary = useMemo(
    () =>
      calculateGpa(
        allGrades.map((g) => ({ grade: g.grade, units: g.units, isPassed: g.isPassed })),
        scaleType,
      ),
    [allGrades, scaleType],
  );

  const progressionTrend = useMemo(
    () =>
      computeProgressionTrend(
        allGrades.map((g) => ({
          term: g.term ?? 'General',
          grade: g.grade,
          units: g.units,
          isPassed: g.isPassed,
          createdAt: new Date(g.createdAt),
        })),
        scaleType,
      ),
    [allGrades, scaleType],
  );

  const terms = useMemo(() => {
    const set = new Set<string>();
    for (const g of allGrades) {
      if (g.term?.trim()) set.add(g.term.trim());
    }
    return Array.from(set).sort();
  }, [allGrades]);

  useEffect(() => {
    if (selectedTerm !== 'all' && !terms.includes(selectedTerm)) {
      setSelectedTerm('all');
    }
  }, [selectedTerm, terms]);

  const filteredGrades = useMemo(() => {
    if (selectedTerm === 'all') return allGrades;
    return allGrades.filter((g) => g.term?.trim() === selectedTerm);
  }, [allGrades, selectedTerm]);

  return (
    <div className="space-y-6">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-3">
          <NeoLinkButton to="/tools" variant="secondary" size="sm" aria-label="Back to tools">
            <ArrowLeft className="h-4 w-4" aria-hidden="true" />
          </NeoLinkButton>
          <div>
            <h1 className="text-2xl sm:text-3xl font-bold font-display">Grades & Honors</h1>
            <p className="text-xs sm:text-sm text-[var(--text-muted)]">
              Track your grades, term trends, and honors goals
            </p>
          </div>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <NeoButton variant="secondary" size="sm" onClick={() => setScaleModalOpen(true)}>
            <SlidersHorizontal className="h-4 w-4" aria-hidden="true" /> Change Scale
          </NeoButton>
          <NeoButton
            variant="primary"
            size="sm"
            onClick={() => {
              setEditingGrade(null);
              setGradeModalOpen(true);
            }}
          >
            <Plus className="h-4 w-4" aria-hidden="true" /> Add Grade
          </NeoButton>
        </div>
      </header>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-5 items-stretch">
        <GpaHeroCard summary={summary} />
        <WhatIfSimulatorCard summary={summary} />
      </div>

      <GpaProgressionChart points={progressionTrend} scaleType={scaleType} />

      <section aria-labelledby="courses-grades-heading" className="space-y-3">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h2 id="courses-grades-heading" className="font-display text-xl font-bold">
            Courses & Grades ({allGrades.length})
          </h2>
          {terms.length > 0 && (
            <div className="flex flex-wrap gap-1.5" role="group" aria-label="Filter by term">
              <button
                type="button"
                aria-pressed={selectedTerm === 'all'}
                onClick={() => setSelectedTerm('all')}
                className={`rounded-xl border-2 border-[var(--outline)] px-3 py-1 text-xs font-display font-bold cursor-pointer ${
                  selectedTerm === 'all' ? 'bg-[var(--coral-cta)] text-white' : 'bg-[var(--bg-subtle)]'
                }`}
              >
                All Terms
              </button>
              {terms.map((t) => (
                <button
                  key={t}
                  type="button"
                  aria-pressed={selectedTerm === t}
                  onClick={() => setSelectedTerm(t)}
                  className={`rounded-xl border-2 border-[var(--outline)] px-3 py-1 text-xs font-display font-bold cursor-pointer ${
                    selectedTerm === t ? 'bg-[var(--coral-cta)] text-white' : 'bg-[var(--bg-subtle)]'
                  }`}
                >
                  {t}
                </button>
              ))}
            </div>
          )}
        </div>

        {filteredGrades.length === 0 ? (
          <NeoCard padding="md" tone="subtle">
            <p className="text-sm text-[var(--text-muted)]">
              No grades recorded yet. Click Add Grade to compute your GPA and honors standing.
            </p>
          </NeoCard>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
            {filteredGrades.map((g) => (
              <NeoCard key={g.id} padding="md" elevation="sm" className="flex items-start justify-between gap-3">
                <div className="min-w-0">
                  <div className="flex flex-wrap items-center gap-1.5 mb-1">
                    {g.courseCode && <NeoBadge tone="purple">{g.courseCode}</NeoBadge>}
                    {g.term && <NeoBadge tone="neutral">{g.term}</NeoBadge>}
                    <NeoBadge tone={g.isPassed ? 'teal' : 'danger'}>
                      {g.isPassed ? 'Passed' : 'Failed'}
                    </NeoBadge>
                  </div>
                  <h3 className="font-display text-base font-bold">{g.subjectTitle}</h3>
                  <p className="text-xs text-[var(--text-muted)] mt-0.5">
                    Grade: <strong>{scaleType === 'percentage' ? `${g.grade}%` : g.grade.toFixed(2)}</strong> ·{' '}
                    {g.units} units
                  </p>
                </div>

                <div className="flex items-center gap-1">
                  <button
                    type="button"
                    aria-label={`Edit ${g.subjectTitle}`}
                    onClick={() => {
                      setEditingGrade(g);
                      setGradeModalOpen(true);
                    }}
                    className="neo-touch-target rounded-lg p-1.5 hover:bg-[var(--bg-subtle)] cursor-pointer"
                  >
                    <Edit3 className="h-4 w-4" aria-hidden="true" />
                  </button>
                  <button
                    type="button"
                    aria-label={`Delete ${g.subjectTitle}`}
                    onClick={() => {
                      void deleteGrade(g.id);
                      showToast('Grade deleted.', 'info', {
                        label: 'Undo',
                        onClick: () => {
                          void db.grades.put(g);
                        },
                      });
                    }}
                    className="neo-touch-target rounded-lg p-1.5 text-[var(--danger)] hover:bg-[var(--danger-soft)] cursor-pointer"
                  >
                    <Trash2 className="h-4 w-4" aria-hidden="true" />
                  </button>
                </div>
              </NeoCard>
            ))}
          </div>
        )}
      </section>

      <AddGradeModal
        open={gradeModalOpen}
        scaleType={scaleType}
        existing={editingGrade}
        onClose={() => setGradeModalOpen(false)}
      />
      <ScaleSelectorModal
        open={scaleModalOpen}
        currentScale={scaleType}
        onClose={() => setScaleModalOpen(false)}
      />
    </div>
  );
}
