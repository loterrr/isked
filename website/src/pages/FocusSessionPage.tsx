import { useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { ArrowLeft, Pause, Play, Save } from 'lucide-react';
import { useStudyTimer } from '../state/StudyTimerContext';
import { useToast } from '../state/ToastContext';
import { NeoCard } from '../components/neo/NeoCard';
import { NeoBadge } from '../components/neo/NeoBadge';
import { NeoButton } from '../components/neo/NeoButton';

export function FocusSessionPage() {
  const navigate = useNavigate();
  const { showToast } = useToast();
  const { state, formattedTime, start, pause, endEarlyAndSave } = useStudyTimer();

  useEffect(() => {
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.code === 'Space' && e.target === document.body) {
        e.preventDefault();
        if (state.status === 'running') pause();
        else start();
      } else if (e.key === 'Escape') {
        navigate('/study-timer');
      }
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [navigate, pause, start, state.status]);

  return (
    <div className="min-h-[75dvh] flex flex-col items-center justify-center">
      <NeoCard elevation="lg" padding="lg" tone="yellow" className="w-full max-w-xl text-center space-y-6">
        <div className="flex items-center justify-between">
          <NeoButton variant="secondary" size="sm" onClick={() => navigate('/study-timer')}>
            <ArrowLeft className="h-4 w-4" aria-hidden="true" /> Exit Fullscreen
          </NeoButton>
          <NeoBadge tone={state.status === 'running' ? 'teal' : 'yellow'}>
            {state.status.toUpperCase()}
          </NeoBadge>
        </div>

        <div className="py-6 space-y-2">
          <p className="text-sm font-semibold text-[var(--text-muted)]">{state.selectedSubject}</p>
          <h1 className="font-display text-6xl sm:text-7xl font-bold tracking-tight tabular-nums">
            {formattedTime}
          </h1>
          <p className="text-xs text-[var(--text-muted)]">Press Space to toggle · Esc to return</p>
        </div>

        <div className="flex flex-wrap justify-center gap-3">
          {state.status === 'running' ? (
            <NeoButton size="lg" variant="yellow" onClick={pause}>
              <Pause className="h-5 w-5" aria-hidden="true" /> Pause
            </NeoButton>
          ) : (
            <NeoButton size="lg" variant="primary" onClick={start}>
              <Play className="h-5 w-5" aria-hidden="true" />{' '}
              {state.status === 'paused' ? 'Resume' : 'Start Focus'}
            </NeoButton>
          )}

          {(state.status === 'running' || state.status === 'paused') && (
            <NeoButton
              size="lg"
              variant="teal"
              onClick={async () => {
                try {
                  const saved = await endEarlyAndSave();
                  showToast(
                    saved
                      ? 'Study session saved!'
                      : 'Timer ended (under 1 min or break — not logged).',
                    saved ? 'success' : 'info',
                  );
                  navigate('/study-timer');
                } catch (err) {
                  showToast(err instanceof Error ? err.message : 'Save failed', 'error');
                }
              }}
            >
              <Save className="h-5 w-5" aria-hidden="true" /> Finish & Save
            </NeoButton>
          )}
        </div>
      </NeoCard>
    </div>
  );
}
