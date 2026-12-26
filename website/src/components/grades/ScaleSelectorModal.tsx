import { useEffect, useState } from 'react';
import type { GpaScaleType } from '../../types/models';
import { setGpaScaleSafely } from '../../data/operationalSettings';
import { NeoModal } from '../neo/NeoModal';
import { NeoButton } from '../neo/NeoButton';

interface ScaleSelectorModalProps {
  open: boolean;
  currentScale: GpaScaleType;
  onClose: () => void;
}

const SCALES: Array<{ id: GpaScaleType; title: string; subtitle: string }> = [
  { id: 'philippine', title: 'Philippine (1.0 – 5.0)', subtitle: '1.00 highest, 3.00 passing' },
  { id: 'us', title: 'US Standard (4.0)', subtitle: '4.00 A, 2.00 C passing' },
  { id: 'percentage', title: 'Percentage (100%)', subtitle: '100% highest, 75% passing' },
];

export function ScaleSelectorModal({
  open,
  currentScale,
  onClose,
}: ScaleSelectorModalProps) {
  const [errorMsg, setErrorMsg] = useState('');

  useEffect(() => {
    if (open) setErrorMsg('');
  }, [open]);

  const handleSelect = async (scale: GpaScaleType) => {
    setErrorMsg('');
    try {
      await setGpaScaleSafely(scale);
      onClose();
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Could not change grading scale.');
    }
  };

  return (
    <NeoModal open={open} title="Select Grading Scale" onClose={onClose}>
      <div className="space-y-3">
        {SCALES.map((item) => {
          const active = currentScale === item.id;
          return (
            <button
              key={item.id}
              type="button"
              aria-pressed={active}
              onClick={() => {
                void handleSelect(item.id);
              }}
              className={`w-full rounded-2xl border-2 border-[var(--outline)] p-3.5 text-left cursor-pointer ${
                active ? 'bg-[var(--yellow-soft)] neo-shadow-sm' : 'bg-[var(--bg-surface)] hover:bg-[var(--bg-subtle)]'
              }`}
            >
              <p className="font-display font-bold text-base text-[var(--text-primary)]">
                {item.title}
              </p>
              <p className="text-xs text-[var(--text-muted)]">{item.subtitle}</p>
            </button>
          );
        })}

        {errorMsg && (
          <p role="alert" className="rounded-xl border-2 border-[var(--danger)] bg-[var(--danger-soft)] p-2.5 text-xs font-bold text-[var(--danger)]">
            {errorMsg}
          </p>
        )}

        <div className="flex justify-end pt-1">
          <NeoButton variant="secondary" size="sm" onClick={onClose}>
            Close
          </NeoButton>
        </div>
      </div>
    </NeoModal>
  );
}
