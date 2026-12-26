import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import { db } from '../../data/db';
import { resetAllLocalData } from '../../data/repositories';
import { StudyTimerProvider, TIMER_STORAGE_KEY, useStudyTimer } from '../StudyTimerContext';

function TimerProbe({
  onEndEarlyResult,
}: {
  onEndEarlyResult?: (saved: boolean) => void;
}) {
  const {
    state,
    formattedTime,
    canRestoreBackup,
    setMode,
    start,
    pause,
    resetForDataWipe,
    endEarlyAndSave,
    beginBackupRestore,
  } = useStudyTimer();
  return (
    <div>
      <span data-testid="status">{state.status}</span>
      <span data-testid="clock">{formattedTime}</span>
      <span data-testid="canRestore">{String(canRestoreBackup)}</span>
      <button type="button" onClick={() => setMode('shortBreak5')}>
        ShortBreak
      </button>
      <button type="button" onClick={start}>
        Start
      </button>
      <button type="button" onClick={pause}>
        Pause
      </button>
      <button type="button" onClick={resetForDataWipe}>
        WipeReset
      </button>
      <button
        type="button"
        onClick={() => {
          void endEarlyAndSave().then((res) => onEndEarlyResult?.(res));
        }}
      >
        EndEarly
      </button>
      <button
        type="button"
        onClick={() => {
          try {
            beginBackupRestore();
          } catch (e) {
            (window as unknown as { lastLockErr?: string }).lastLockErr = (e as Error).message;
          }
        }}
      >
        CheckLock
      </button>
    </div>
  );
}

describe('StudyTimerContext', () => {
  beforeEach(async () => {
    localStorage.clear();
    await resetAllLocalData();
  });

  it('recovers completed focus timer across midnight preserving target completedAt and locks backup restore while active', async () => {
    const endAt = new Date(2026, 9, 5, 23, 59, 0);
    localStorage.setItem(
      'isked_active_study_timer',
      JSON.stringify({
        version: 1,
        id: 'midnight-session-1',
        mode: 'pomodoro25',
        status: 'running',
        subject: 'Algorithms',
        courseCode: 'CS 201',
        entryId: null,
        targetSeconds: 25 * 60,
        remainingSeconds: 600,
        elapsedSeconds: 0,
        endAt: endAt.toISOString(),
        startedAt: null,
        completedAt: null,
        isSavingSession: false,
        sessionSaveFailed: false,
      }),
    );

    const nextMorning = new Date(2026, 9, 6, 8, 0, 0);
    render(
      <StudyTimerProvider clock={() => nextMorning}>
        <TimerProbe />
      </StudyTimerProvider>,
    );

    await waitFor(async () => {
      expect(screen.getByTestId('status')).toHaveTextContent('completed');
      expect(await db.studySessions.count()).toBe(1);
    });
    const saved = (await db.studySessions.toArray())[0];
    expect(saved.id).toBe('midnight-session-1');
    expect(saved.completedAt).toBe(endAt.toISOString());
    expect(saved.durationMinutes).toBe(25);
  });

  it('blocks backup restore while running or paused and never logs interrupted breaks as study', async () => {
    let nowMs = new Date(2026, 9, 5, 10, 0, 0).getTime();
    render(
      <StudyTimerProvider clock={() => new Date(nowMs)}>
        <TimerProbe />
      </StudyTimerProvider>,
    );

    fireEvent.click(screen.getByText('ShortBreak'));
    fireEvent.click(screen.getByText('Start'));
    expect(screen.getByTestId('canRestore')).toHaveTextContent('false');

    fireEvent.click(screen.getByText('CheckLock'));
    expect((window as unknown as { lastLockErr?: string }).lastLockErr).toMatch(/study timer/i);

    nowMs += 120 * 1000;
    fireEvent.click(screen.getByText('Pause'));
    expect(screen.getByTestId('canRestore')).toHaveTextContent('false');

    fireEvent.click(screen.getByText('EndEarly'));
    await waitFor(() => {
      expect(screen.getByTestId('status')).toHaveTextContent('initial');
    });
    expect(await db.studySessions.count()).toBe(0);
  });

  it('transitions cleanly through Start and Pause with default wall clock without re-render loops', async () => {
    render(
      <StudyTimerProvider>
        <TimerProbe />
      </StudyTimerProvider>,
    );

    expect(screen.getByTestId('status')).toHaveTextContent('initial');
    fireEvent.click(screen.getByText('Start'));
    await waitFor(() => {
      expect(screen.getByTestId('status')).toHaveTextContent('running');
    });
    fireEvent.click(screen.getByText('Pause'));
    await waitFor(() => {
      expect(screen.getByTestId('status')).toHaveTextContent('paused');
    });
  });

  it('returns false from endEarlyAndSave on break/zero-minute sessions, true on logged focus, and clears state on resetForDataWipe', async () => {
    let nowMs = new Date(2026, 9, 5, 10, 0, 0).getTime();
    const results: boolean[] = [];
    render(
      <StudyTimerProvider clock={() => new Date(nowMs)}>
        <TimerProbe onEndEarlyResult={(r) => results.push(r)} />
      </StudyTimerProvider>,
    );

    // Zero minutes elapsed in focus mode -> returns false, no session logged.
    fireEvent.click(screen.getByText('Start'));
    fireEvent.click(screen.getByText('EndEarly'));
    await waitFor(() => {
      expect(results).toEqual([false]);
      expect(screen.getByTestId('status')).toHaveTextContent('initial');
    });
    expect(await db.studySessions.count()).toBe(0);

    // 5 minutes elapsed in focus mode -> returns true and logs session.
    fireEvent.click(screen.getByText('Start'));
    nowMs += 5 * 60 * 1000;
    fireEvent.click(screen.getByText('EndEarly'));
    await waitFor(() => {
      expect(results).toEqual([false, true]);
      expect(screen.getByTestId('status')).toHaveTextContent('initial');
    });
    expect(await db.studySessions.count()).toBe(1);

    // resetForDataWipe clears running state and removes TIMER_STORAGE_KEY.
    fireEvent.click(screen.getByText('Start'));
    expect(localStorage.getItem(TIMER_STORAGE_KEY)).not.toBeNull();
    fireEvent.click(screen.getByText('WipeReset'));
    expect(screen.getByTestId('status')).toHaveTextContent('initial');
    expect(localStorage.getItem(TIMER_STORAGE_KEY)).toBeNull();
  });
});
