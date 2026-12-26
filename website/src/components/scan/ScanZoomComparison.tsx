import { useState } from 'react';
import { ZoomIn, ZoomOut, RotateCcw } from 'lucide-react';
import { NeoButton } from '../neo/NeoButton';

interface ScanZoomComparisonProps {
  imageDataUrl: string;
}

export function ScanZoomComparison({ imageDataUrl }: ScanZoomComparisonProps) {
  const [zoom, setZoom] = useState(1);

  return (
    <div className="rounded-2xl neo-border bg-[var(--bg-surface)] overflow-hidden neo-shadow-sm">
      <div className="flex flex-wrap items-center justify-between gap-2 border-b-2 border-[var(--outline)] bg-[var(--bg-subtle)] px-3.5 py-2.5">
        <span className="font-display text-sm font-bold">Source Image Comparison</span>
        <div className="flex items-center gap-1.5">
          <NeoButton
            size="sm"
            variant="secondary"
            aria-label="Zoom out"
            onClick={() => setZoom((z) => Math.max(1, Number((z - 0.5).toFixed(1))))}
          >
            <ZoomOut className="h-3.5 w-3.5" aria-hidden="true" />
          </NeoButton>
          <span className="min-w-[44px] text-center font-display text-xs font-bold">
            {zoom.toFixed(1)}x
          </span>
          <NeoButton
            size="sm"
            variant="secondary"
            aria-label="Zoom in"
            onClick={() => setZoom((z) => Math.min(4, Number((z + 0.5).toFixed(1))))}
          >
            <ZoomIn className="h-3.5 w-3.5" aria-hidden="true" />
          </NeoButton>
          <NeoButton
            size="sm"
            variant="ghost"
            aria-label="Reset zoom"
            onClick={() => setZoom(1)}
          >
            <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" />
          </NeoButton>
        </div>
      </div>

      <div className="overflow-auto max-h-[65dvh] p-2 bg-black/5">
        <img
          src={imageDataUrl}
          alt="Scanned schedule source for side-by-side comparison"
          style={{ width: `${zoom * 100}%`, maxWidth: 'none' }}
          className="h-auto rounded-lg"
        />
      </div>
    </div>
  );
}
