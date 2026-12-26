import { Suspense, lazy, useEffect } from 'react';
import { BrowserRouter, Navigate, Route, Routes, useLocation } from 'react-router-dom';
import { ToastProvider } from './state/ToastContext';
import { StudyTimerProvider, useStudyTimer } from './state/StudyTimerContext';
import { AppShell } from './components/layout/AppShell';
import { PwaUpdateBanner } from './components/layout/PwaUpdateBanner';
import { DashboardPage } from './pages/DashboardPage';
import {
  BrowserReminderRunner,
  sendTimerFinishedNotification,
} from './services/browserReminderService';

const SchedulePage = lazy(() =>
  import('./pages/SchedulePage').then((m) => ({ default: m.SchedulePage })),
);
const ManageSchedulesPage = lazy(() =>
  import('./pages/ManageSchedulesPage').then((m) => ({ default: m.ManageSchedulesPage })),
);
const ScheduleDetailPage = lazy(() =>
  import('./pages/ScheduleDetailPage').then((m) => ({ default: m.ScheduleDetailPage })),
);
const EventFormPage = lazy(() =>
  import('./pages/EventFormPage').then((m) => ({ default: m.EventFormPage })),
);
const EventDetailPage = lazy(() =>
  import('./pages/EventDetailPage').then((m) => ({ default: m.EventDetailPage })),
);
const ShiftPatternPage = lazy(() =>
  import('./pages/ShiftPatternPage').then((m) => ({ default: m.ShiftPatternPage })),
);
const ImportPage = lazy(() =>
  import('./pages/ImportPage').then((m) => ({ default: m.ImportPage })),
);
const ImportReviewPage = lazy(() =>
  import('./pages/ImportReviewPage').then((m) => ({ default: m.ImportReviewPage })),
);
const ToolsPage = lazy(() =>
  import('./pages/ToolsPage').then((m) => ({ default: m.ToolsPage })),
);
const GradesPage = lazy(() =>
  import('./pages/GradesPage').then((m) => ({ default: m.GradesPage })),
);
const StudyTimerPage = lazy(() =>
  import('./pages/StudyTimerPage').then((m) => ({ default: m.StudyTimerPage })),
);
const FocusSessionPage = lazy(() =>
  import('./pages/FocusSessionPage').then((m) => ({ default: m.FocusSessionPage })),
);
const SettingsPage = lazy(() =>
  import('./pages/SettingsPage').then((m) => ({ default: m.SettingsPage })),
);

const ROUTE_TITLES: Record<string, string> = {
  '/': 'Dashboard | iSked',
  '/schedule': 'Schedule | iSked',
  '/schedule/patterns': 'Shift Patterns | iSked',
  '/schedules/manage': 'Manage Schedules | iSked',
  '/import': 'Scan & Import | iSked',
  '/import/review': 'Review Schedule | iSked',
  '/tools': 'Student Tools | iSked',
  '/grades': 'Grades & GPA | iSked',
  '/study-timer': 'Study Timer | iSked',
  '/study-timer/focus': 'Focus Session | iSked',
  '/settings': 'Settings | iSked',
};

function RouteTitleUpdater() {
  const { pathname } = useLocation();
  useEffect(() => {
    const matched =
      ROUTE_TITLES[pathname] ??
      (pathname.startsWith('/event/')
        ? 'Class Details | iSked'
        : pathname.startsWith('/schedules/')
          ? 'Schedule Details | iSked'
          : 'iSked');
    document.title = matched;
  }, [pathname]);
  return null;
}

export function AppRoutes() {
  const { state: timerState, formattedTime } = useStudyTimer();
  const badge =
    timerState.status === 'running' || timerState.status === 'paused' ? formattedTime : null;

  return (
    <AppShell activeTimerBadge={badge}>
      <RouteTitleUpdater />
      <BrowserReminderRunner />
      <PwaUpdateBanner />
      <Suspense
        fallback={<div className="h-48 rounded-2xl neo-border bg-[var(--bg-subtle)] animate-pulse" />}
      >
        <Routes>
          <Route path="/" element={<DashboardPage />} />
          <Route path="/schedule" element={<SchedulePage />} />
          <Route path="/schedule/patterns" element={<ShiftPatternPage />} />
          <Route path="/schedules/manage" element={<ManageSchedulesPage />} />
          <Route path="/schedules/:id" element={<ScheduleDetailPage />} />
          <Route path="/event/new" element={<EventFormPage />} />
          <Route path="/event/new/:scheduleId" element={<EventFormPage />} />
          <Route path="/event/:id" element={<EventDetailPage />} />
          <Route path="/event/:id/edit" element={<EventFormPage />} />
          <Route path="/import" element={<ImportPage />} />
          <Route path="/import/review" element={<ImportReviewPage />} />
          <Route path="/tools" element={<ToolsPage />} />
          <Route path="/grades" element={<GradesPage />} />
          <Route path="/study-timer" element={<StudyTimerPage />} />
          <Route path="/study-timer/focus" element={<FocusSessionPage />} />
          <Route path="/settings" element={<SettingsPage />} />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </Suspense>
    </AppShell>
  );
}

export default function App() {
  useEffect(() => {
    try {
      localStorage.removeItem('isked_color_scheme');
    } catch {
      // Ignore storage errors in restricted browser contexts.
    }
    const meta = document.querySelector('meta[name="color-scheme"]');
    if (meta) {
      meta.setAttribute('content', 'light');
    }
  }, []);

  return (
    <ToastProvider>
      <StudyTimerProvider onTimerCompleteNotify={sendTimerFinishedNotification}>
        <BrowserRouter basename="/app">
          <AppRoutes />
        </BrowserRouter>
      </StudyTimerProvider>
    </ToastProvider>
  );
}
