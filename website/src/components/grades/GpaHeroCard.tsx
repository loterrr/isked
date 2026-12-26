import { Award } from 'lucide-react';
import type { GpaSummary } from '../../domain/gpaCalculator';
import { NeoCard } from '../neo/NeoCard';
import { NeoBadge } from '../neo/NeoBadge';

export function GpaHeroCard({ summary }: { summary: GpaSummary }) {
  const label = summary.scaleType === 'philippine' ? 'Cumulative GWA' : 'Cumulative GPA';
  const scaleBadge =
    summary.scaleType === 'philippine'
      ? 'PH 1.0–5.0 Scale'
      : summary.scaleType === 'us'
        ? 'US 4.0 Scale'
        : 'Percentage 100%';

  const formattedGpa =
    summary.totalSubjects === 0
      ? '—'
      : summary.scaleType === 'percentage'
        ? `${summary.gpa.toFixed(1)}%`
        : summary.gpa.toFixed(2);

  return (
    <NeoCard elevation="lg" padding="lg" tone="purple" className="h-full flex flex-col justify-between gap-4">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <NeoBadge tone="purple">{scaleBadge}</NeoBadge>
        <NeoBadge tone="yellow">
          <Award className="h-3.5 w-3.5" aria-hidden="true" />
          {summary.honorsStanding}
        </NeoBadge>
      </div>

      <div>
        <p className="text-xs font-bold uppercase tracking-wider text-[var(--text-muted)]">
          {label}
        </p>
        <p className="font-display text-4xl sm:text-5xl font-bold mt-1">{formattedGpa}</p>
      </div>

      <div className="grid grid-cols-3 gap-2 text-center text-xs">
        <div className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] p-2">
          <p className="font-display text-lg font-bold">{summary.totalUnits}</p>
          <p className="text-[var(--text-muted)]">Units</p>
        </div>
        <div className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] p-2">
          <p className="font-display text-lg font-bold">{summary.totalSubjects}</p>
          <p className="text-[var(--text-muted)]">Courses</p>
        </div>
        <div className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] p-2">
          <p className="font-display text-lg font-bold">{summary.passedSubjects}</p>
          <p className="text-[var(--text-muted)]">Passed</p>
        </div>
      </div>
    </NeoCard>
  );
}
