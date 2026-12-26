import React, { createContext, useCallback, useContext, useEffect, useRef, useState } from 'react';
import { CheckCircle2, Info, AlertTriangle, X } from 'lucide-react';

export type ToastTone = 'info' | 'success' | 'error';

export interface ToastAction {
  label: string;
  onClick: () => void;
}

interface ToastItem {
  id: number;
  message: string;
  tone: ToastTone;
  action?: ToastAction;
}

interface ToastContextValue {
  showToast: (message: string, tone?: ToastTone, action?: ToastAction) => void;
  announce: (message: string, priority?: 'polite' | 'assertive') => void;
}

const ToastContext = createContext<ToastContextValue | null>(null);

export function ToastProvider({ children }: { children: React.ReactNode }) {
  const [toasts, setToasts] = useState<ToastItem[]>([]);
  const [politeText, setPoliteText] = useState('');
  const [assertiveText, setAssertiveText] = useState('');
  const nextId = useRef(1);
  const timersRef = useRef<Map<number, number>>(new Map());

  const announce = useCallback((message: string, priority: 'polite' | 'assertive' = 'polite') => {
    if (priority === 'assertive') {
      setAssertiveText('');
      window.setTimeout(() => setAssertiveText(message), 20);
    } else {
      setPoliteText('');
      window.setTimeout(() => setPoliteText(message), 20);
    }
  }, []);

  const dismiss = useCallback((id: number) => {
    const timer = timersRef.current.get(id);
    if (timer !== undefined) {
      window.clearTimeout(timer);
      timersRef.current.delete(id);
    }
    setToasts((prev) => prev.filter((item) => item.id !== id));
  }, []);

  const showToast = useCallback(
    (message: string, tone: ToastTone = 'info', action?: ToastAction) => {
      const id = nextId.current++;
      setToasts((prev) => [...prev.slice(-2), { id, message, tone, action }]);
      announce(message, tone === 'error' ? 'assertive' : 'polite');
      const timer = window.setTimeout(() => dismiss(id), action ? 6000 : 4000);
      timersRef.current.set(id, timer);
    },
    [announce, dismiss],
  );

  useEffect(() => {
    const timers = timersRef.current;
    return () => {
      for (const timer of timers.values()) {
        window.clearTimeout(timer);
      }
      timers.clear();
      setPoliteText('');
      setAssertiveText('');
    };
  }, []);

  return (
    <ToastContext.Provider value={{ showToast, announce }}>
      {children}
      <div className="visually-hidden" aria-live="polite" aria-atomic="true">
        {politeText}
      </div>
      <div className="visually-hidden" aria-live="assertive" aria-atomic="true">
        {assertiveText}
      </div>
      <div className="fixed bottom-20 right-4 z-50 flex flex-col gap-2 md:bottom-6 max-w-sm w-[calc(100vw-2rem)] pointer-events-none">
        {toasts.map((toast) => {
          const Icon =
            toast.tone === 'success'
              ? CheckCircle2
              : toast.tone === 'error'
                ? AlertTriangle
                : Info;
          const accentClass =
            toast.tone === 'success'
              ? 'bg-[var(--teal-soft)] border-[var(--outline)]'
              : toast.tone === 'error'
                ? 'bg-[var(--danger-soft)] border-[var(--outline)]'
                : 'bg-[var(--bg-surface)] border-[var(--outline)]';

          return (
            <div
              key={toast.id}
              className={`pointer-events-auto flex items-center gap-2.5 rounded-2xl border-2 px-4 py-3 text-sm font-medium neo-shadow-sm ${accentClass}`}
            >
              <Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
              <span className="flex-1 leading-snug">{toast.message}</span>
              {toast.action && (
                <button
                  type="button"
                  onClick={() => {
                    toast.action?.onClick();
                    dismiss(toast.id);
                  }}
                  className="shrink-0 rounded-lg border-2 border-[var(--outline)] bg-[var(--yellow)] px-2.5 py-1 font-display text-xs font-bold text-[#1E293B] hover:brightness-105 cursor-pointer"
                >
                  {toast.action.label}
                </button>
              )}
              <button
                type="button"
                onClick={() => dismiss(toast.id)}
                aria-label="Dismiss notification"
                className="rounded-lg p-1 hover:bg-black/10 cursor-pointer"
              >
                <X className="h-3.5 w-3.5" aria-hidden="true" />
              </button>
            </div>
          );
        })}
      </div>
    </ToastContext.Provider>
  );
}

export function useToast(): ToastContextValue {
  const ctx = useContext(ToastContext);
  if (!ctx) {
    throw new Error('useToast must be used inside ToastProvider');
  }
  return ctx;
}
