import React, { useEffect, useId, useRef, useState } from 'react';
import { X } from 'lucide-react';

interface NeoModalProps {
  open: boolean;
  title: string;
  onClose: () => void;
  closedBy?: 'any' | 'closerequest' | 'none';
  dirty?: boolean;
  wide?: boolean;
  children: React.ReactNode;
}

export function NeoModal({
  open,
  title,
  onClose,
  closedBy = 'any',
  dirty = false,
  wide = false,
  children,
}: NeoModalProps) {
  const dialogRef = useRef<HTMLDialogElement>(null);
  const titleId = useId();
  const warnId = useId();
  const [confirmDiscard, setConfirmDiscard] = useState(false);

  useEffect(() => {
    const dialog = dialogRef.current;
    if (!dialog) return;

    if (open) {
      setConfirmDiscard(false);
      if (!dialog.open) {
        dialog.showModal();
      }
    } else if (dialog.open) {
      dialog.close();
    }
  }, [open]);

  useEffect(() => {
    const dialog = dialogRef.current;
    if (!dialog) return;

    const handleClose = () => {
      dialog.returnValue = '';
      setConfirmDiscard(false);
      onClose();
    };

    dialog.addEventListener('close', handleClose);
    return () => dialog.removeEventListener('close', handleClose);
  }, [onClose]);

  useEffect(() => {
    const dialog = dialogRef.current;
    if (!dialog || !open) return;
    if ('closedBy' in HTMLDialogElement.prototype || closedBy !== 'any' || dirty) {
      return;
    }

    const isOutside = (event: PointerEvent) => {
      const rect = dialog.getBoundingClientRect();
      return (
        event.clientX < rect.left ||
        event.clientX > rect.right ||
        event.clientY < rect.top ||
        event.clientY > rect.bottom
      );
    };

    let pressedOutside = false;
    const onPointerDown = (event: PointerEvent) => {
      pressedOutside = isOutside(event);
    };
    const onPointerUp = (event: PointerEvent) => {
      if (pressedOutside && isOutside(event)) {
        dialog.close();
      }
    };

    dialog.addEventListener('pointerdown', onPointerDown);
    dialog.addEventListener('pointerup', onPointerUp);
    return () => {
      dialog.removeEventListener('pointerdown', onPointerDown);
      dialog.removeEventListener('pointerup', onPointerUp);
    };
  }, [open, closedBy, dirty]);

  const attemptClose = () => {
    if (dirty) {
      setConfirmDiscard(true);
      return;
    }
    dialogRef.current?.close();
  };

  const handleCancel = (event: React.SyntheticEvent<HTMLDialogElement>) => {
    if (dirty) {
      event.preventDefault();
      setConfirmDiscard(true);
    }
  };

  const effectiveClosedBy = dirty ? 'none' : closedBy;

  return (
    <dialog
      ref={dialogRef}
      aria-labelledby={titleId}
      onCancel={handleCancel}
      {...({ closedby: effectiveClosedBy } as Record<string, unknown>)}
      className={`neo-dialog ${wide ? 'neo-dialog-wide' : ''}`}
    >
      <div className="flex flex-col">
        <div className="flex items-center justify-between gap-3 border-b-2 border-[var(--outline)] bg-[var(--bg-subtle)] px-5 py-3.5">
          <h2 id={titleId} className="text-lg sm:text-xl font-bold font-display text-[var(--text-primary)]">
            {title}
          </h2>
          <button
            type="button"
            onClick={attemptClose}
            aria-label="Close dialog"
            className="neo-touch-target inline-flex h-9 w-9 items-center justify-center rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] hover:bg-[var(--coral-soft)] cursor-pointer"
          >
            <X className="h-4 w-4" aria-hidden="true" />
          </button>
        </div>

        <div
          className={`px-5 py-2.5 border-b-2 border-[var(--outline)] bg-[var(--yellow-soft)] flex flex-wrap items-center justify-between gap-2 ${
            confirmDiscard ? '' : 'hidden'
          }`}
        >
          <p id={warnId} className="text-xs sm:text-sm font-semibold text-[#1E293B]">
            You have unsaved changes. Discard them?
          </p>
          <div className="flex items-center gap-2 ml-auto">
            <button
              type="button"
              aria-describedby={warnId}
              onClick={() => dialogRef.current?.close()}
              className="rounded-lg border-2 border-[#1E293B] bg-[var(--danger)] px-3 py-1 text-xs font-bold text-white cursor-pointer"
            >
              Discard changes
            </button>
            <button
              type="button"
              onClick={() => setConfirmDiscard(false)}
              className="rounded-lg border-2 border-[#1E293B] bg-white px-3 py-1 text-xs font-bold text-[#1E293B] cursor-pointer"
            >
              Keep editing
            </button>
          </div>
        </div>

        <div className="p-5">{open ? children : null}</div>
      </div>
    </dialog>
  );
}
