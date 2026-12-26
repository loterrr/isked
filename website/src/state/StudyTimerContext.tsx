import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useRef,
  useState,
} from 'react';
import { insertStudySessionIdempotent, newId } from '../data/repositories';
import { playTimerChime, stopChime } from '../services/audioChimeService';
import type { StudyTimerMode } from '../types/models';

export type StudyTimerStatus = 'initial' | 'running' | 'paused' | 'completed';

export interface StudyTimerState {
  mode: StudyTimerMode;
  status: StudyTimerStatus;
  remainingSeconds: number;
  targetSeconds: number;
  elapsedSeconds: number;
  selectedSubject: string;
  courseCode: string | null;
  scheduleEntryId: string | null;
  isSavingSession: boolean;
  sessionSaveFailed: boolean;
}

interface PersistedTimerData {
  version: number;
  id: string;
  mode: StudyTimerMode;
  status: StudyTimerStatus;
  subject: string;
  courseCode: string | null;
  entryId: string | null;
  targetSeconds: number;
  remainingSeconds: number;
  elapsedSeconds: number;
  endAt: string | null;
  startedAt: string | null;
  completedAt: string | null;
  isSavingSession: boolean;
  sessionSaveFailed: boolean;
}

interface StudyTimerContextValue {
  state: StudyTimerState;
  formattedTime: string;
  progress: number;
  canRestoreBackup: boolean;
  selectSubject: (subject: string, opts?: { courseCode?: string | null; entryId?: string | null }) => void;
  setMode: (mode: StudyTimerMode) => void;
  setCustomMinutes: (minutes: number) => void;
  addMinutes: (minutes: number) => void;
  start: () => void;
  pause: () => void;
  reset: () => void;
  resetForDataWipe: () => void;
  endEarlyAndSave: () => Promise<boolean>;
  retryCompletedSession: () => Promise<void>;
  beginBackupRestore: () => void;
  endBackupRestore: () => void;
}

export const TIMER_STORAGE_KEY = 'isked_active_study_timer';
const STORAGE_KEY = TIMER_STORAGE_KEY;

const MODE_DEFAULT_SECONDS: Record<StudyTimerMode, number> = {
  pomodoro25: 25 * 60,
  deepFocus50: 50 * 60,
  custom: 30 * 60,
  shortBreak5: 5 * 60,
  longBreak15: 15 * 60,
  stopwatch: 0,
};

const INITIAL_STATE: StudyTimerState = {
  mode: 'pomodoro25',
  status: 'initial',
  remainingSeconds: 25 * 60,
  targetSeconds: 25 * 60,
  elapsedSeconds: 0,
  selectedSubject: 'General Study',
  courseCode: null,
  scheduleEntryId: null,
  isSavingSession: false,
  sessionSaveFailed: false,
};

const DEFAULT_CLOCK = () => new Date();

const StudyTimerContext = createContext<StudyTimerContextValue | null>(null);

function isBreakMode(mode: StudyTimerMode): boolean {
  return mode === 'shortBreak5' || mode === 'longBreak15';
}

