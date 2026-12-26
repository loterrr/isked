import React, { useRef, useState } from 'react';
import { RotateCcw } from 'lucide-react';
import { NeoButton } from '../neo/NeoButton';

export interface CropRectPct {
  x: number; // 0..1
  y: number; // 0..1
  w: number; // 0..1
  h: number; // 0..1
}

interface ImageCropperProps {
  imageUrl: string;
  crop: CropRectPct;
  onChange: (next: CropRectPct) => void;
}

export async function cropImageToBlob(
  imageUrl: string,
  crop: CropRectPct,
): Promise<{ blob: Blob; dataUrl: string }> {
  const img = await new Promise<HTMLImageElement>((resolve, reject) => {
    const el = new Image();
    el.onload = () => resolve(el);
    el.onerror = () => reject(new Error('Could not decode image for cropping.'));
    el.src = imageUrl;
  });

  const sx = Math.max(0, Math.round(crop.x * img.naturalWidth));
  const sy = Math.max(0, Math.round(crop.y * img.naturalHeight));
  const sw = Math.max(1, Math.round(crop.w * img.naturalWidth));
  const sh = Math.max(1, Math.round(crop.h * img.naturalHeight));

  const canvas = document.createElement('canvas');
  canvas.width = sw;
  canvas.height = sh;
  const ctx = canvas.getContext('2d');
  if (!ctx) throw new Error('Canvas 2D unavailable.');
  ctx.drawImage(img, sx, sy, sw, sh, 0, 0, sw, sh);

  const dataUrl = canvas.toDataURL('image/png');
  const blob = await new Promise<Blob>((resolve, reject) => {
    canvas.toBlob((b) => (b ? resolve(b) : reject(new Error('Could not crop image.'))), 'image/png');
  });
  return { blob, dataUrl };
}

export function ImageCropper({ imageUrl, crop, onChange }: ImageCropperProps) {
  const boxRef = useRef<HTMLDivElement>(null);
  const [dragStart, setDragStart] = useState<{ x: number; y: number } | null>(null);

  const relativePoint = (e: React.PointerEvent<HTMLDivElement>) => {
    const rect = boxRef.current?.getBoundingClientRect();
    if (!rect || rect.width === 0 || rect.height === 0) return { x: 0, y: 0 };
    return {
      x: Math.min(1, Math.max(0, (e.clientX - rect.left) / rect.width)),
      y: Math.min(1, Math.max(0, (e.clientY - rect.top) / rect.height)),
    };
  };

  const handlePointerDown = (e: React.PointerEvent<HTMLDivElement>) => {
    setDragStart(relativePoint(e));
  };

  const handlePointerMove = (e: React.PointerEvent<HTMLDivElement>) => {
    if (!dragStart) return;
    const pt = relativePoint(e);
    const x = Math.min(dragStart.x, pt.x);
    const y = Math.min(dragStart.y, pt.y);
    const w = Math.max(0.08, Math.abs(pt.x - dragStart.x));
    const h = Math.max(0.08, Math.abs(pt.y - dragStart.y));
    onChange({
      x,
      y,
      w: Math.min(1 - x, w),
      h: Math.min(1 - y, h),
    });
  };

  const handlePointerUp = () => {
    setDragStart(null);
  };

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <p className="text-xs font-semibold text-[var(--text-muted)]">
          Drag across the image to crop to just your timetable, or keep full image.
        </p>
        <NeoButton
          size="sm"
          variant="secondary"
          onClick={() => onChange({ x: 0, y: 0, w: 1, h: 1 })}
        >
          <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" /> Full Image
        </NeoButton>
      </div>

      <div className="rounded-2xl neo-border bg-black/5 p-1 flex items-center justify-center">
        <div
          ref={boxRef}
          onPointerDown={handlePointerDown}
          onPointerMove={handlePointerMove}
          onPointerUp={handlePointerUp}
          onPointerLeave={handlePointerUp}
          className="relative inline-block select-none touch-none overflow-hidden cursor-crosshair"
        >
          <img
            src={imageUrl}
            alt="Selected schedule preview"
            draggable={false}
            className="max-h-[420px] max-w-full w-auto object-contain block"
          />
          <div
            aria-hidden="true"
            className="pointer-events-none absolute border-3 border-[var(--coral)] bg-[var(--coral)]/15"
            style={{
              left: `${crop.x * 100}%`,
              top: `${crop.y * 100}%`,
              width: `${crop.w * 100}%`,
              height: `${crop.h * 100}%`,
            }}
          />
        </div>
      </div>

      <div className="grid grid-cols-2 sm:grid-cols-4 gap-2 text-xs">
        <label className="flex flex-col gap-0.5 font-semibold">
          <span>Left ({Math.round(crop.x * 100)}%)</span>
          <input
            type="range"
            min={0}
            max={80}
            value={Math.round(crop.x * 100)}
            onChange={(e) => {
              const x = Number(e.target.value) / 100;
              onChange({ ...crop, x, w: Math.min(crop.w, 1 - x) });
            }}
          />
        </label>
        <label className="flex flex-col gap-0.5 font-semibold">
          <span>Top ({Math.round(crop.y * 100)}%)</span>
          <input
            type="range"
            min={0}
            max={80}
            value={Math.round(crop.y * 100)}
            onChange={(e) => {
              const y = Number(e.target.value) / 100;
              onChange({ ...crop, y, h: Math.min(crop.h, 1 - y) });
            }}
          />
        </label>
        <label className="flex flex-col gap-0.5 font-semibold">
          <span>Width ({Math.round(crop.w * 100)}%)</span>
          <input
            type="range"
            min={15}
            max={100}
            value={Math.round(crop.w * 100)}
            onChange={(e) => {
              const w = Math.min(1 - crop.x, Number(e.target.value) / 100);
              onChange({ ...crop, w });
            }}
          />
        </label>
        <label className="flex flex-col gap-0.5 font-semibold">
          <span>Height ({Math.round(crop.h * 100)}%)</span>
          <input
            type="range"
            min={15}
            max={100}
            value={Math.round(crop.h * 100)}
            onChange={(e) => {
              const h = Math.min(1 - crop.y, Number(e.target.value) / 100);
              onChange({ ...crop, h });
            }}
          />
        </label>
      </div>
    </div>
  );
}
