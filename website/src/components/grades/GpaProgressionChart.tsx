import { useState } from 'react';
import type { TermGpaPoint } from '../../domain/gpaCalculator';
import type { GpaScaleType } from '../../types/models';
import { NeoCard } from '../neo/NeoCard';
import { NeoTabs } from '../neo/NeoTabs';

interface GpaProgressionChartProps {
  points: TermGpaPoint[];
  scaleType: GpaScaleType;
}

export function GpaProgressionChart({ points, scaleType }: GpaProgressionChartProps) {
  const [metric, setMetric] = useState<'cumulative' | 'term'>('cumulative');

  if (points.length === 0) return null;

  const width = 640;
  const height = 228;
  const padL = 56;
  const padR = 56;
  const padT = 26;
  const padB = 34;

  const values = points.map((p) => (metric === 'cumulative' ? p.cumulativeGpa : p.termGpa));
  const minBound =
    scaleType === 'philippine' ? 1 : scaleType === 'us' ? 0 : Math.max(0, Math.min(...values) - 10);
  const maxBound =
    scaleType === 'philippine'
      ? Math.max(3, Math.ceil(Math.max(...values)))
      : scaleType === 'us'
        ? 4
        : 100;

  const xFor = (i: number) =>
    points.length === 1
      ? (padL + (width - padR)) / 2
      : padL + (i / (points.length - 1)) * (width - padL - padR);

  const yFor = (val: number) => {
    const ratio = (val - minBound) / Math.max(0.01, maxBound - minBound);
    // For Philippine 1.0-5.0, 1.0 is top (highest performance).
    const norm = scaleType === 'philippine' ? ratio : 1 - ratio;
    return padT + norm * (height - padT - padB);
  };

  const coords = points.map((p, i) => ({
    x: xFor(i),
    y: yFor(metric === 'cumulative' ? p.cumulativeGpa : p.termGpa),
    val: metric === 'cumulative' ? p.cumulativeGpa : p.termGpa,
    label: p.termName,
  }));

  const polylinePoints = coords.map((c) => `${c.x},${c.y}`).join(' ');

  return (
    <NeoCard padding="md" className="space-y-3">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <h2 className="font-display text-lg font-bold">GPA Progression</h2>
        <NeoTabs<'cumulative' | 'term'>
          value={metric}
          onChange={setMetric}
          ariaLabel="Progression metric"
          items={[
            { id: 'cumulative', label: 'Cumulative' },
            { id: 'term', label: 'Per Term' },
          ]}
        />
      </div>

      <figure className="space-y-2">
        <svg
          viewBox={`0 0 ${width} ${height}`}
          role="img"
          aria-label="GPA progression line chart across semesters"
          className="w-full h-auto overflow-visible"
        >
          {[0, 0.5, 1].map((frac) => {
            const y = padT + frac * (height - padT - padB);
            const rawVal =
              scaleType === 'philippine'
                ? minBound + frac * (maxBound - minBound)
                : maxBound - frac * (maxBound - minBound);
            return (
              <g key={frac}>
                <line
                  x1={padL}
                  y1={y}
                  x2={width - padR}
                  y2={y}
                  stroke="currentColor"
                  strokeOpacity={0.18}
                  strokeDasharray="4 4"
                />
                <text
                  x={padL - 8}
                  y={y + 4}
                  textAnchor="end"
                  fontSize="11"
                  fill="currentColor"
                  opacity={0.7}
                >
                  {scaleType === 'percentage' ? `${Math.round(rawVal)}%` : rawVal.toFixed(1)}
                </text>
              </g>
            );
          })}

          {coords.length > 1 && (
            <polyline
              fill="none"
              stroke="var(--coral)"
              strokeWidth="4"
              strokeLinecap="round"
              strokeLinejoin="round"
              points={polylinePoints}
            />
          )}

          {coords.map((c, idx) => (
            <g key={idx}>
              <circle
                cx={c.x}
                cy={c.y}
                r="6.5"
                fill="var(--yellow)"
                stroke="var(--outline)"
                strokeWidth="2.5"
              />
              <text
                x={c.x}
                y={c.y - 12}
                textAnchor="middle"
                fontSize="11"
                fontWeight="700"
                fill="currentColor"
              >
                {scaleType === 'percentage' ? `${c.val.toFixed(1)}%` : c.val.toFixed(2)}
              </text>
              <text
                x={c.x}
                y={height - 10}
                textAnchor="middle"
                fontSize="10.5"
                fill="currentColor"
                opacity={0.75}
              >
                {c.label.length > 14 ? `${c.label.slice(0, 13)}…` : c.label}
              </text>
            </g>
          ))}
        </svg>

        <figcaption className="text-xs text-[var(--text-muted)]">
          Showing {metric === 'cumulative' ? 'running cumulative' : 'per-term'} standing across{' '}
          {points.length} academic {points.length === 1 ? 'term' : 'terms'}.
        </figcaption>
      </figure>

      <details className="text-xs">
        <summary className="cursor-pointer font-display font-bold text-[var(--coral-ink)]">
          View GPA data table
        </summary>
        <div className="mt-2 overflow-x-auto">
          <table className="w-full border-collapse text-left">
            <thead>
              <tr className="border-b-2 border-[var(--outline)]">
                <th scope="col" className="py-1.5 pr-3">Term</th>
                <th scope="col" className="py-1.5 pr-3">Term GPA</th>
                <th scope="col" className="py-1.5 pr-3">Cumulative</th>
                <th scope="col" className="py-1.5">Units</th>
              </tr>
            </thead>
            <tbody>
              {points.map((p) => (
                <tr key={p.termName} className="border-b border-[var(--border-soft)]">
                  <td className="py-1.5 pr-3 font-semibold">{p.termName}</td>
                  <td className="py-1.5 pr-3">
                    {scaleType === 'percentage' ? `${p.termGpa.toFixed(1)}%` : p.termGpa.toFixed(2)}
                  </td>
                  <td className="py-1.5 pr-3">
                    {scaleType === 'percentage'
                      ? `${p.cumulativeGpa.toFixed(1)}%`
                      : p.cumulativeGpa.toFixed(2)}
                  </td>
                  <td className="py-1.5">{p.termUnits}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </details>
    </NeoCard>
  );
}
