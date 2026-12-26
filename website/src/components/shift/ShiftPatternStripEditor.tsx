import React, { useState } from 'react';
import { ArrowRight, RotateCcw, X } from 'lucide-react';
import type { ShiftTypeDef } from '../../types/models';
import { NeoBadge } from '../neo/NeoBadge';
import { NeoButton } from '../neo/NeoButton';

interface ShiftPatternStripEditorProps {
  legend: ShiftTypeDef[];
  pattern: string[];
  onChange: (next: string[]) => void;
}

export function ShiftPatternStripEditor({
  legend,
  pattern,
  onChange,
}: ShiftPatternStripEditorProps) {
  const [quickInput, setQuickInput] = useState('');
  const legendMap = new Map(legend.map((item) => [item.code, item]));

  const appendCode = (code: string) => {
    onChange([...pattern, code]);
  };

  const removeAt = (index: number) => {
    onChange(pattern.filter((_, i) => i !== index));
  };

  const applyQuickSequence = (event: React.FormEvent) => {
    event.preventDefault();
    const tokens = quickInput
      .toUpperCase()
      .split(/[\s,\->]+/)
      .map((t) => t.trim())
      .filter((t) => t.length > 0 && legendMap.has(t));
    if (tokens.length > 0) {
      onChange(tokens);
      setQuickInput('');
    }
  };

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="flex items-center gap-2">
          <h2 className="font-display text-lg font-bold">Repeating Shift Order</h2>
          <NeoBadge tone="yellow">{pattern.length} Days Cycle</NeoBadge>
        </div>

        <NeoButton
          size="sm"
          variant="ghost"
          disabled={pattern.length === 0}
          onClick={() => onChange([])}
        >
          <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" /> Clear Pattern
        </NeoButton>
      </div>

      {/* Tap to append buttons */}
      <div className="flex flex-wrap items-center gap-2">
        <span className="text-xs font-semibold text-[var(--text-muted)]">Tap to append day:</span>
        {legend.map((item) => (
          <button
            key={item.code}
            type="button"
            onClick={() => appendCode(item.code)}
            className="neo-pressable inline-flex items-center gap-1.5 rounded-xl border-2 border-[#1E293B] px-3 py-1.5 font-display text-xs font-bold text-[#1E293B] neo-shadow-sm cursor-pointer"
            style={{ backgroundColor: item.color }}
          >
            <span>+ {item.code}</span>
            <span className="font-sans font-semibold opacity-80">({item.label})</span>
          </button>
        ))}
      </div>

      {/* Visual arrow sequence matching reference */}
      <div className="rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] p-3">
        {pattern.length === 0 ? (
          <p className="text-sm text-[var(--text-muted)]">
            Empty pattern. Tap legend chips above or paste a sequence like <code>X X D D S S N N</code>.
          </p>
        ) : (
          <div className="flex flex-wrap items-center gap-1.5">
            {pattern.map((code, idx) => {
              const def = legendMap.get(code);
              return (
                <div key={`${code}-${idx}`} className="inline-flex items-center gap-1">
                  <div className="flex flex-col items-center gap-0.5">
                    <button
                      type="button"
                      onClick={() => removeAt(idx)}
                      title="Click to remove day from pattern"
                      aria-label={`Remove day ${idx + 1} (${code})`}
                      className="group relative flex h-10 w-10 items-center justify-center rounded-xl border-2 border-[#1E293B] font-display text-sm font-bold text-[#1E293B] cursor-pointer hover:brightness-95"
                      style={{ backgroundColor: def?.color ?? '#E2E8F0' }}
                    >
                      <span>{code}</span>
                      <span className="flex opacity-90 sm:opacity-0 sm:group-hover:opacity-100 sm:group-focus-visible:opacity-100 absolute -top-1.5 -right-1.5 h-4 w-4 items-center justify-center rounded-full bg-[var(--danger)] text-white transition-opacity">
                        <X className="h-2.5 w-2.5" aria-hidden="true" />
                      </span>
                    </button>
                    <span className="text-[10px] font-bold uppercase text-[var(--text-muted)]">
                      {def?.label ?? '?'}
                    </span>
                  </div>
                  {idx < pattern.length - 1 && (
                    <ArrowRight
                      className="h-3.5 w-3.5 text-[var(--text-muted)] mb-4"
                      aria-hidden="true"
                    />
                  )}
                </div>
              );
            })}
          </div>
        )}
      </div>

      <form onSubmit={applyQuickSequence} className="flex flex-wrap gap-2">
        <input
          type="text"
          aria-label="Quick pattern text"
          value={quickInput}
          onChange={(e) => setQuickInput(e.target.value)}
          placeholder="Or type sequence: X X D D S S N N"
          className="flex-1 min-w-[200px] rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2 text-xs font-semibold"
        />
        <NeoButton type="submit" size="sm" variant="secondary">
          Apply Sequence
        </NeoButton>
      </form>
    </div>
  );
}
