import { useId } from 'react';

interface NeoToggleProps {
  id?: string;
  label: string;
  description?: string;
  checked: boolean;
  disabled?: boolean;
  onChange: (checked: boolean) => void;
}

export function NeoToggle({
  id,
  label,
  description,
  checked,
  disabled = false,
  onChange,
}: NeoToggleProps) {
  const autoId = useId();
  const controlId = id ?? autoId;
  const descId = description ? `${controlId}-desc` : undefined;

  return (
    <div className="flex items-center justify-between gap-4 py-1.5">
      <div className="min-w-0">
        <label
          htmlFor={controlId}
          className="block text-sm font-semibold text-[var(--text-primary)] cursor-pointer"
        >
          {label}
        </label>
        {description && (
          <p id={descId} className="text-xs text-[var(--text-muted)] mt-0.5">
            {description}
          </p>
        )}
      </div>
      <div className="neo-touch-target flex shrink-0 items-center justify-center">
        <button
          id={controlId}
          type="button"
          role="switch"
          aria-checked={checked}
          aria-describedby={descId}
          disabled={disabled}
          onClick={() => onChange(!checked)}
          className={`relative inline-flex h-8 w-14 shrink-0 cursor-pointer items-center rounded-full border-2 border-[var(--outline)] transition-colors disabled:opacity-50 ${
            checked ? 'bg-[var(--teal)]' : 'bg-[var(--bg-subtle)]'
          }`}
        >
          <span
            className={`inline-block h-5 w-5 rounded-full border-2 border-[var(--outline)] bg-white transition-transform ${
              checked ? 'translate-x-7' : 'translate-x-1'
            }`}
          />
        </button>
      </div>
    </div>
  );
}
