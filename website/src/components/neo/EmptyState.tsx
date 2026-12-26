import React from 'react';
import { NeoCard } from './NeoCard';
import { NeoButton } from './NeoButton';

interface EmptyStateProps {
  icon: React.ReactNode;
  title: string;
  subtitle: string;
  actionLabel?: string;
  onAction?: () => void;
  isError?: boolean;
  children?: React.ReactNode;
}

export function EmptyState({
  icon,
  title,
  subtitle,
  actionLabel,
  onAction,
  isError = false,
  children,
}: EmptyStateProps) {
  return (
    <NeoCard
      padding="lg"
      tone={isError ? 'coral' : 'default'}
      className="flex flex-col items-center text-center gap-3 max-w-xl mx-auto"
    >
      <div className="flex h-14 w-14 items-center justify-center rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-subtle)]">
        {icon}
      </div>
      <h2 className="text-xl font-bold font-display">{title}</h2>
      <p className="text-sm text-[var(--text-muted)] max-w-md">{subtitle}</p>
      {actionLabel && onAction && (
        <NeoButton variant={isError ? 'danger' : 'primary'} onClick={onAction} className="mt-1">
          {actionLabel}
        </NeoButton>
      )}
      {children}
    </NeoCard>
  );
}
