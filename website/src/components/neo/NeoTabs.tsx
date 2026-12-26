import React, { useRef } from 'react';

export interface NeoTabItem<T extends string> {
  id: T;
  label: string;
  icon?: React.ReactNode;
}

interface NeoTabsProps<T extends string> {
  items: NeoTabItem<T>[];
  value: T;
  onChange: (value: T) => void;
  ariaLabel?: string;
}

export function NeoTabs<T extends string>({
  items,
  value,
  onChange,
  ariaLabel = 'View tabs',
}: NeoTabsProps<T>) {
  const tabRefs = useRef<Array<HTMLButtonElement | null>>([]);

  const handleKeyDown = (event: React.KeyboardEvent<HTMLButtonElement>, index: number) => {
    if (items.length === 0) return;
    let nextIndex: number | null = null;
    if (event.key === 'ArrowRight') {
      nextIndex = (index + 1) % items.length;
    } else if (event.key === 'ArrowLeft') {
      nextIndex = (index - 1 + items.length) % items.length;
    } else if (event.key === 'Home') {
      nextIndex = 0;
    } else if (event.key === 'End') {
      nextIndex = items.length - 1;
    }
    if (nextIndex !== null) {
      event.preventDefault();
      onChange(items[nextIndex].id);
      tabRefs.current[nextIndex]?.focus();
    }
  };

  return (
    <div
      role="tablist"
      aria-label={ariaLabel}
      className="inline-flex flex-wrap gap-1.5 rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-subtle)] p-1"
    >
      {items.map((item, idx) => {
        const active = item.id === value;
        return (
          <button
            key={item.id}
            ref={(el) => {
              tabRefs.current[idx] = el;
            }}
            type="button"
            role="tab"
            tabIndex={active ? 0 : -1}
            aria-selected={active}
            onClick={() => onChange(item.id)}
            onKeyDown={(e) => handleKeyDown(e, idx)}
            className={`neo-touch-target inline-flex items-center gap-1.5 rounded-xl px-3.5 py-2 text-xs sm:text-sm font-display font-bold transition-colors cursor-pointer ${
              active
                ? 'bg-[var(--coral-cta)] text-white border-2 border-[var(--outline)] neo-shadow-sm'
                : 'text-[var(--text-primary)] border-2 border-transparent hover:bg-[var(--bg-surface)]'
            }`}
          >
            {item.icon}
            <span>{item.label}</span>
          </button>
        );
      })}
    </div>
  );
}