export function formatTimerClock(state: StudyTimerState): string {
  const secs = state.mode === 'stopwatch' ? state.elapsedSeconds : state.remainingSeconds;
  const m = Math.floor(secs / 60);
  const s = secs % 60;
  return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`;
}

export function StudyTimerProvider({
  children,
  clock = DEFAULT_CLOCK,
  onTimerCompleteNotify,
}: {
  children: React.ReactNode;
  clock?: () => Date;
  onTimerCompleteNotify?: (title: string, body: string) => void;
}) {
  const [state, setState] = useState<StudyTimerState>(INITIAL_STATE);
  const stateRef = useRef<StudyTimerState>(INITIAL_STATE);
  const sessionLogIdRef = useRef<string>(newId());
  const targetEndRef = useRef<Date | null>(null);
  const startWallRef = useRef<Date | null>(null);
  const completedAtRef = useRef<Date | null>(null);
  const loggingRef = useRef(false);
  const restoringRef = useRef(false);
  const revisionRef = useRef(0);
  const initialRestoreDoneRef = useRef(false);

  const commitState = useCallback((next: StudyTimerState) => {
    stateRef.current = next;
    setState(next);
  }, []);

  const persist = useCallback((next: StudyTimerState) => {
    try {
      if (next.status === 'initial') {
        localStorage.removeItem(STORAGE_KEY);
        return;
      }
      const payload: PersistedTimerData = {
        version: 1,
        id: sessionLogIdRef.current,
        mode: next.mode,
        status: next.status,
        subject: next.selectedSubject,
        courseCode: next.courseCode,
        entryId: next.scheduleEntryId,
        targetSeconds: next.targetSeconds,
        remainingSeconds: next.remainingSeconds,
        elapsedSeconds: next.elapsedSeconds,
        endAt: targetEndRef.current ? targetEndRef.current.toISOString() : null,
        startedAt: startWallRef.current ? startWallRef.current.toISOString() : null,
        completedAt: completedAtRef.current ? completedAtRef.current.toISOString() : null,
        isSavingSession: next.isSavingSession,
        sessionSaveFailed: next.sessionSaveFailed,
      };
      localStorage.setItem(STORAGE_KEY, JSON.stringify(payload));
    } catch {
      // Ignore storage errors when blocked.
    }
  }, []);

  const logSession = useCallback(
    async (minutes: number, snapshot: StudyTimerState, logId: string): Promise<boolean> => {
      if (loggingRef.current) return false;
      loggingRef.current = true;
      try {
        await insertStudySessionIdempotent({
          id: logId,
          subjectTitle: snapshot.selectedSubject,
          courseCode: snapshot.courseCode,
          scheduleEntryId: snapshot.scheduleEntryId,
          durationMinutes: minutes,
          sessionType: snapshot.mode,
          notes: null,
          completedAt: (completedAtRef.current ?? clock()).toISOString(),
        });
        return true;
      } catch {
        return false;
      } finally {
        loggingRef.current = false;
      }
    },
    [clock],
  );

  const handleTimerCompleted = useCallback(
    async (snapshot: StudyTimerState) => {
      if (snapshot.status === 'completed') return;
      completedAtRef.current = targetEndRef.current ?? clock();
      targetEndRef.current = null;
      startWallRef.current = null;

      const completedState: StudyTimerState = {
        ...snapshot,
        remainingSeconds: 0,
        status: 'completed',
        isSavingSession: true,
        sessionSaveFailed: false,
      };
      commitState(completedState);
      persist(completedState);

      const breakMode = isBreakMode(completedState.mode);
      const mins = Math.round(completedState.targetSeconds / 60);
      playTimerChime();
      onTimerCompleteNotify?.(
        breakMode ? 'Break Finished' : 'Focus Session Finished',
        breakMode
          ? 'Ready to get back into focus?'
          : `Completed ${mins} min for ${completedState.selectedSubject}.`,
      );

      const logId = sessionLogIdRef.current;
      if (mins > 0 && !breakMode) {
        const saved = await logSession(mins, completedState, logId);
        if (sessionLogIdRef.current === logId) {
          const finalState: StudyTimerState = {
            ...stateRef.current,
            isSavingSession: false,
            sessionSaveFailed: !saved,
          };
          commitState(finalState);
          persist(finalState);
        }
      } else if (sessionLogIdRef.current === logId) {
        const finalState: StudyTimerState = {
          ...stateRef.current,
          isSavingSession: false,
          sessionSaveFailed: false,
        };
        commitState(finalState);
        persist(finalState);
      }
    },
    [clock, commitState, logSession, onTimerCompleteNotify, persist],
  );

  const synchronize = useCallback(async () => {
    const curr = stateRef.current;
    if (curr.status !== 'running') return;
    const nowMs = clock().getTime();

    if (curr.mode === 'stopwatch' && startWallRef.current) {
      const elapsed = Math.max(0, Math.floor((nowMs - startWallRef.current.getTime()) / 1000));
      if (elapsed !== curr.elapsedSeconds) {
        commitState({ ...curr, elapsedSeconds: elapsed });
      }
      return;
    }

    if (targetEndRef.current) {
      const remaining = Math.max(
        0,
        Math.min(curr.targetSeconds, Math.ceil((targetEndRef.current.getTime() - nowMs) / 1000)),
      );
      const next = remaining !== curr.remainingSeconds ? { ...curr, remainingSeconds: remaining } : curr;
      if (next !== curr) commitState(next);
      if (remaining === 0) {
        await handleTimerCompleted(next);
      }
    }
  }, [clock, commitState, handleTimerCompleted]);

  const retryCompletedSession = useCallback(async () => {
    const curr = stateRef.current;
    if (curr.status !== 'completed' || curr.isSavingSession || !curr.sessionSaveFailed) return;
    const savingState = { ...curr, isSavingSession: true };
    commitState(savingState);

    if (isBreakMode(curr.mode)) {
      const done = { ...savingState, isSavingSession: false, sessionSaveFailed: false };
      commitState(done);
      persist(done);
      return;
    }

    const logId = sessionLogIdRef.current;
    const saved = await logSession(Math.round(curr.targetSeconds / 60), curr, logId);
    if (sessionLogIdRef.current === logId) {
      const next = { ...stateRef.current, isSavingSession: false, sessionSaveFailed: !saved };
      commitState(next);
      persist(next);
    }
  }, [commitState, logSession, persist]);

  // Restore saved wall-clock timer on initial mount.
  useEffect(() => {
    if (initialRestoreDoneRef.current) return;
    initialRestoreDoneRef.current = true;
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (!raw) return;
      const data = JSON.parse(raw) as PersistedTimerData;
      if (
        data.version !== 1 ||
        !data.id ||
        !data.subject?.trim() ||
        data.targetSeconds < 0 ||
        data.remainingSeconds < 0 ||
        data.remainingSeconds > data.targetSeconds ||
        data.elapsedSeconds < 0 ||
        data.status === 'initial'
      ) {
        localStorage.removeItem(STORAGE_KEY);
        return;
      }
      targetEndRef.current = data.endAt ? new Date(data.endAt) : null;
      startWallRef.current = data.startedAt ? new Date(data.startedAt) : null;
      completedAtRef.current = data.completedAt ? new Date(data.completedAt) : null;
      if (
        data.status === 'running' &&
        (data.mode === 'stopwatch' ? !startWallRef.current : !targetEndRef.current)
      ) {
        localStorage.removeItem(STORAGE_KEY);
        return;
      }

      sessionLogIdRef.current = data.id;
      const restored: StudyTimerState = {
        mode: data.mode,
        status: data.status,
        targetSeconds: data.targetSeconds,
        remainingSeconds: data.remainingSeconds,
        elapsedSeconds: data.elapsedSeconds,
        selectedSubject: data.subject,
        courseCode: data.courseCode,
        scheduleEntryId: data.entryId,
        isSavingSession: false,
        sessionSaveFailed: Boolean(data.sessionSaveFailed || data.isSavingSession),
      };
      commitState(restored);

      if (restored.status === 'running') {
        void Promise.resolve().then(synchronize);
      } else if (restored.status === 'completed' && restored.sessionSaveFailed) {
        void Promise.resolve().then(retryCompletedSession);
      }
    } catch {
      localStorage.removeItem(STORAGE_KEY);
    }
  }, [commitState, retryCompletedSession, synchronize]);

  useEffect(() => {
    if (state.status !== 'running') return;
    const id = window.setInterval(() => {
      void synchronize();
    }, 1000);
    const onVisible = () => {
      if (!document.hidden) void synchronize();
    };
    document.addEventListener('visibilitychange', onVisible);
    return () => {
      window.clearInterval(id);
      document.removeEventListener('visibilitychange', onVisible);
    };
  }, [state.status, synchronize]);

  const selectSubject = useCallback(
    (subject: string, opts?: { courseCode?: string | null; entryId?: string | null }) => {
      const curr = stateRef.current;
      if (
        curr.status === 'running' ||
        curr.status === 'paused' ||
        curr.isSavingSession ||
        curr.sessionSaveFailed
      ) {
        return;
      }
      commitState({
        ...curr,
        selectedSubject: subject,
        courseCode: opts?.courseCode ?? null,
        scheduleEntryId: opts?.entryId ?? null,
      });
    },
    [commitState],
  );

  const setMode = useCallback(
    (mode: StudyTimerMode) => {
      const curr = stateRef.current;
      if (
        curr.status === 'running' ||
        curr.status === 'paused' ||
        curr.isSavingSession ||
        curr.sessionSaveFailed
      ) {
        return;
      }
      revisionRef.current++;
      sessionLogIdRef.current = newId();
      stopChime();
      const targetSecs =
        mode === 'custom'
          ? curr.targetSeconds > 0
            ? curr.targetSeconds
            : 30 * 60
          : MODE_DEFAULT_SECONDS[mode];
      commitState({
        ...curr,
        mode,
        status: 'initial',
        targetSeconds: targetSecs,
        remainingSeconds: targetSecs,
        elapsedSeconds: 0,
      });
    },
    [commitState],
  );

  const setCustomMinutes = useCallback(
    (minutes: number) => {
      const curr = stateRef.current;
      if (
        minutes < 1 ||
        minutes > 180 ||
        curr.status === 'running' ||
        curr.status === 'paused' ||
        curr.isSavingSession ||
        curr.sessionSaveFailed
      ) {
        return;
      }
      revisionRef.current++;
      sessionLogIdRef.current = newId();
      stopChime();
      const secs = Math.round(minutes) * 60;
      commitState({
        ...curr,
        mode: 'custom',
        status: 'initial',
        targetSeconds: secs,
        remainingSeconds: secs,
        elapsedSeconds: 0,
      });
    },
    [commitState],
  );

  const addMinutes = useCallback(
    (minutes: number) => {
      const curr = stateRef.current;
      if (
        minutes <= 0 ||
        curr.mode === 'stopwatch' ||
        curr.isSavingSession ||
        curr.sessionSaveFailed ||
        curr.status === 'completed'
      ) {
        return;
      }
      const extraSecs = minutes * 60;
      if (curr.status === 'running' && targetEndRef.current) {
        targetEndRef.current = new Date(targetEndRef.current.getTime() + extraSecs * 1000);
      }
      const next: StudyTimerState = {
        ...curr,
        targetSeconds: curr.targetSeconds + extraSecs,
        remainingSeconds: curr.remainingSeconds + extraSecs,
      };
      commitState(next);
      persist(next);
    },
    [commitState, persist],
  );

  const reset = useCallback(() => {
    const curr = stateRef.current;
    if (curr.isSavingSession || curr.sessionSaveFailed) return;
    revisionRef.current++;
    sessionLogIdRef.current = newId();
    stopChime();
    targetEndRef.current = null;
    startWallRef.current = null;
    completedAtRef.current = null;
    const next: StudyTimerState = {
      ...curr,
      status: 'initial',
      remainingSeconds: curr.targetSeconds,
      elapsedSeconds: 0,
    };
    commitState(next);
    persist(next);
  }, [commitState, persist]);

  const start = useCallback(() => {
    const curr = stateRef.current;
    if (
      restoringRef.current ||
      curr.status === 'running' ||
      curr.isSavingSession ||
      curr.sessionSaveFailed
    ) {
      return;
    }
    let base = curr;
    if (curr.status === 'completed') {
      revisionRef.current++;
      sessionLogIdRef.current = newId();
      base = {
        ...curr,
        status: 'initial',
        remainingSeconds: curr.targetSeconds,
        elapsedSeconds: 0,
      };
    }
    completedAtRef.current = null;
    stopChime();

    const now = clock();
    if (base.mode === 'stopwatch') {
      startWallRef.current = new Date(now.getTime() - base.elapsedSeconds * 1000);
    } else {
      targetEndRef.current = new Date(now.getTime() + base.remainingSeconds * 1000);
    }
    const next: StudyTimerState = { ...base, status: 'running' };
    commitState(next);
    persist(next);
  }, [clock, commitState, persist]);

  const pause = useCallback(() => {
    const curr = stateRef.current;
    if (curr.status !== 'running' || curr.isSavingSession || curr.sessionSaveFailed) return;
    const nowMs = clock().getTime();
    let updated = curr;
    if (curr.mode === 'stopwatch' && startWallRef.current) {
      updated = {
        ...curr,
        elapsedSeconds: Math.max(0, Math.floor((nowMs - startWallRef.current.getTime()) / 1000)),
      };
    } else if (targetEndRef.current) {
      updated = {
        ...curr,
        remainingSeconds: Math.max(
          0,
          Math.min(curr.targetSeconds, Math.ceil((targetEndRef.current.getTime() - nowMs) / 1000)),
        ),
      };
    }
    const next: StudyTimerState = { ...updated, status: 'paused' };
    stopChime();
    commitState(next);
    persist(next);
  }, [clock, commitState, persist]);

  const resetForDataWipe = useCallback(() => {
    stopChime();
    revisionRef.current++;
    sessionLogIdRef.current = newId();
    targetEndRef.current = null;
    startWallRef.current = null;
    completedAtRef.current = null;
    commitState(INITIAL_STATE);
    try {
      localStorage.removeItem(TIMER_STORAGE_KEY);
    } catch {
      // Ignore storage errors when blocked.
    }
  }, [commitState]);

  const endEarlyAndSave = useCallback(async (): Promise<boolean> => {
    const curr = stateRef.current;
    if (loggingRef.current || curr.isSavingSession) {
      throw new Error('Your session is still saving. Please wait.');
    }
    const rev = revisionRef.current;
    const now = clock();
    completedAtRef.current ??= now;

    const nowMs = now.getTime();
    let elapsed = curr.elapsedSeconds;
    let remaining = curr.remainingSeconds;
    if (curr.status === 'running') {
      if (curr.mode === 'stopwatch' && startWallRef.current) {
        elapsed = Math.max(0, Math.floor((nowMs - startWallRef.current.getTime()) / 1000));
      } else if (targetEndRef.current) {
        remaining = Math.max(
          0,
          Math.min(curr.targetSeconds, Math.ceil((targetEndRef.current.getTime() - nowMs) / 1000)),
        );
      }
    }

    const pausedState: StudyTimerState = {
      ...curr,
      elapsedSeconds: elapsed,
      remainingSeconds: remaining,
      status: 'paused',
      isSavingSession: true,
      sessionSaveFailed: false,
    };
    commitState(pausedState);
    persist(pausedState);
    stopChime();
    targetEndRef.current = null;
    startWallRef.current = null;

    const seconds =
      pausedState.mode === 'stopwatch'
        ? pausedState.elapsedSeconds
        : pausedState.targetSeconds - pausedState.remainingSeconds;
    const minutes = Math.round(seconds / 60);
    const shouldLog = minutes > 0 && !isBreakMode(pausedState.mode);
    const saved = !shouldLog || (await logSession(minutes, pausedState, sessionLogIdRef.current));

    if (rev !== revisionRef.current) return false;
    const afterSave: StudyTimerState = {
      ...stateRef.current,
      isSavingSession: false,
      sessionSaveFailed: !saved,
    };
    commitState(afterSave);
    persist(afterSave);
    if (!saved) {
      throw new Error('Study session was not saved. Try saving again.');
    }
    revisionRef.current++;
    sessionLogIdRef.current = newId();
    completedAtRef.current = null;
    const resetState: StudyTimerState = {
      ...afterSave,
      status: 'initial',
      remainingSeconds: afterSave.targetSeconds,
      elapsedSeconds: 0,
    };
    commitState(resetState);
    persist(resetState);
    return shouldLog;
  }, [clock, commitState, logSession, persist]);

  const canRestoreBackup =
    !loggingRef.current &&
    !state.isSavingSession &&
    !state.sessionSaveFailed &&
    (state.status === 'initial' || state.status === 'completed');

  const beginBackupRestore = useCallback(() => {
    const curr = stateRef.current;
    const ok =
      !loggingRef.current &&
      !curr.isSavingSession &&
      !curr.sessionSaveFailed &&
      (curr.status === 'initial' || curr.status === 'completed');
    if (!ok || restoringRef.current) {
      throw new Error('Save or reset your study timer before restoring a backup.');
    }
    restoringRef.current = true;
  }, []);

  const endBackupRestore = useCallback(() => {
    restoringRef.current = false;
  }, []);

  const progress =
    state.mode === 'stopwatch'
      ? 1
      : state.targetSeconds <= 0
        ? 0
        : (state.targetSeconds - state.remainingSeconds) / state.targetSeconds;

  return (
    <StudyTimerContext.Provider
      value={{
        state,
        formattedTime: formatTimerClock(state),
        progress,
        canRestoreBackup,
        selectSubject,
        setMode,
        setCustomMinutes,
        addMinutes,
        start,
        pause,
        reset,
        resetForDataWipe,
        endEarlyAndSave,
        retryCompletedSession,
        beginBackupRestore,
        endBackupRestore,
      }}
    >
      {children}
    </StudyTimerContext.Provider>
  );
}

export function useStudyTimer(): StudyTimerContextValue {
  const ctx = useContext(StudyTimerContext);
  if (!ctx) {
    throw new Error('useStudyTimer must be used inside StudyTimerProvider');
  }
  return ctx;
}
