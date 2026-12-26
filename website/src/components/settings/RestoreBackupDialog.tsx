import React, { useEffect, useState } from 'react';
import { Upload } from 'lucide-react';
import {
  MAX_BACKUP_BYTES,
  inspectBackupContent,
  restoreFromBackupContent,
  type BackupSummary,
} from '../../services/backupRestoreService';
import { useStudyTimer } from '../../state/StudyTimerContext';
import { useToast } from '../../state/ToastContext';
import { NeoModal } from '../neo/NeoModal';
import { NeoInput } from '../neo/NeoInput';
import { NeoButton } from '../neo/NeoButton';

interface RestoreBackupDialogProps {
  open: boolean;
  onClose: () => void;
}

export function RestoreBackupDialog({ open, onClose }: RestoreBackupDialogProps) {
  const { showToast } = useToast();
  const { beginBackupRestore, endBackupRestore } = useStudyTimer();

  const [fileName, setFileName] = useState('');
  const [fileContent, setFileContent] = useState('');
  const [password, setPassword] = useState('');
  const [summary, setSummary] = useState<BackupSummary | null>(null);
  const [errorMsg, setErrorMsg] = useState('');
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (open) {
      setFileName('');
      setFileContent('');
      setPassword('');
      setSummary(null);
      setErrorMsg('');
      setBusy(false);
    }
  }, [open]);

  const handleFilePick = async (file: File | undefined) => {
    if (!file) return;
    if (file.size > MAX_BACKUP_BYTES) {
      setSummary(null);
      setFileName('');
      setFileContent('');
      setErrorMsg('Backup is too large to restore safely (maximum 64 MB).');
      return;
    }
    const text = await file.text();
    setFileName(file.name);
    setFileContent(text);
    setSummary(null);
    setErrorMsg('');
  };

  const handleInspect = async (event: React.FormEvent) => {
    event.preventDefault();
    if (!fileContent) {
      setErrorMsg('Select a .isked backup file first.');
      return;
    }
    setErrorMsg('');
    setBusy(true);
    try {
      const preview = await inspectBackupContent(fileContent, password);
      setSummary(preview);
    } catch (err) {
      setSummary(null);
      setErrorMsg(err instanceof Error ? err.message : 'Could not unlock backup file.');
    } finally {
      setBusy(false);
    }
  };

  const handleConfirmRestore = async () => {
    if (!fileContent || !summary) return;
    setErrorMsg('');
    setBusy(true);
    try {
      await restoreFromBackupContent(fileContent, password, {
        beginRestore: beginBackupRestore,
        endRestore: endBackupRestore,
      });
      showToast('Backup restored into local browser storage!', 'success');
      onClose();
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Backup restore failed.');
    } finally {
      setBusy(false);
    }
  };

  return (
    <NeoModal open={open} title="Restore from Backup" dirty={Boolean(fileContent)} onClose={onClose}>
      <div className="space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-2 rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-subtle)] p-3">
          <div className="min-w-0">
            <p className="text-xs font-bold">
              {fileName || 'No backup file selected'}
            </p>
            <p className="text-[11px] text-[var(--text-muted)]">
              Works with .isked backup files
            </p>
          </div>
          <label className="neo-pressable inline-flex items-center gap-1.5 rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-1.5 text-xs font-bold cursor-pointer focus-within:outline-3 focus-within:outline-[var(--coral)] focus-within:outline-offset-2">
            <Upload className="h-3.5 w-3.5" aria-hidden="true" />
            <span>Choose Backup File (.isked)</span>
            <input
              type="file"
              accept=".isked,application/json"
              className="visually-hidden"
              onChange={(e) => {
                void handleFilePick(e.target.files?.[0]);
              }}
            />
          </label>
        </div>

        <form onSubmit={handleInspect} className="space-y-3">
          <NeoInput
            label="Backup Password"
            type="password"
            required
            autoComplete="current-password"
            value={password}
            onChange={(e) => {
              setPassword(e.target.value);
              setSummary(null);
            }}
          />

          {!summary && (
            <div className="flex justify-end gap-2">
              <NeoButton variant="secondary" onClick={onClose}>
                Cancel
              </NeoButton>
              <NeoButton type="submit" variant="primary" disabled={busy || !fileContent}>
                {busy ? 'Unlocking...' : 'Preview Backup'}
              </NeoButton>
            </div>
          )}
        </form>

        {summary && (
          <div className="rounded-2xl border-2 border-[var(--outline)] bg-[var(--yellow-soft)] p-3.5 space-y-2 text-[#1E293B]">
            <p className="font-display text-sm font-bold">
              Backup Preview (Exported {new Date(summary.exportedAt).toLocaleString()})
            </p>
            <ul className="grid grid-cols-2 gap-1 text-xs font-semibold">
              <li>Schedules: {summary.schedulesCount}</li>
              <li>Classes: {summary.classesCount}</li>
              <li>Assignments: {summary.assignmentsCount}</li>
              <li>Grades: {summary.gradesCount}</li>
              <li>Study Sessions: {summary.studySessionsCount}</li>
              <li>Shift Patterns: {summary.shiftPatternsCount}</li>
            </ul>
            <p className="text-xs font-semibold text-[#991B1B]">
              Restoring replaces all current browser schedules, grades, and tasks.
            </p>
            <div className="flex justify-end gap-2 pt-1">
              <NeoButton variant="danger" disabled={busy} onClick={handleConfirmRestore}>
                {busy ? 'Restoring...' : 'Confirm Replace'}
              </NeoButton>
              <NeoButton variant="secondary" autoFocus onClick={onClose}>
                Cancel
              </NeoButton>
            </div>
          </div>
        )}

        {errorMsg && (
          <p role="alert" className="text-xs font-bold text-[var(--danger)]">
            {errorMsg}
          </p>
        )}
      </div>
    </NeoModal>
  );
}
