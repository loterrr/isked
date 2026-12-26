import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { ToastProvider } from '../../state/ToastContext';
import { db } from '../../data/db';
import { resetAllLocalData } from '../../data/repositories';
import { GradesPage } from '../GradesPage';

function renderGrades() {
  return render(
    <ToastProvider>
      <MemoryRouter>
        <GradesPage />
      </MemoryRouter>
    </ToastProvider>,
  );
}

describe('GradesPage', () => {
  beforeEach(async () => {
    localStorage.clear();
    await resetAllLocalData();
  });

  it('adds grades, computes cumulative GWA, and blocks changing grading scale while grades exist', async () => {
    renderGrades();

    fireEvent.click(screen.getByRole('button', { name: /add grade/i }));
    fireEvent.change(screen.getByLabelText(/subject name/i), {
      target: { value: 'Software Engineering' },
    });
    fireEvent.change(screen.getByLabelText(/^grade$/i), { target: { value: '1.25' } });
    fireEvent.change(screen.getByLabelText(/term \/ semester/i), {
      target: { value: '1st Sem 2026-2027' },
    });
    fireEvent.click(screen.getByRole('button', { name: /save grade/i }));

    await waitFor(async () => {
      expect(await db.grades.count()).toBe(1);
    });
    expect(await screen.findByText('Software Engineering')).toBeInTheDocument();
    expect(screen.getAllByText(/Summa Cum Laude Standing/i).length).toBeGreaterThan(0);

    fireEvent.click(screen.getByRole('button', { name: /change scale/i }));
    fireEvent.click(screen.getByRole('button', { name: /US Standard \(4\.0\)/i }));
    expect(
      await screen.findByText(/cannot be changed while grades exist/i),
    ).toBeInTheDocument();

    fireEvent.click(screen.getByRole('button', { name: /^close$/i }));
    fireEvent.click(screen.getByRole('button', { name: /delete software engineering/i }));
    await waitFor(async () => {
      expect(await db.grades.count()).toBe(0);
    });

    fireEvent.click(await screen.findByRole('button', { name: /undo/i }));
    await waitFor(async () => {
      expect(await db.grades.count()).toBe(1);
    });
  });
});
