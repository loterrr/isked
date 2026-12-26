import React from 'react';

interface NeoBadgeProps {
  children: React.ReactNode;
  tone?: 'coral' | 'teal' | 'yellow' | 'purple' | 'blue' | 'pink' | 'danger' | 'neutral';
  className?: string;
}

const TONE_CLASSES: Record<NonNullable<NeoBadgeProps['tone']>, string> = {
  coral: 'bg-[#D83818] text-white',
  teal: 'bg-[#00C9A7] text-[#1E293B]',
  yellow: 'bg-[#FFC800] text-[#1E293B]',
  purple: 'bg-[#7E22CE] text-white',
  blue: 'bg-[#2F5DB8] text-white',
  pink: 'bg-[#BE185D] text-white',
  danger: 'bg-[#C82828] text-white',
  neutral: 'bg-[var(--bg-subtle)] text-[var(--text-primary)]',
};

export function NeoBadge({ children, tone = 'neutral', className = '' }: NeoBadgeProps) {
  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full border-[1.5px] border-[var(--outline)] px-2.5 py-0.5 font-display text-[11px] font-bold uppercase tracking-wider ${TONE_CLASSES[tone]} ${className}`}
    >
      {children}
    </span>
  );
}
