import React from 'react';
import { Link, type LinkProps } from 'react-router-dom';

export type NeoButtonVariant = 'primary' | 'secondary' | 'teal' | 'yellow' | 'danger' | 'ghost';

interface NeoStyleProps {
  variant?: NeoButtonVariant;
  size?: 'sm' | 'md' | 'lg';
  pill?: boolean;
  fullWidth?: boolean;
  className?: string;
}

interface NeoButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement>, NeoStyleProps {}

interface NeoLinkButtonProps extends LinkProps, NeoStyleProps {}

const VARIANT_CLASSES: Record<NeoButtonVariant, string> = {
  primary: 'bg-[var(--coral-cta)] text-white neo-border neo-shadow-sm hover:brightness-105',
  secondary:
    'bg-[var(--bg-surface)] text-[var(--text-primary)] neo-border neo-shadow-sm hover:bg-[var(--bg-subtle)]',
  teal: 'bg-[var(--teal)] text-[#1E293B] neo-border neo-shadow-sm hover:brightness-105',
  yellow: 'bg-[var(--yellow)] text-[#1E293B] neo-border neo-shadow-sm hover:brightness-105',
  danger: 'bg-[var(--danger)] text-white neo-border neo-shadow-sm hover:brightness-105',
  ghost:
    'bg-transparent text-[var(--text-primary)] border-2 border-transparent hover:border-[var(--outline)] hover:bg-[var(--bg-subtle)]',
};

const SIZE_CLASSES: Record<NonNullable<NeoStyleProps['size']>, string> = {
  sm: 'px-3 py-1.5 text-xs min-h-[36px]',
  md: 'px-4 py-2.5 text-sm min-h-[44px]',
  lg: 'px-5 py-3 text-base min-h-[48px]',
};

export function neoButtonClasses({
  variant = 'primary',
  size = 'md',
  pill = false,
  fullWidth = false,
  className = '',
}: NeoStyleProps = {}): string {
  return `neo-pressable neo-touch-target inline-flex items-center justify-center gap-2 font-semibold cursor-pointer no-underline disabled:opacity-50 disabled:cursor-not-allowed ${
    pill ? 'rounded-full' : 'rounded-xl'
  } ${VARIANT_CLASSES[variant]} ${SIZE_CLASSES[size]} ${fullWidth ? 'w-full' : ''} ${className}`;
}

export function NeoButton({
  variant = 'primary',
  size = 'md',
  pill = false,
  fullWidth = false,
  type = 'button',
  className = '',
  children,
  ...props
}: NeoButtonProps) {
  return (
    <button
      type={type}
      className={neoButtonClasses({ variant, size, pill, fullWidth, className })}
      {...props}
    >
      {children}
    </button>
  );
}

export function NeoLinkButton({
  variant = 'primary',
  size = 'md',
  pill = false,
  fullWidth = false,
  className = '',
  children,
  ...props
}: NeoLinkButtonProps) {
  return (
    <Link
      className={neoButtonClasses({ variant, size, pill, fullWidth, className })}
      {...props}
    >
      {children}
    </Link>
  );
}
