import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { db } from '../../data/db';
import {
  createOjtScheduleWithSetup,
  createSchedule,
  resetAllLocalData,
  toggleScheduleActive,
} from '../../data/repositories';
import { StudyTimerProvider } from '../../state/StudyTimerContext';
import { ToastProvider } from '../../state/ToastContext';
import { DashboardPage } from '../DashboardPage';
import { ToolsPage } from '../ToolsPage';

function renderDashboard() {
  return render(
    <ToastProvider>
      <MemoryRouter>
        <DashboardPage />
      </MemoryRouter>
    </ToastProvider>,
  );
}

function renderTools() {
  return render(
    <ToastProvider>
      <StudyTimerProvider>
        <MemoryRouter>
          <ToolsPage />
        </MemoryRouter>
      </StudyTimerProvider>
    </ToastProvider>,
  );
}

describe('OJT Option 3 Flow & Exclusive Mode', () => {
  beforeEach(async () => {
    localStorage.clear();
    await resetAllLocalData();
  });

  it('completes Option 3 3-step OJT setup from Dashboard Welcome, renders Ring, and credits Present hours', async () => {
    renderDashboard();
    expect(await screen.findByText('Welcome to iSked')).toBeInTheDocument();

    fireEvent.click(screen.getByRole('button', { name: /ojt \/ internship/i }));
    expect(await screen.findByLabelText(/company \/ host site/i)).toBeInTheDocument();

    fireEvent.change(screen.getByLabelText(/company \/ host site/i), {
      target: { value: 'Nova Tech Solutions' },
    });
    fireEvent.change(screen.getByLabelText(/role \/ position/i), {
      target: { value: 'QA Intern' },
    });
    fireEvent.click(screen.getByRole('button', { name: /240 hrs/i }));

    fireEvent.click(screen.getByRole('button', { name: /next: work days & hours/i }));
    expect(await screen.findByRole('button', { name: /start ojt mode/i })).toBeInTheDocument();

    // Ensure Sat and Sun are also active so Today's Duty Punch is always active regardless of test date.
    fireEvent.click(screen.getByRole('button', { name: 'Sat' }));
    fireEvent.click(screen.getByRole('button', { name: 'Sun' }));

    fireEvent.click(screen.getByRole('button', { name: /start ojt mode/i }));

    await waitFor(async () => {
      const all = await db.schedules.toArray();
      expect(all).toHaveLength(1);
      expect(all[0].scheduleType).toBe('ojt');
      expect(all[0].ojtCompany).toBe('Nova Tech Solutions');
    });

    expect(await screen.findByText('OJT Dashboard')).toBeInTheDocument();
    expect(screen.getAllByText('240h')).toHaveLength(2);
    expect(screen.getByText('0h')).toBeInTheDocument();

    fireEvent.click(screen.getByRole('button', { name: /present/i }));
    await waitFor(() => {
      expect(screen.getByText('8h')).toBeInTheDocument();
    });
    expect(screen.getByText('232h')).toBeInTheDocument();
  });

  it('hides GWA / GPA & Honors Planner in Tools when OJT mode is active and restores it in Academic mode', async () => {
    const classSched = await createSchedule({
      title: 'BSCS 3A',
      scheduleType: 'class',
      isActive: true,
    });
    const { schedule: ojtSched } = await createOjtScheduleWithSetup({
      title: 'Backend OJT',
      ojtCompany: 'Acme Corp',
      ojtRole: 'Intern',
      ojtRequiredMinutes: 486 * 60,
      dutyMode: 'fixed',
      fixedConfig: {
        daysOfWeek: [1, 2, 3, 4, 5],
        startTime: '08:00',
        endTime: '17:00',
      },
    });

    const { unmount } = renderTools();
    expect(await screen.findByText('Duty & Focus Tools')).toBeInTheDocument();
    expect(screen.queryByText(/grades & honors/i)).not.toBeInTheDocument();
    expect(screen.getByText('Study Timer')).toBeInTheDocument();
    expect(screen.getByText('Rotating Work Shifts')).toBeInTheDocument();
    unmount();

    await toggleScheduleActive(classSched.id, true);
    expect((await db.schedules.get(ojtSched.id))?.isActive).toBe(false);

    renderTools();
    expect(await screen.findByRole('heading', { name: 'Tools' })).toBeInTheDocument();
    expect(screen.getByRole('heading', { name: 'Grades & Honors' })).toBeInTheDocument();
  });

  it('toggles off an active fixed OJT punch when tapped again', async () => {
    await createOjtScheduleWithSetup({
      title: 'Daily OJT',
      ojtCompany: 'Acme Corp',
      ojtRole: 'Intern',
      ojtRequiredMinutes: 240 * 60,
      ojtBreakMinutes: 60,
      dutyMode: 'fixed',
      fixedConfig: {
        daysOfWeek: [1, 2, 3, 4, 5, 6, 7],
        startTime: '08:00',
        endTime: '17:00',
      },
    });

    renderDashboard();
    const presentBtn = await screen.findByRole('button', { name: /present/i });
    expect(presentBtn).toHaveAttribute('aria-pressed', 'false');

    fireEvent.click(presentBtn);
    await waitFor(() => {
      expect(presentBtn).toHaveAttribute('aria-pressed', 'true');
      expect(screen.getByText('8h')).toBeInTheDocument();
    });

    fireEvent.click(presentBtn);
    await waitFor(() => {
      expect(presentBtn).toHaveAttribute('aria-pressed', 'false');
      expect(screen.getByText('0h')).toBeInTheDocument();
    });
  });
});
