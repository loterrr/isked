import { useEffect, useId, useRef } from 'react';
import { NeoButton } from './NeoButton';

interface UnsavedChangesDialogProps {
  open: boolean;
  onStay: () => void;
  onDiscard: () => void;
}

export function UnsavedChangesDialog({ open, onStay, onDiscard }: UnsavedChangesDialogProps) {
  const ref = useRef<HTMLDialogElement>(null);
  const titleId = useId();

  useEffect(() => {
    const dialog = ref.current;
    if (!dialog) return;
    if (open && !dialog.open) {
      dialog.showModal();
    } else if (!open && dialog.open) {
      dialog.close();
    }
  }, [open]);

  return (
    <dialog
      ref={ref}
      aria-labelledby={titleId}
      onCancel={(e) => {
        e.preventDefault();
        onStay();
      }}
      className="neo-dialog"
    >
      <div className="p-5 flex flex-col gap-4">
        <h2 id={titleId} className="text-xl font-bold font-display">
          Discard unsaved changes?
        </h2>
        <p className="text-sm text-[var(--text-muted)]">
          Your edits have not been saved yet. Leaving now will discard them.
        </p>
        <div className="flex flex-wrap justify-end gap-2 pt-2">
          <NeoButton variant="danger" onClick={onDiscard}>
            Discard
          </NeoButton>
          <NeoButton variant="secondary" autoFocus onClick={onStay}>
            Keep editing
          </NeoButton>
        </div>
      </div>
    </dialog>
  );
}
