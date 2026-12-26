import React from 'react';
import { NavLink, useLocation } from 'react-router-dom';
import {
  Home,
  CalendarDays,
  ScanLine,
  Timer,
  Settings,
} from 'lucide-react';
import { IskedLogo } from '../neo/IskedLogo';

interface AppShellProps {
  children: React.ReactNode;
  activeTimerBadge?: string | null;
}

const NAV_ITEMS = [
  { to: '/', label: 'Home', desktopLabel: 'Home', icon: Home, end: true },
  { to: '/schedule', label: 'Schedule', desktopLabel: 'Schedule', icon: CalendarDays, end: false },
  { to: '/import', label: 'Scan', desktopLabel: 'Scan Photo', icon: ScanLine, end: false },
  { to: '/tools', label: 'Tools', desktopLabel: 'Tools', icon: Timer, end: false },
  { to: '/settings', label: 'Settings', desktopLabel: 'Settings', icon: Settings, end: false },
];

export function AppShell({ children, activeTimerBadge }: AppShellProps) {
  const location = useLocation();

  const isNavActive = (itemTo: string, end: boolean) => {
    if (end) return location.pathname === '/';
    if (itemTo === '/schedule') {
      return (
        location.pathname.startsWith('/schedule') ||
        location.pathname.startsWith('/schedules') ||
        location.pathname.startsWith('/event')
      );
    }
    if (itemTo === '/tools') {
      return (
        location.pathname.startsWith('/tools') ||
        location.pathname.startsWith('/grades') ||
        location.pathname.startsWith('/study-timer')
      );
    }
    return location.pathname.startsWith(itemTo);
  };

  return (
    <div className="min-h-dvh flex flex-col md:flex-row memphis-dots">
      <a href="#main-content" className="skip-link visually-hidden">
        Skip to main content
      </a>

      {/* Desktop & tablet navigation rail/sidebar */}
      <aside className="hidden md:flex md:w-20 lg:w-64 shrink-0 flex-col border-r-2 border-[var(--outline)] bg-[var(--bg-surface)] sticky top-0 h-dvh">
        <div className="flex items-center gap-3 px-4 py-5 border-b-2 border-[var(--outline)]">
          <IskedLogo size={40} />
          <div className="hidden lg:block min-w-0">
            <p className="font-display text-xl font-bold leading-none">iSked</p>
            <p className="text-xs font-medium text-[var(--text-muted)] mt-1 truncate">
              Works without internet
            </p>
          </div>
        </div>

        <nav aria-label="Primary" className="flex-1 flex flex-col gap-1.5 p-3">
          {NAV_ITEMS.map((item) => {
            const Icon = item.icon;
            const active = isNavActive(item.to, item.end);
            return (
              <NavLink
                key={item.to}
                to={item.to}
                aria-label={item.desktopLabel}
                aria-current={active ? 'page' : undefined}
                title={item.desktopLabel}
                className={`neo-touch-target flex items-center gap-3 rounded-xl px-3 py-2.5 font-display text-sm font-bold transition-colors border-2 ${
                  active
                    ? 'bg-[var(--coral-cta)] text-white border-[var(--outline)] neo-shadow-sm'
                    : 'border-transparent text-[var(--text-primary)] hover:bg-[var(--bg-subtle)] hover:border-[var(--outline)]'
                }`}
              >
                <Icon className="h-5 w-5 shrink-0" aria-hidden="true" />
                <span className="hidden lg:inline">{item.desktopLabel}</span>
              </NavLink>
            );
          })}
        </nav>

        {activeTimerBadge && (
          <div className="p-3 border-t-2 border-[var(--outline)]">
            <NavLink
              to="/study-timer/focus"
              aria-label={`Active study timer ${activeTimerBadge}`}
              title={`Active study timer: ${activeTimerBadge}`}
              className="flex items-center justify-center lg:justify-between gap-2 rounded-xl border-2 border-[var(--outline)] bg-[var(--teal)] px-3 py-2 text-xs font-bold text-[#1E293B] neo-shadow-sm"
            >
              <Timer className="h-4 w-4 shrink-0" aria-hidden="true" />
              <span className="hidden lg:inline truncate">{activeTimerBadge}</span>
            </NavLink>
          </div>
        )}
      </aside>

      {/* Main workspace */}
      <div className="flex-1 flex flex-col min-w-0 pb-20 md:pb-0">
        <main id="main-content" tabIndex={-1} className="flex-1 mx-auto w-full max-w-7xl px-4 py-3 sm:px-6 sm:py-4 lg:px-8 focus:outline-none">
          {children}
        </main>
      </div>

      {/* Mobile bottom 5-tab navigation */}
      <nav
        aria-label="Mobile tabs"
        className="md:hidden fixed bottom-0 inset-x-0 z-40 border-t-2 border-[var(--outline)] bg-[var(--bg-surface)] px-2 py-1.5 flex items-center justify-around"
      >
        {NAV_ITEMS.map((item) => {
          const Icon = item.icon;
          const active = isNavActive(item.to, item.end);
          return (
            <NavLink
              key={item.to}
              to={item.to}
              aria-current={active ? 'page' : undefined}
              className={`neo-touch-target flex flex-col items-center justify-center gap-0.5 rounded-xl px-2.5 py-1.5 text-[11px] font-display font-bold ${
                active ? 'bg-[var(--coral-soft)] text-[var(--coral-ink)]' : 'text-[var(--text-muted)]'
              }`}
            >
              <Icon className="h-5 w-5" aria-hidden="true" />
              <span>{item.label}</span>
            </NavLink>
          );
        })}
      </nav>
    </div>
  );
}
