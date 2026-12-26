import { Plus, Trash2 } from 'lucide-react';
import type { ShiftTypeDef } from '../../types/models';
import { NeoButton } from '../neo/NeoButton';
import { NeoBadge } from '../neo/NeoBadge';

interface ShiftLegendEditorProps {
  legend: ShiftTypeDef[];
  onChange: (next: ShiftTypeDef[]) => void;
}

const PASTEL_SWATCHES = [
  '#BBF7D0',
  '#FEF08A',
  '#BFDBFE',
  '#E2E8F0',
  '#FECACA',
  '#DDD6FE',
  '#FED7AA',
  '#FBCFE8',
];

export function ShiftLegendEditor({ legend, onChange }: ShiftLegendEditorProps) {
  const updateRow = (idx: number, patch: Partial<ShiftTypeDef>) => {
    const next = legend.map((item, i) => (i === idx ? { ...item, ...patch } : item));
    onChange(next);
  };

  const addRow = () => {
    const taken = new Set(legend.map((l) => l.code));
    const candidate = ['A', 'B', 'C', 'E', 'M', 'W'].find((c) => !taken.has(c)) ?? `S${legend.length + 1}`;
    onChange([
      ...legend,
      {
        code: candidate,
        label: 'SHIFT',
        isOff: false,
        startTime: '08:00',
        endTime: '16:00',
        color: PASTEL_SWATCHES[legend.length % PASTEL_SWATCHES.length],
      },
    ]);
  };

  const removeRow = (idx: number) => {
    if (legend.length <= 1) return;
    onChange(legend.filter((_, i) => i !== idx));
  };

  return (
    <div className="space-y-3">
      <div className="flex items-center justify-between gap-2">
        <div>
          <h2 className="font-display text-lg font-bold">Shift Types & Times</h2>
          <p className="text-xs text-[var(--text-muted)]">
            Set your shift codes, work hours (overnight supported), or day-off codes.
          </p>
        </div>
        <NeoButton size="sm" variant="secondary" onClick={addRow}>
          <Plus className="h-3.5 w-3.5" aria-hidden="true" /> Add Code
        </NeoButton>
      </div>

      <div className="space-y-2.5">
        {legend.map((item, idx) => {
          const isOvernight =
            !item.isOff && item.startTime && item.endTime && item.endTime < item.startTime;
          return (
            <div
              key={idx}
              className="rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] p-3 flex flex-wrap items-center gap-2.5"
            >
              <input
                type="text"
                aria-label={`Shift code ${idx + 1}`}
                maxLength={4}
                value={item.code}
                onChange={(e) => updateRow(idx, { code: e.target.value.toUpperCase().trim() })}
                className="w-16 rounded-xl border-2 border-[#1E293B] px-2 py-1.5 text-center font-display text-sm font-bold text-[#1E293B]"
                style={{ backgroundColor: item.color }}
              />

              <input
                type="text"
                aria-label={`Shift label ${idx + 1}`}
                value={item.label}
                onChange={(e) => updateRow(idx, { label: e.target.value })}
                placeholder="Label (e.g. DAY)"
                className="min-w-[110px] flex-1 rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-subtle)] px-3 py-1.5 text-sm font-semibold"
              />

              <label className="inline-flex items-center gap-1.5 text-xs font-bold cursor-pointer px-2 py-1 rounded-lg border-2 border-[var(--outline)] bg-[var(--bg-subtle)]">
                <input
                  type="checkbox"
                  checked={item.isOff}
                  onChange={(e) =>
                    updateRow(idx, {
                      isOff: e.target.checked,
                      startTime: e.target.checked ? '' : item.startTime || '08:00',
                      endTime: e.target.checked ? '' : item.endTime || '16:00',
                    })
                  }
                />
                <span>OFF</span>
              </label>

              {!item.isOff && (
                <div className="flex flex-wrap items-center gap-1.5">
                  <input
                    type="time"
                    aria-label={`${item.label || item.code} start time`}
                    value={item.startTime}
                    onChange={(e) => updateRow(idx, { startTime: e.target.value })}
                    className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-2.5 py-1.5 text-xs font-semibold"
                  />
                  <span className="text-xs font-bold">–</span>
                  <input
                    type="time"
                    aria-label={`${item.label || item.code} end time`}
                    value={item.endTime}
                    onChange={(e) => updateRow(idx, { endTime: e.target.value })}
                    className="rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-2.5 py-1.5 text-xs font-semibold"
                  />
                  {isOvernight && <NeoBadge tone="blue">Overnight</NeoBadge>}
                </div>
              )}

              <div className="flex items-center gap-1 ml-auto">
                {PASTEL_SWATCHES.slice(0, 5).map((sw) => (
                  <button
                    key={sw}
                    type="button"
                    aria-label={`Color ${sw}`}
                    onClick={() => updateRow(idx, { color: sw })}
                    className={`h-6 w-6 rounded-full border-2 border-[#1E293B] cursor-pointer ${
                      item.color.toUpperCase() === sw ? 'ring-2 ring-[var(--outline)]' : ''
                    }`}
                    style={{ backgroundColor: sw }}
                  />
                ))}
                <input
                  type="color"
                  aria-label={`Custom color for ${item.code}`}
                  value={item.color}
                  onChange={(e) => updateRow(idx, { color: e.target.value })}
                  className="h-7 w-7 cursor-pointer rounded-lg border-2 border-[var(--outline)] bg-transparent p-0"
                />
                <button
                  type="button"
                  disabled={legend.length <= 1}
                  onClick={() => removeRow(idx)}
                  aria-label={`Remove ${item.code}`}
                  className="neo-touch-target ml-1 rounded-lg p-1.5 text-[var(--text-muted)] hover:bg-[var(--danger-soft)] hover:text-[var(--danger)] disabled:opacity-40 cursor-pointer"
                >
                  <Trash2 className="h-4 w-4" aria-hidden="true" />
                </button>
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
}
