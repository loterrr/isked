import { useEffect, useState } from 'react';
import { Download } from 'lucide-react';
import type { ScheduleEntry } from '../../types/models';
import { renderSchedulePosterPng } from '../../services/schedulePosterCanvas';
import { NeoModal } from '../neo/NeoModal';
import { NeoButton } from '../neo/NeoButton';

interface ExportPosterModalProps {
  open: boolean;
  onClose: () => void;
  entries: ScheduleEntry[];
  scheduleTitle: string;
  use24h: boolean;
}

export function ExportPosterModal({
  open,
  onClose,
  entries,
  scheduleTitle,
  use24h,
}: ExportPosterModalProps) {
  const [previewUrl, setPreviewUrl] = useState<string | null>(null);
  const [filename, setFilename] = useState('isked_schedule.png');
  const [error, setError] = useState('');

  useEffect(() => {
    if (!open) return;
    let cancelled = false;
    setError('');
    setPreviewUrl(null);
    renderSchedulePosterPng({ entries, scheduleTitle, use24h })
      .then((res) => {
        if (cancelled) return;
        setPreviewUrl(res.dataUrl);
        setFilename(res.filename);
      })
      .catch((err) => {
        if (!cancelled) {
          setError(err instanceof Error ? err.message : 'Failed to render poster.');
        }
      });
    return () => {
      cancelled = true;
    };
  }, [open, entries, scheduleTitle, use24h]);

  const handleDownload = () => {
    if (!previewUrl) return;
    const link = document.createElement('a');
    link.href = previewUrl;
    link.download = filename;
    link.click();
  };

  return (
    <NeoModal open={open} title="Export Schedule Poster (PNG)" wide onClose={onClose}>
      <div className="space-y-4">
        {error ? (
          <p className="text-sm font-semibold text-[var(--danger)]">{error}</p>
        ) : previewUrl ? (
          <div className="overflow-auto rounded-2xl border-2 border-[var(--outline)] bg-[#FAF6EE] p-2 max-h-[60dvh]">
            <img
              src={previewUrl}
              alt={`${scheduleTitle} printable timetable poster`}
              className="w-full h-auto rounded-lg"
            />
          </div>
        ) : (
          <p className="text-sm text-[var(--text-muted)]">Rendering high-resolution poster...</p>
        )}

        <div className="flex justify-end gap-2">
          <NeoButton variant="secondary" onClick={onClose}>
            Close
          </NeoButton>
          <NeoButton variant="primary" disabled={!previewUrl} onClick={handleDownload}>
            <Download className="h-4 w-4" aria-hidden="true" /> Download PNG
          </NeoButton>
        </div>
      </div>
    </NeoModal>
  );
}
