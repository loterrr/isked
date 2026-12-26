interface IskedLogoProps {
  size?: number;
  className?: string;
}

export function IskedLogo({ size = 44, className = '' }: IskedLogoProps) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 88 88"
      aria-hidden="true"
      className={`shrink-0 ${className}`}
    >
      <rect
        x="4"
        y="13"
        width="80"
        height="71"
        rx="16"
        fill="#FAF6EE"
        stroke="#1E293B"
        strokeWidth="4"
      />
      <path
        d="M6 29C6 19.6112 13.6112 12 23 12H65C74.3888 12 82 19.6112 82 29V37H6V29Z"
        fill="#FF5A36"
        stroke="#1E293B"
        strokeWidth="4"
      />
      <rect x="20" y="4" width="14" height="20" rx="7" fill="#FFC800" stroke="#1E293B" strokeWidth="3.5" />
      <rect x="54" y="4" width="14" height="20" rx="7" fill="#FFC800" stroke="#1E293B" strokeWidth="3.5" />
      <rect x="16" y="46" width="16" height="12" rx="3.5" fill="#FF5A36" stroke="#1E293B" strokeWidth="2.5" />
      <rect x="36" y="46" width="16" height="12" rx="3.5" fill="#00C9A7" stroke="#1E293B" strokeWidth="2.5" />
      <rect x="56" y="46" width="16" height="12" rx="3.5" fill="#FFC800" stroke="#1E293B" strokeWidth="2.5" />
      <rect x="16" y="63" width="16" height="12" rx="3.5" fill="#5C88DA" stroke="#1E293B" strokeWidth="2.5" />
      <rect x="36" y="63" width="16" height="12" rx="3.5" fill="#F46090" stroke="#1E293B" strokeWidth="2.5" />
      <rect x="56" y="63" width="16" height="12" rx="3.5" fill="#A855F7" stroke="#1E293B" strokeWidth="2.5" />
    </svg>
  );
}
