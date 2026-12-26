import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import { MemoryRouter, Route, Routes } from 'react-router-dom';
import { ToastProvider } from '../../state/ToastContext';
import { db } from '../../data/db';
import {
  createSchedule,
  resetAllLocalData,
  upsertEntry,
  upsertShiftPattern,
} from '../../data/repositories';
import { SHIFT_PATTERN_PRESETS } from '../../domain/shiftPatternEngine';
import { SchedulePage } from '../SchedulePage';
import { EventFormPage } from '../EventFormPage';
import { EventDetailPage } from '../EventDetailPage';

function renderRoutes(initialPath: string) {
  return render(
    <ToastProvider>
      <MemoryRouter initialEntries={[initialPath]}>
        <Routes>
          <Route path="/schedule" element={<SchedulePage />} />
          <Route path="/event/new" element={<EventFormPage />} />
          <Route path="/event/:id" element={<EventDetailPage />} />
        </Routes>
      </MemoryRouter>
    </ToastProvider>,
  );
}

describe('SchedulePage, EventFormPage & EventDetailPage', () => {
  beforeEach(async () => {
    localStorage.clear();
    await resetAllLocalData();
  });

  it('validates class times, creates an entry, and toggles attendance on detail page', async () => {
    renderRoutes('/event/new');
    fireEvent.change(screen.getByLabelText(/class name/i), {
      target: { value: 'Compiler Design' },
    });
    fireEvent.change(screen.getByLabelText(/start time/i), { target: { value: '14:00' } });
    fireEvent.change(screen.getByLabelText(/end time/i), { target: { value: '13:00' } });
    fireEvent.click(screen.getByRole('button', { name: /save class/i }));

    expect(await screen.findByText(/end time must be after start time/i)).toBeInTheDocument();

    fireEvent.change(screen.getByLabelText(/end time/i), { target: { value: '15:30' } });
    fireEvent.click(screen.getByRole('button', { name: /save class/i }));

    expect(
      await screen.findByRole('heading', { name: 'Compiler Design' }, { timeout: 3000 }),
    ).toBeInTheDocument();

    fireEvent.click(screen.getByRole('button', { name: 'Present' }));
    await waitFor(async () => {
      expect(await db.attendanceLogs.count()).toBe(1);
    });

    fireEvent.click(screen.getByRole('button', { name: 'Present' }));
    await waitFor(async () => {
      expect(await db.attendanceLogs.count()).toBe(0);
    });
  });

  it('renders classes on weekly grid, toggles Fit/Expanded density, and switches to daily timeline', async () => {
    const sched = await createSchedule({ title: 'Fall 2026' });
    await upsertEntry({
      scheduleId: sched.id,
      title: 'Operating Systems',
      description: null,
      dayOfWeek: 2,
      startTime: '10:00',
      endTime: '11:30',
      location: 'Room 405',
      instructor: 'Prof. Tan',
      category: 'lecture',
      color: 0xff00c9a7,
      recurrenceRule: null,
      isAllDay: false,
    });

    renderRoutes('/schedule');
    expect(await screen.findByText('Operating Systems')).toBeInTheDocument();

    const densityBtn = screen.getByRole('button', { name: /^fit$/i });
    expect(densityBtn).toHaveAttribute('aria-pressed', 'false');
    fireEvent.click(densityBtn);
    expect(screen.getByRole('button', { name: /^expanded$/i })).toHaveAttribute('aria-pressed', 'true');

    fireEvent.click(screen.getByRole('tab', { name: 'Day' }));
    expect(screen.getByRole('button', { name: /tue/i })).toBeInTheDocument();
  });

  it('disables Save as Image in More menu when empty and enables it when shift pattern blocks exist', async () => {
    renderRoutes('/schedule');
    const emptyMoreBtn = await screen.findByRole('button', { name: /more/i });
    fireEvent.click(emptyMoreBtn);
    expect(screen.getByRole('menuitem', { name: /save as image/i })).toBeDisabled();
    fireEvent.keyDown(document, { key: 'Escape' });
    expect(screen.queryByRole('menu')).not.toBeInTheDocument();

    const today = new Date();
    const start = new Date(today.getFullYear(), today.getMonth(), today.getDate() - 14);
    const end = new Date(today.getFullYear(), today.getMonth(), today.getDate() + 14);
    const toYmd = (d: Date) =>
      `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;

    await upsertShiftPattern({
      ...SHIFT_PATTERN_PRESETS.eightDayRotation,
      startDate: toYmd(start),
      endDate: toYmd(end),
      overrides: {},
      isActive: true,
    });

    await waitFor(() => {
      expect(screen.getByText(/active rotating shift blocks/i)).toBeInTheDocument();
    });

    fireEvent.click(screen.getByRole('button', { name: /more/i }));
    const saveItem = screen.getByRole('menuitem', { name: /save as image/i });
    expect(saveItem).not.toBeDisabled();
    expect(screen.getByRole('menuitem', { name: /switch schedule/i })).toBeInTheDocument();
    expect(screen.getByRole('menuitem', { name: /rotating work shifts/i })).toBeInTheDocument();
  });

  it('renders not-found state instead of hanging when class ID does not exist', async () => {
    renderRoutes('/event/non-existent-id');
    expect(await screen.findByRole('heading', { name: /class not found/i })).toBeInTheDocument();
  });
});
