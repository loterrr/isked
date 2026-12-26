import { useEffect } from 'react';
import { Briefcase, CalendarDays, Calculator, Lock, ScanLine, Timer } from 'lucide-react';
import { IskedLogo } from '../components/neo/IskedLogo';
import { NeoBadge } from '../components/neo/NeoBadge';
import { NeoCard } from '../components/neo/NeoCard';
import { neoButtonClasses } from '../components/neo/NeoButton';
import { AppDemo } from './AppDemo';
import { APK_URL, WEB_APP_URL } from './config';

function DownloadButton({ size = 'lg' as 'md' | 'lg' }) {
  const ready = APK_URL.length > 0;
  return (
    <a
      href={ready ? APK_URL : '#download'}
      {...(ready ? { download: '' } : {})}
      className={neoButtonClasses({ variant: 'primary', size })}
    >
      Download Android App
    </a>
  );
}

function WebButton({ size = 'lg' as 'md' | 'lg' }) {
  return (
    <a href={WEB_APP_URL} className={neoButtonClasses({ variant: 'secondary', size })}>
      Open Web App
    </a>
  );
}

const STEPS = [
  { n: 1, title: 'Scan a photo', body: 'Upload a screenshot or photo of your class list.' },
  { n: 2, title: 'Check your classes', body: 'Fix anything that looks wrong before saving.' },
  { n: 3, title: 'Start your day', body: 'See what is next, mark attendance, and get reminders.' },
];

const FEATURES = [
  { icon: CalendarDays, title: 'Weekly schedule', body: 'Week and day views with today’s classes first.' },
  { icon: Briefcase, title: 'OJT / Internship hours', body: 'Track hours done and your estimated finish date.' },
  { icon: Calculator, title: 'Grades & honors', body: 'See the grades you need to reach your goal.' },
  { icon: Timer, title: 'Study timer', body: '25 or 50 minute focus sessions by subject.' },
];

export function LandingPage() {
  useEffect(() => {
    document.title = 'iSked — Your class schedule, made simple';
  }, []);

  return (
    <div className="min-h-dvh memphis-dots">
      <a href="#main" className="skip-link visually-hidden">Skip to main content</a>
      <header className="mx-auto flex max-w-5xl items-center justify-between px-4 py-4 sm:px-6">
        <div className="flex items-center gap-2.5">
          <IskedLogo size={40} />
          <span className="font-display text-2xl font-bold">iSked</span>
        </div>
        <WebButton size="md" />
      </header>

      <main id="main" tabIndex={-1} className="focus:outline-none">
        <section className="mx-auto max-w-5xl px-4 pb-10 pt-6 sm:px-6 lg:grid lg:grid-cols-[1.1fr_1fr] lg:items-center lg:gap-10">
          <div className="space-y-5 text-center lg:text-left">
            <NeoBadge tone="yellow">Free · No account needed</NeoBadge>
            <h1 className="font-display text-4xl font-bold leading-[1.05] sm:text-5xl lg:text-6xl">
              Your class schedule, ready in seconds.
            </h1>
            <p className="mx-auto max-w-xl text-lg text-[var(--text-muted)] lg:mx-0">
              Snap a photo of your schedule. iSked builds your week and keeps track of OJT hours and grades. Works without internet.
            </p>
            <div className="flex flex-wrap justify-center gap-3 lg:justify-start">
              <DownloadButton />
              <WebButton />
            </div>
          </div>
          <div className="mt-10 lg:mt-0">
            <AppDemo />
            <p className="mt-3 text-center text-xs text-[var(--text-muted)]">Tap around. This is a small demo of the real app.</p>
          </div>
        </section>

        <section className="border-t-2 border-[var(--outline)] bg-[var(--bg-surface)] py-12">
          <div className="mx-auto max-w-5xl px-4 sm:px-6">
            <h2 className="font-display text-3xl font-bold">How it works</h2>
            <ol className="mt-6 grid gap-4 sm:grid-cols-3">
              {STEPS.map((s) => (
                <li key={s.n}>
                  <NeoCard padding="md" className="h-full space-y-2">
                    <span className="grid h-9 w-9 place-items-center rounded-full border-2 border-[var(--outline)] bg-[var(--yellow)] font-display font-bold">{s.n}</span>
                    <h3 className="font-display text-lg font-bold">{s.title}</h3>
                    <p className="text-sm text-[var(--text-muted)]">{s.body}</p>
                  </NeoCard>
                </li>
              ))}
            </ol>
          </div>
        </section>

        <section className="py-12">
          <div className="mx-auto max-w-5xl px-4 sm:px-6">
            <h2 className="font-display text-3xl font-bold">Everything a student needs</h2>
            <div className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
              {FEATURES.map(({ icon: Icon, title, body }) => (
                <NeoCard key={title} padding="md" tone="subtle" className="space-y-2">
                  <Icon className="h-6 w-6 text-[var(--coral-ink)]" aria-hidden="true" />
                  <h3 className="font-display text-lg font-bold">{title}</h3>
                  <p className="text-sm text-[var(--text-muted)]">{body}</p>
                </NeoCard>
              ))}
            </div>
          </div>
        </section>

        <section className="border-y-2 border-[var(--outline)] bg-[var(--teal-soft)] py-12">
          <div className="mx-auto flex max-w-5xl items-start gap-4 px-4 sm:px-6">
            <Lock className="mt-1 h-7 w-7 shrink-0 text-[var(--teal-ink)]" aria-hidden="true" />
            <div>
              <h2 className="font-display text-3xl font-bold">Private, and works offline</h2>
              <p className="mt-2 max-w-2xl text-[var(--text-primary)]">
                Everything stays on your device. There is no sign-up. Save a password-protected backup file to move to a new phone.
              </p>
            </div>
          </div>
        </section>

        <section id="download" className="py-14">
          <div className="mx-auto max-w-4xl px-4 sm:px-6">
            <h2 className="text-center font-display text-3xl font-bold">Choose how to use iSked</h2>
            <div className="mt-6 grid gap-4 sm:grid-cols-2">
              <NeoCard padding="lg" tone="coral" className="space-y-3">
                <ScanLine className="h-6 w-6" aria-hidden="true" />
                <h3 className="font-display text-xl font-bold">Android app</h3>
                <p className="text-sm">Class reminders, home screen widgets, and offline use.</p>
                <DownloadButton />
                {APK_URL.length === 0 && <p className="text-xs">Download link coming soon.</p>}
              </NeoCard>
              <NeoCard padding="lg" tone="yellow" className="space-y-3">
                <CalendarDays className="h-6 w-6" aria-hidden="true" />
                <h3 className="font-display text-xl font-bold">Web app</h3>
                <p className="text-sm">Open in any browser. You can also add it to your home screen.</p>
                <WebButton />
              </NeoCard>
            </div>
            <details className="mt-6 rounded-xl neo-border bg-[var(--bg-surface)] p-4">
              <summary className="cursor-pointer font-display font-bold">How to install the Android app</summary>
              <ol className="mt-3 list-decimal space-y-1.5 pl-5 text-sm">
                <li>Download the APK file.</li>
                <li>Open it. If asked, allow installs from your browser or files app.</li>
                <li>Open iSked and scan your schedule.</li>
              </ol>
            </details>
          </div>
        </section>
      </main>

      <footer className="border-t-2 border-[var(--outline)] py-6 text-center text-sm text-[var(--text-muted)]">
        iSked · Made for students
      </footer>
    </div>
  );
}
