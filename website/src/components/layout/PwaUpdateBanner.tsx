import { useEffect, useRef, useState } from 'react';
import { RefreshCw, X } from 'lucide-react';

export function PwaUpdateBanner() {
  const [needRefresh, setNeedRefresh] = useState(false);
  const registrationRef = useRef<ServiceWorkerRegistration | null>(null);
  const waitingWorkerRef = useRef<ServiceWorker | null>(null);
  const reloadingRef = useRef(false);

  useEffect(() => {
    if (typeof window === 'undefined' || !('serviceWorker' in navigator)) {
      return;
    }

    let cancelled = false;
    let activeRegistration: ServiceWorkerRegistration | null = null;

    const onControllerChange = () => {
      if (reloadingRef.current) {
        window.location.reload();
      }
    };

    const handleUpdateFound = () => {
      const installing = activeRegistration?.installing;
      if (!installing) return;
      installing.addEventListener('statechange', () => {
        if (
          !cancelled &&
          installing.state === 'installed' &&
          navigator.serviceWorker.controller
        ) {
          waitingWorkerRef.current = activeRegistration?.waiting ?? installing;
          setNeedRefresh(true);
        }
      });
    };

    navigator.serviceWorker.addEventListener('controllerchange', onControllerChange);

    void navigator.serviceWorker
      .register('/sw.js', { scope: '/' })
      .then((reg) => {
        if (cancelled) return;
        activeRegistration = reg;
        registrationRef.current = reg;
        if (reg.waiting && navigator.serviceWorker.controller) {
          waitingWorkerRef.current = reg.waiting;
          setNeedRefresh(true);
        }
        reg.addEventListener('updatefound', handleUpdateFound);
      })
      .catch(() => {
        // Ignore registration errors in environments without PWA service worker support.
      });

    return () => {
      cancelled = true;
      navigator.serviceWorker.removeEventListener('controllerchange', onControllerChange);
      activeRegistration?.removeEventListener('updatefound', handleUpdateFound);
    };
  }, []);

  const handleReload = () => {
    reloadingRef.current = true;
    const waiting = waitingWorkerRef.current ?? registrationRef.current?.waiting;
    if (waiting) {
      waiting.postMessage({ type: 'SKIP_WAITING' });
      return;
    }
    window.location.reload();
  };

  if (!needRefresh) return null;

  return (
    <div
      role="status"
      aria-live="polite"
      className="fixed bottom-20 left-4 right-4 z-50 md:bottom-6 md:left-auto md:right-6 md:max-w-md"
    >
      <div className="flex items-center gap-3 rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-4 py-3 text-sm neo-shadow-sm">
        <RefreshCw className="h-4 w-4 shrink-0 text-[var(--coral-cta)]" aria-hidden="true" />
        <div className="flex-1 min-w-0">
          <p className="font-display font-bold text-[var(--text-primary)] leading-tight">
            Update available
          </p>
          <p className="text-xs text-[var(--text-muted)] mt-0.5">
            Reload to apply the latest offline version.
          </p>
        </div>
        <button
          type="button"
          onClick={handleReload}
          className="shrink-0 rounded-lg border-2 border-[var(--outline)] bg-[var(--yellow)] px-3 py-1.5 font-display text-xs font-bold text-[#1E293B] hover:brightness-105 cursor-pointer"
        >
          Reload
        </button>
        <button
          type="button"
          onClick={() => setNeedRefresh(false)}
          className="shrink-0 rounded-lg border-2 border-[var(--outline)] bg-[var(--bg-subtle)] px-2.5 py-1.5 font-display text-xs font-bold text-[var(--text-primary)] hover:brightness-95 cursor-pointer"
        >
          Later
        </button>
        <button
          type="button"
          onClick={() => setNeedRefresh(false)}
          aria-label="Dismiss update banner"
          className="rounded-lg p-1 hover:bg-black/10 cursor-pointer"
        >
          <X className="h-3.5 w-3.5" aria-hidden="true" />
        </button>
      </div>
    </div>
  );
}
