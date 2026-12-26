import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { ToastProvider } from '../../state/ToastContext';
import { db } from '../../data/db';
import { resetAllLocalData, createSchedule, upsertEntry } from '../../data/repositories';
import { DashboardPage } from '../DashboardPage';

function renderDashboard() {
  return render(
    <ToastProvider>
      <MemoryRouter>
        <DashboardPage />
      </MemoryRouter>
    </ToastProvider>,
  );
}

describe('DashboardPage', () => {
  beforeEach(async () => {
    localStorage.clear();
    await resetAllLocalData();
  });

  it('shows first-run quick-start state, inline Class Schedule step, and loads sample schedule on click', async () => {
    renderDashboard();
    expect(await screen.findByText('Welcome to iSked')).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /add task/i })).not.toBeInTheDocument();
    expect(screen.queryByRole('link', { name: /add class/i })).not.toBeInTheDocument();

    fireEvent.click(screen.getByRole('button', { name: /class schedule/i }));
    expect(screen.getByRole('link', { name: /scan a photo of my schedule/i })).toBeInTheDocument();
    expect(screen.getByRole('link', { name: /add classes one by one/i })).toBeInTheDocument();

    fireEvent.click(screen.getByRole('button', { name: /back/i }));
    expect(screen.getByRole('button', { name: /ojt \/ internship/i })).toBeInTheDocument();

    fireEvent.click(screen.getByRole('button', { name: /try an example schedule/i }));
    await waitFor(async () => {
      expect(await db.schedules.count()).toBe(1);
      expect(await db.scheduleEntries.count()).toBeGreaterThan(0);
    });
    expect(screen.queryByText('Welcome to iSked')).not.toBeInTheDocument();
  });

  it('adds and toggles an assignment and surfaces overlapping class conflicts', async () => {
    const sched = await createSchedule({ title: 'Fall 2026' });
    await upsertEntry({
      scheduleId: sched.id,
      title: 'Physics 1',
      description: null,
      dayOfWeek: 1,
      startTime: '09:00',
      endTime: '10:30',
      location: null,
      instructor: null,
      category: 'class',
      color: 0xffff5a36,
      recurrenceRule: null,
      isAllDay: false,
    });
    await upsertEntry({
      scheduleId: sched.id,
      title: 'Calculus 1',
      description: null,
      dayOfWeek: 1,
      startTime: '10:00',
      endTime: '11:30',
      location: null,
      instructor: null,
      category: 'class',
      color: 0xff00c9a7,
      recurrenceRule: null,
      isAllDay: false,
    });

    renderDashboard();
    expect(await screen.findByText(/schedule conflict detected/i)).toBeInTheDocument();
    expect(screen.queryByText('Attendance Summary')).not.toBeInTheDocument();

    fireEvent.click(screen.getByRole('button', { name: /add task/i }));
    fireEvent.change(screen.getByLabelText(/task title/i), {
      target: { value: 'Physics Homework 1' },
    });
    fireEvent.click(screen.getByRole('button', { name: /save task/i }));

    expect(await screen.findByText('Physics Homework 1')).toBeInTheDocument();
    fireEvent.click(screen.getByRole('button', { name: /mark physics homework 1 complete/i }));
    await waitFor(async () => {
      const items = await db.assignments.toArray();
      expect(items[0].isCompleted).toBe(true);
    });
  });
});
