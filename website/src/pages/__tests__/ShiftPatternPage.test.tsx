import { render, screen, fireEvent, waitFor, within } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { vi } from 'vitest';
import { ToastProvider } from '../../state/ToastContext';
import { db } from '../../data/db';
import { resetAllLocalData } from '../../data/repositories';
import { ShiftPatternPage } from '../ShiftPatternPage';

vi.mock('../../services/shiftPosterCanvas', async (importOriginal) => {
  const actual = await importOriginal<typeof import('../../services/shiftPosterCanvas')>();
  return {
    ...actual,
    renderShiftPosterPage: vi.fn(async ({ mode, pageIndex = 0 }) => ({
      dataUrl: `data:image/png;base64,MOCK_${mode}_${pageIndex}`,
      blob: new Blob(['mock'], { type: 'image/png' }),
      filename: `shift_${mode}_${pageIndex}.png`,
    })),
  };
});

function renderShiftPage() {
  return render(
    <ToastProvider>
      <MemoryRouter>
        <ShiftPatternPage />
      </MemoryRouter>
    </ToastProvider>,
  );
}

describe('ShiftPatternPage', () => {
  beforeEach(async () => {
    localStorage.clear();
    await resetAllLocalData();
  });

  it('renders 8-day preset multi-month grid, saves to IndexedDB, and supports single-day overrides', async () => {
    renderShiftPage();

    expect(screen.getByText('SEPTEMBER 2026')).toBeInTheDocument();
    expect(screen.getByText('OCTOBER 2026')).toBeInTheDocument();
    expect(screen.getByText('FEBRUARY 2027')).toBeInTheDocument();

    fireEvent.click(screen.getByText('Save Schedule'));
    await waitFor(
      async () => {
        expect(await db.shiftPatterns.count()).toBe(1);
      },
      { timeout: 4000 },
    );

    // Click Sep 15 2026 (default D) and override to X (OFF).
    const sep15Btn = screen.getByLabelText(/^2026-09-15 DAY \(D\)$/i);
    fireEvent.click(sep15Btn);
    const overrideDialog = document.querySelector('dialog[open]') as HTMLElement;
    expect(overrideDialog).toBeTruthy();
    fireEvent.click(within(overrideDialog).getByText(/X · OFF/i));

    await waitFor(
      async () => {
        const saved = (await db.shiftPatterns.toArray())[0];
        expect(saved.overrides['2026-09-15']).toBe('X');
      },
      { timeout: 4000 },
    );

    // Reset back to pattern default.
    fireEvent.click(screen.getByLabelText(/^2026-09-15 OFF \(X\) override$/i));
    const resetDialog = document.querySelector('dialog[open]') as HTMLElement;
    fireEvent.click(within(resetDialog).getByText(/reset to default/i));
    await waitFor(
      async () => {
        const saved = (await db.shiftPatterns.toArray())[0];
        expect(saved.overrides['2026-09-15']).toBeUndefined();
      },
      { timeout: 4000 },
    );

    // Open collapsible customization section before editing weekday pins.
    fireEvent.click(screen.getByText('Customize shifts, order & weekday rules'));

    // Toggle fixed weekly off on Wednesday (default OFF brush), then pin D on Monday.
    fireEvent.click(screen.getByLabelText('Wednesday'));
    expect(screen.getByLabelText(/^2026-09-16 OFF \(X\) fixed off$/i)).toBeInTheDocument();

    const brushGroup = screen.getByLabelText(/shift to assign/i);
    fireEvent.click(within(brushGroup).getByText(/D · DAY/i));
    fireEvent.click(screen.getByLabelText('Monday'));
    expect(screen.getByLabelText(/^2026-09-14 DAY \(D\) fixed weekday$/i)).toBeInTheDocument();

    fireEvent.click(screen.getByText('Save Schedule'));
    await waitFor(
      async () => {
        const saved = (await db.shiftPatterns.toArray())[0];
        expect(saved.fixedOffDays).toEqual([3]);
        expect(saved.fixedWeekdayShifts).toEqual({ '1': 'D', '3': 'X' });
      },
      { timeout: 4000 },
    );

    // Open Save as Image modal and test separate-page layout dropdowns & page stepper.
    fireEvent.click(screen.getByText('Save as Image'));
    const modeSelect = screen.getByLabelText(/export layout/i) as HTMLSelectElement;
    expect(modeSelect.value).toBe('single');

    fireEvent.change(modeSelect, { target: { value: 'monthly' } });
    const pageSelect = screen.getByLabelText(/select page/i) as HTMLSelectElement;
    expect(pageSelect.options).toHaveLength(6);
    fireEvent.click(screen.getByLabelText('Next page'));
    expect(pageSelect.value).toBe('1');

    fireEvent.change(modeSelect, { target: { value: 'weekly' } });
    expect((screen.getByLabelText(/select page/i) as HTMLSelectElement).options).toHaveLength(24);

    fireEvent.change(modeSelect, { target: { value: 'three-months' } });
    expect((screen.getByLabelText(/select page/i) as HTMLSelectElement).options).toHaveLength(2);
    await waitFor(() => {
      expect(screen.getByText(/download this page/i).closest('button')).not.toBeDisabled();
    });
  }, 30000);

  it('preserves repeating pattern tokens when renaming a legend shift code', async () => {
    renderShiftPage();
    fireEvent.click(screen.getByText('Customize shifts, order & weekday rules'));
    const dayCodeInput = screen.getByLabelText('Shift code 1') as HTMLInputElement;
    expect(dayCodeInput.value).toBe('D');

    fireEvent.change(dayCodeInput, { target: { value: 'M' } });

    expect(screen.getByRole('button', { name: /remove day 3 \(M\)/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /remove day 4 \(M\)/i })).toBeInTheDocument();
  });
});
