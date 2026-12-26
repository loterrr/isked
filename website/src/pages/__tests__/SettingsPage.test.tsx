import { render, screen, fireEvent, waitFor, within } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { ToastProvider } from '../../state/ToastContext';
import { StudyTimerProvider, useStudyTimer } from '../../state/StudyTimerContext';
import { db } from '../../data/db';
import { resetAllLocalData } from '../../data/repositories';
import { SettingsPage } from '../SettingsPage';

function renderSettings() {
  return render(
    <ToastProvider>
      <StudyTimerProvider>
        <MemoryRouter>
          <SettingsPage />
        </MemoryRouter>
      </StudyTimerProvider>
    </ToastProvider>,
  );
}

describe('SettingsPage', () => {
  beforeEach(async () => {
    localStorage.clear();
    document.head.innerHTML = '<meta name="color-scheme" content="light" />';
    await resetAllLocalData();
  });

  it('stays light-mode only and persists 24-hour preference in IndexedDB', async () => {
    renderSettings();

    expect(screen.queryByRole('button', { name: /^dark$/i })).not.toBeInTheDocument();
    expect(screen.queryByText(/color scheme/i)).not.toBeInTheDocument();
    expect(document.querySelector('meta[name="color-scheme"]')?.getAttribute('content')).toBe('light');

    const toggle = screen.getByRole('switch', { name: /24-hour clock/i });
    fireEvent.click(toggle);
    await waitFor(async () => {
      const prefs = await db.userPreferences.get(1);
      expect(prefs?.timeFormat).toBe('24h');
    });
  });

  it('validates export backup password rules and mismatch errors', async () => {
    renderSettings();

    fireEvent.click(screen.getByRole('button', { name: /save backup file/i }));
    const dialog = screen.getByRole('dialog');
    fireEvent.change(within(dialog).getByLabelText(/^backup password/i), { target: { value: 'abc' } });
    fireEvent.change(within(dialog).getByLabelText(/confirm password/i), { target: { value: 'abc' } });
    fireEvent.click(within(dialog).getByRole('button', { name: /save backup file/i }));
    expect(await within(dialog).findByRole('alert')).toHaveTextContent(/at least 6 characters/i);

    fireEvent.change(within(dialog).getByLabelText(/^backup password/i), { target: { value: 'secret123' } });
    fireEvent.change(within(dialog).getByLabelText(/confirm password/i), { target: { value: 'mismatch' } });
    fireEvent.click(within(dialog).getByRole('button', { name: /save backup file/i }));
    expect(await within(dialog).findByText(/passwords do not match/i)).toBeInTheDocument();
  });

  it('clears an active study timer when resetting all local data', async () => {
    function TimerProbe() {
      const { state, start } = useStudyTimer();
      return (
        <div>
          <span data-testid="timer-status">{state.status}</span>
          <button type="button" onClick={start}>
            Start Probe Timer
          </button>
        </div>
      );
    }

    render(
      <ToastProvider>
        <StudyTimerProvider>
          <MemoryRouter>
            <TimerProbe />
            <SettingsPage />
          </MemoryRouter>
        </StudyTimerProvider>
      </ToastProvider>,
    );

    fireEvent.click(screen.getByRole('button', { name: /start probe timer/i }));
    expect(screen.getByTestId('timer-status')).toHaveTextContent('running');

    fireEvent.click(screen.getByRole('button', { name: /erase all data/i }));
    fireEvent.click(await screen.findByRole('button', { name: /erase everything/i }));

    await waitFor(() => {
      expect(screen.getByTestId('timer-status')).toHaveTextContent('initial');
    });
  });
});
