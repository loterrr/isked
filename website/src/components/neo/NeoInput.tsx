import React, { useId } from 'react';

interface NeoInputProps extends React.InputHTMLAttributes<HTMLInputElement> {
  label: string;
  hint?: string;
  errorText?: string;
}

export function NeoInput({
  label,
  hint,
  errorText,
  id,
  className = '',
  ...props
}: NeoInputProps) {
  const autoId = useId();
  const inputId = id ?? autoId;
  const hintId = hint ? `${inputId}-hint` : undefined;
  const errId = errorText ? `${inputId}-err` : undefined;
  const describedBy = [hintId, errId].filter(Boolean).join(' ') || undefined;

  return (
    <div className="neo-field-group flex flex-col gap-1">
      <label htmlFor={inputId} className="text-[13px] font-semibold text-[var(--text-primary)]">
        {label}
      </label>
      {hint && (
        <span id={hintId} className="text-xs text-[var(--text-muted)]">
          {hint}
        </span>
      )}
      <input
        id={inputId}
        aria-describedby={describedBy}
        aria-invalid={errorText ? 'true' : 'false'}
        className={`neo-control rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3.5 py-2.5 text-sm text-[var(--text-primary)] placeholder:text-[var(--text-muted)] ${className}`}
        {...props}
      />
      {errorText && (
        <p id={errId} className="text-xs font-semibold text-[var(--danger)]" role="alert">
          {errorText}
        </p>
      )}
    </div>
  );
}
