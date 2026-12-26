import { useEffect, useState } from 'react';
import { calculateWhatIf, type GpaSummary } from '../../domain/gpaCalculator';
import { NeoCard } from '../neo/NeoCard';
import { NeoBadge } from '../neo/NeoBadge';

interface WhatIfSimulatorCardProps {
  summary: GpaSummary;
}

export function WhatIfSimulatorCard({ summary }: WhatIfSimulatorCardProps) {
  const scale = summary.scaleType;
  const defaultTarget = scale === 'philippine' ? 1.25 : scale === 'us' ? 3.7 : 92;
  const [targetGpa, setTargetGpa] = useState(defaultTarget);
  const [remainingUnits, setRemainingUnits] = useState(18);

  useEffect(() => {
    setTargetGpa(scale === 'philippine' ? 1.25 : scale === 'us' ? 3.7 : 92);
  }, [scale]);

  const result = calculateWhatIf({
    currentSummary: summary,
    targetGpa,
    remainingUnits,
    scaleType: scale,
  });

  const presets =
    scale === 'philippine'
      ? [
          { label: 'Summa (1.25)', val: 1.25 },
          { label: 'Magna (1.50)', val: 1.5 },
          { label: 'Cum Laude (1.75)', val: 1.75 },
        ]
      : scale === 'us'
        ? [
            { label: 'Summa (3.90)', val: 3.9 },
            { label: 'Magna (3.70)', val: 3.7 },
            { label: 'Cum Laude (3.50)', val: 3.5 },
          ]
        : [
            { label: 'Highest (96%)', val: 96 },
            { label: 'High (92%)', val: 92 },
            { label: 'Honors (88%)', val: 88 },
          ];

  const toneMap = {
    alreadySecured: 'teal',
    achievable: 'yellow',
    impossible: 'danger',
    unrealistic: 'coral',
  } as const;

  return (
    <NeoCard padding="md" className="h-full flex flex-col justify-between gap-4">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div>
          <h2 className="font-display text-lg font-bold">Grade Goal Calculator</h2>
          <p className="text-xs text-[var(--text-muted)]">
            See what grades you need in your remaining units to hit your goal.
          </p>
        </div>
        <NeoBadge tone={toneMap[result.feasibility]}>{result.honorsStanding}</NeoBadge>
      </div>

      <div className="flex flex-wrap gap-1.5" role="group" aria-label="Honors target presets">
        {presets.map((p) => {
          const selected = Math.abs(targetGpa - p.val) < 0.01;
          return (
            <button
              key={p.label}
              type="button"
              aria-pressed={selected}
              onClick={() => setTargetGpa(p.val)}
              className={`rounded-xl border-2 border-[var(--outline)] px-3 py-1 text-xs font-display font-bold cursor-pointer ${
                selected
                  ? 'bg-[var(--yellow)] text-[#1E293B]'
                  : 'bg-[var(--bg-subtle)]'
              }`}
            >
              {p.label}
            </button>
          );
        })}
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
        <div className="flex flex-col gap-1">
          <label htmlFor="whatif-target" className="text-xs font-semibold">
            Target {scale === 'philippine' ? 'GWA' : 'GPA'} ({scale === 'percentage' ? `${targetGpa}%` : targetGpa.toFixed(2)})
          </label>
          <input
            id="whatif-target"
            type="range"
            min={scale === 'philippine' ? 1 : scale === 'us' ? 1 : 70}
            max={scale === 'philippine' ? 3 : scale === 'us' ? 4 : 100}
            step={scale === 'percentage' ? 0.5 : 0.05}
            value={targetGpa}
            onChange={(e) => setTargetGpa(Number(e.target.value))}
          />
        </div>

        <div className="flex flex-col gap-1">
          <label htmlFor="whatif-units" className="text-xs font-semibold">
            Remaining Units
          </label>
          <input
            id="whatif-units"
            type="number"
            min={0}
            max={300}
            step={0.5}
            value={remainingUnits}
            onChange={(e) => setRemainingUnits(Math.max(0, Number(e.target.value) || 0))}
            className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2 text-sm font-semibold"
          />
        </div>
      </div>

      <div
        className="rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-subtle)] p-3.5 text-sm font-semibold"
        role="status"
      >
        {result.message}
      </div>
    </NeoCard>
  );
}
