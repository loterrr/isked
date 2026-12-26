import React from 'react';

interface NeoCardProps extends React.HTMLAttributes<HTMLDivElement> {
  elevation?: 'sm' | 'md' | 'lg' | 'none';
  tone?: 'default' | 'subtle' | 'coral' | 'teal' | 'yellow' | 'purple' | 'danger';
  padding?: 'none' | 'sm' | 'md' | 'lg';
}

const TONE_MAP: Record<NonNullable<NeoCardProps['tone']>, string> = {
  default: 'bg-[var(--bg-surface)]',
  subtle: 'bg-[var(--bg-subtle)]',
  coral: 'bg-[var(--coral-soft)]',
  teal: 'bg-[var(--teal-soft)]',
  yellow: 'bg-[var(--yellow-soft)]',
  purple: 'bg-[var(--purple-soft)]',
  danger: 'bg-[var(--danger-soft)]',
};

const PAD_MAP: Record<NonNullable<NeoCardProps['padding']>, string> = {
  none: '',
  sm: 'p-3',
  md: 'p-4 sm:p-5',
  lg: 'p-5 sm:p-6',
};

const SHADOW_MAP: Record<NonNullable<NeoCardProps['elevation']>, string> = {
  none: '',
  sm: 'neo-shadow-sm',
  md: 'neo-shadow',
  lg: 'neo-shadow-lg',
};

export function NeoCard({
  elevation = 'md',
  tone = 'default',
  padding = 'md',
  className = '',
  children,
  ...props
}: NeoCardProps) {
  return (
    <div
      className={`rounded-2xl neo-border ${TONE_MAP[tone]} ${PAD_MAP[padding]} ${SHADOW_MAP[elevation]} ${className}`}
      {...props}
    >
      {children}
    </div>
  );
}
