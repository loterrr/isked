import { useEffect, useMemo, useState } from 'react';
import { ChevronLeft, ChevronRight, Download, Layers } from 'lucide-react';
import type { ShiftPatternSchedule } from '../../types/models';
import {
  type ShiftExportMode,
  getShiftExportPages,
  renderShiftPosterPage,
} from '../../services/shiftPosterCanvas';
import { NeoModal } from '../neo/NeoModal';
import { NeoButton } from '../neo/NeoButton';

interface ExportShiftPosterModalProps {
  open: boolean;
  onClose: () => void;
  schedule: ShiftPatternSchedule;
  use24h: boolean;
}

const MODE_OPTIONS: Array<{ value: ShiftExportMode; label: string }> = [
  { value: 'single', label: 'As One Sheet (All Months)' },
  { value: 'monthly', label: 'Separate Pages — Per Month' },
  { value: 'weekly', label: 'Separate Pages — Per Week' },
  { value: 'three-months', label: 'Separate Pages — 3 Months / Page' },
];

export function ExportShiftPosterModal({
  open,
  onClose,
  schedule,
  use24h,
}: ExportShiftPosterModalProps) {
  const [mode, setMode] = useState<ShiftExportMode>('single');
  const [pageIndex, setPageIndex] = useState(0);
  const [previewUrl, setPreviewUrl] = useState<string | null>(null);
  const [filename, setFilename] = useState('shift_schedule.png');
  const [error, setError] = useState('');
  const [exportingProgress, setExportingProgress] = useState<{ done: number; total: number } | null>(
    null,
  );

  const pages = useMemo(() => getShiftExportPages(schedule, mode), [schedule, mode]);
  const safePageIndex = Math.max(0, Math.min(pages.length - 1, pageIndex));

  useEffect(() => {
    setPageIndex(0);
  }, [mode, open, schedule]);

  useEffect(() => {
    if (!open) return;
    let cancelled = false;
    setError('');
    setPreviewUrl(null);
    renderShiftPosterPage({ schedule, use24h, mode, pageIndex: safePageIndex })
      .then((res) => {
        if (cancelled) return;
        setPreviewUrl(res.dataUrl);
        setFilename(res.filename);
      })
      .catch((err) => {
        if (!cancelled) {
          setError(err instanceof Error ? err.message : 'Failed to render shift poster.');
        }
      });
    return () => {
      cancelled = true;
    };
  }, [open, schedule, use24h, mode, safePageIndex]);

  const triggerDownload = (href: string, downloadName: string) => {
    const link = document.createElement('a');
    link.href = href;
    link.download = downloadName;
    link.click();
  };

  const handleDownloadCurrent = () => {
    if (!previewUrl) return;
    triggerDownload(previewUrl, filename);
  };

  const handleDownloadAll = async () => {
    if (exportingProgress !== null || pages.length === 0) return;
    setError('');
    setExportingProgress({ done: 0, total: pages.length });
    try {
      for (let i = 0; i < pages.length; i++) {
        const res = await renderShiftPosterPage({ schedule, use24h, mode, pageIndex: i });
        triggerDownload(res.dataUrl, res.filename);
        setExportingProgress({ done: i + 1, total: pages.length });
        if (i < pages.length - 1) {
          await new Promise((resolve) => window.setTimeout(resolve, 180));
        }
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Failed while exporting separate pages.');
    } finally {
      setExportingProgress(null);
    }
  };

  return (
    <NeoModal open={open} title="Export Shift Schedule Sheet (PNG)" wide onClose={onClose}>
      <div className="space-y-4">
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 items-end">
          <div className="flex flex-col gap-1.5">
            <label htmlFor="shift-export-mode" className="text-xs font-semibold text-[var(--text-primary)]">
              Export Layout
            </label>
            <select
              id="shift-export-mode"
              value={mode}
              disabled={exportingProgress !== null}
              onChange={(e) => setMode(e.target.value as ShiftExportMode)}
              className="neo-touch-target w-full rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-2 text-sm font-semibold text-[var(--text-primary)]"
            >
              {MODE_OPTIONS.map((opt) => (
                <option key={opt.value} value={opt.value}>
                  {opt.label}
                </option>
              ))}
            </select>
          </div>

          {pages.length > 1 && (
            <div className="flex flex-col gap-1.5">
              <label htmlFor="shift-export-page" className="text-xs font-semibold text-[var(--text-primary)]">
                Preview Page ({safePageIndex + 1} of {pages.length})
              </label>
              <div className="flex items-center gap-1.5">
                <NeoButton
                  size="sm"
                  variant="secondary"
                  aria-label="Previous page"
                  disabled={safePageIndex === 0 || exportingProgress !== null}
                  onClick={() => setPageIndex((prev) => Math.max(0, prev - 1))}
                >
                  <ChevronLeft className="h-4 w-4" aria-hidden="true" />
                </NeoButton>
                <select
                  id="shift-export-page"
                  aria-label="Select page"
                  value={safePageIndex}
                  disabled={exportingProgress !== null}
                  onChange={(e) => setPageIndex(Number(e.target.value))}
                  className="neo-touch-target min-w-0 flex-1 rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-2.5 py-2 text-xs sm:text-sm font-semibold text-[var(--text-primary)]"
                >
                  {pages.map((p, idx) => (
                    <option key={p.index} value={idx}>
                      {idx + 1}/{pages.length} · {p.label}
                    </option>
                  ))}
                </select>
                <NeoButton
                  size="sm"
                  variant="secondary"
                  aria-label="Next page"
                  disabled={safePageIndex >= pages.length - 1 || exportingProgress !== null}
                  onClick={() => setPageIndex((prev) => Math.min(pages.length - 1, prev + 1))}
                >
                  <ChevronRight className="h-4 w-4" aria-hidden="true" />
                </NeoButton>
              </div>
            </div>
          )}
        </div>

        {error ? (
          <p role="alert" className="text-sm font-semibold text-[var(--danger)]">
            {error}
          </p>
        ) : previewUrl ? (
          <div className="overflow-auto rounded-2xl border-2 border-[var(--outline)] bg-[#FAF6EE] p-2 max-h-[60dvh]">
            <img
              src={previewUrl}
              alt={`${schedule.title} ${pages[safePageIndex]?.label ?? 'shift calendar'}`}
              className="w-full h-auto rounded-lg"
            />
          </div>
        ) : (
          <p className="text-sm text-[var(--text-muted)]">Rendering shift schedule sheet...</p>
        )}

        <div className="flex flex-wrap justify-end gap-2">
          <NeoButton variant="secondary" disabled={exportingProgress !== null} onClick={onClose}>
            Close
          </NeoButton>
          {pages.length === 1 ? (
            <NeoButton variant="primary" disabled={!previewUrl} onClick={handleDownloadCurrent}>
              <Download className="h-4 w-4" aria-hidden="true" /> Download PNG
            </NeoButton>
          ) : (
            <>
              <NeoButton
                variant="secondary"
                disabled={!previewUrl || exportingProgress !== null}
                onClick={handleDownloadCurrent}
              >
                <Download className="h-4 w-4" aria-hidden="true" /> Download This Page (PNG)
              </NeoButton>
              <NeoButton
                variant="primary"
                disabled={exportingProgress !== null}
                onClick={() => void handleDownloadAll()}
              >
                <Layers className="h-4 w-4" aria-hidden="true" />
                {exportingProgress
                  ? `Exporting ${exportingProgress.done} / ${exportingProgress.total}...`
                  : `Download All ${pages.length} Pages`}
              </NeoButton>
            </>
          )}
        </div>
      </div>
    </NeoModal>
  );
}
