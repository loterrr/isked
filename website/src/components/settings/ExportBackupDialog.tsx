import React, { useEffect, useState } from 'react';
import { Download } from 'lucide-react';
import { exportEncryptedBackup } from '../../services/backupRestoreService';
import { useToast } from '../../state/ToastContext';
import { NeoModal } from '../neo/NeoModal';
import { NeoInput } from '../neo/NeoInput';
import { NeoButton } from '../neo/NeoButton';

interface ExportBackupDialogProps {
  open: boolean;
  onClose: () => void;
}

export function ExportBackupDialog({ open, onClose }: ExportBackupDialogProps) {
  const { showToast } = useToast();
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const [errorMsg, setErrorMsg] = useState('');
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (open) {
      setPassword('');
      setConfirm('');
      setErrorMsg('');
      setBusy(false);
    }
  }, [open]);

  const dirty = password.length > 0 || confirm.length > 0;

  const handleExport = async (event: React.FormEvent) => {
    event.preventDefault();
    if (password.length < 6) {
      setErrorMsg('Use at least 6 characters for your backup password.');
      return;
    }
    if (password !== confirm) {
      setErrorMsg('Passwords do not match.');
      return;
    }

    setErrorMsg('');
    setBusy(true);
    try {
      const { filename, blob } = await exportEncryptedBackup(password);
      const url = URL.createObjectURL(blob);
      const link = document.createElement('a');
      link.href = url;
      link.download = filename;
      link.click();
      window.setTimeout(() => URL.revokeObjectURL(url), 1000);
      showToast(`Saved backup file ${filename}.`, 'success');
      onClose();
    } catch (err) {
      setErrorMsg(err instanceof Error ? err.message : 'Failed to export backup.');
    } finally {
      setBusy(false);
    }
  };

  return (
    <NeoModal open={open} title="Save Backup File" dirty={dirty} onClose={onClose}>
      <form onSubmit={handleExport} className="space-y-4">
        <p className="text-xs text-[var(--text-muted)]">
          Creates a password-protected backup file (.isked) that also works with the iSked mobile
          app. Keep your password safe — backups cannot be recovered without it.
        </p>

        <NeoInput
          label="Backup Password"
          hint="At least 6 characters."
          type="password"
          minLength={6}
          required
          autoComplete="new-password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          autoFocus
        />

        <NeoInput
          label="Confirm Password"
          type="password"
          minLength={6}
          required
          autoComplete="new-password"
          value={confirm}
          onChange={(e) => setConfirm(e.target.value)}
        />

        {errorMsg && (
          <p role="alert" className="text-xs font-bold text-[var(--danger)]">
            {errorMsg}
          </p>
        )}

        <div className="flex justify-end gap-2 pt-1">
          <NeoButton variant="secondary" onClick={onClose}>
            Cancel
          </NeoButton>
          <NeoButton type="submit" variant="primary" disabled={busy}>
            <Download className="h-4 w-4" aria-hidden="true" />{' '}
            {busy ? 'Saving...' : 'Save Backup File'}
          </NeoButton>
        </div>
      </form>
    </NeoModal>
  );
}
