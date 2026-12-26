import React, { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Camera, FileText, Repeat, Sparkles, Upload, X } from 'lucide-react';
import { parseScheduleFromText } from '../services/extraction/csvTextImport';
import { parseScheduleFromOcr } from '../services/extraction/scheduleParser';
import { recognizeScheduleImage } from '../services/extraction/ocrWorkerService';
import { useToast } from '../state/ToastContext';
import { NeoTabs } from '../components/neo/NeoTabs';
import { NeoCard } from '../components/neo/NeoCard';
import { NeoButton, NeoLinkButton } from '../components/neo/NeoButton';
import { NeoBadge } from '../components/neo/NeoBadge';
import { ImageCropper, cropImageToBlob, type CropRectPct } from '../components/scan/ImageCropper';

type ImportTab = 'ocr' | 'text';

const MAX_TEXT_FILE_BYTES = 5 * 1024 * 1024;

const SAMPLE_STUDY_LOAD = `CS 201 Data Structures MWF 08:00-09:30 Room 304 Prof. Elena Santos
MATH 105 Discrete Mathematics TTh 1:30 PM - 3:00 PM Hall 210 Dr. Marco Reyes
CS 204 Database Systems Sat 09:00-12:00 Tech Lab 2 Prof. Carla Mendoza`;

export function ImportPage() {
  const navigate = useNavigate();
  const { showToast } = useToast();
  const [tab, setTab] = useState<ImportTab>('ocr');

  // Image OCR state
  const [imageUrl, setImageUrl] = useState<string | null>(null);
  const [fileName, setFileName] = useState('schedule_image.png');
  const [crop, setCrop] = useState<CropRectPct>({ x: 0, y: 0, w: 1, h: 1 });
  const [scanning, setScanning] = useState(false);
  const [scanStage, setScanStage] = useState('');
  const [scanProgress, setScanProgress] = useState(0);
  const abortRef = useRef<AbortController | null>(null);

  // Text / CSV state
  const [rawText, setRawText] = useState('');
  const imageUrlRef = useRef<string | null>(null);
  imageUrlRef.current = imageUrl;

  useEffect(() => {
    return () => {
      abortRef.current?.abort();
      if (imageUrlRef.current) {
        URL.revokeObjectURL(imageUrlRef.current);
      }
    };
  }, []);

  const handleImageFile = (file: File | undefined) => {
    if (!file) return;
    if (!file.type.startsWith('image/')) {
      showToast('Select a PNG, JPG, or WebP image file.', 'error');
      return;
    }
    if (imageUrl) URL.revokeObjectURL(imageUrl);
    setImageUrl(URL.createObjectURL(file));
    setFileName(file.name);
    setCrop({ x: 0, y: 0, w: 1, h: 1 });
  };

  const handleRunOcr = async () => {
    if (!imageUrl) return;
    const controller = new AbortController();
    abortRef.current = controller;
    setScanning(true);
    setScanStage('Preparing image...');
    setScanProgress(5);

    try {
      const { blob, dataUrl } = await cropImageToBlob(imageUrl, crop);
      const ocrResult = await recognizeScheduleImage(
        blob,
        (stage, pct) => {
          setScanStage(stage);
          setScanProgress(pct);
        },
        controller.signal,
      );
      const extraction = parseScheduleFromOcr(ocrResult);
      extraction.sourceImageDataUrl = dataUrl;
      navigate('/import/review', {
        state: {
          extraction,
          sourceImageDataUrl: dataUrl,
          fileName,
          sourceType: 'image',
        },
      });
    } catch (err) {
      if (!controller.signal.aborted) {
        showToast(
          err instanceof Error ? err.message : 'Offline scan could not read this image.',
          'error',
        );
      }
    } finally {
      setScanning(false);
      abortRef.current = null;
    }
  };

  const handleCancelScan = () => {
    abortRef.current?.abort();
    setScanning(false);
    setScanStage('');
  };

  const handleParseText = (event: React.FormEvent) => {
    event.preventDefault();
    if (!rawText.trim()) {
      showToast('Paste schedule text or CSV rows before parsing.', 'error');
      return;
    }
    const extraction = parseScheduleFromText(rawText);
    navigate('/import/review', {
      state: {
        extraction,
        sourceImageDataUrl: null,
        fileName: 'pasted_schedule.txt',
        sourceType: 'text',
      },
    });
  };

  const handleTextFile = async (file: File | undefined) => {
    if (!file) return;
    if (file.size > MAX_TEXT_FILE_BYTES) {
      showToast('Text or CSV file is too large (maximum 5 MB).', 'error');
      return;
    }
    try {
      const text = await file.text();
      setRawText(text);
      showToast(`Loaded ${file.name}.`, 'info');
    } catch (err) {
      showToast(
        err instanceof Error ? err.message : 'Could not read the selected file.',
        'error',
      );
    }
  };

  return (
    <div className="max-w-4xl space-y-6">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <div className="flex flex-wrap items-center gap-2">
            <h1 className="text-2xl sm:text-3xl font-bold font-display">Add Schedule from Photo or Text</h1>
            <NeoBadge tone="teal">Private · On This Device</NeoBadge>
          </div>
          <p className="text-xs sm:text-sm text-[var(--text-muted)] mt-0.5">
            Upload a screenshot or photo of your study load, or paste your class list.
          </p>
        </div>

        <NeoTabs<ImportTab>
          value={tab}
          onChange={setTab}
          ariaLabel="Import mode"
          items={[
            { id: 'ocr', label: 'Scan a Photo', icon: <Camera className="h-4 w-4" aria-hidden="true" /> },
            { id: 'text', label: 'Paste or Upload Text', icon: <FileText className="h-4 w-4" aria-hidden="true" /> },
          ]}
        />
      </header>

      {tab === 'ocr' ? (
        <NeoCard padding="lg" className="space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <h2 className="font-display text-lg font-bold">Offline Schedule Image Scanner</h2>
              <p className="text-xs text-[var(--text-muted)]">
                Images stay strictly inside your browser; first scan downloads the English OCR language model once.
              </p>
            </div>
            <label className="neo-pressable neo-touch-target inline-flex items-center gap-2 rounded-xl border-2 border-[var(--outline)] bg-[var(--yellow)] px-4 py-2 font-display text-sm font-bold text-[#1E293B] neo-shadow-sm cursor-pointer focus-within:outline-3 focus-within:outline-[var(--coral)] focus-within:outline-offset-2">
              <Upload className="h-4 w-4" aria-hidden="true" />
              <span>{imageUrl ? 'Change Image' : 'Choose Image'}</span>
              <input
                type="file"
                accept="image/*"
                className="visually-hidden"
                onChange={(e) => handleImageFile(e.target.files?.[0])}
              />
            </label>
          </div>

          {imageUrl ? (
            <div className="space-y-4">
              <ImageCropper imageUrl={imageUrl} crop={crop} onChange={setCrop} />

              {scanning ? (
                <div className="rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-subtle)] p-4 space-y-2.5">
                  <div className="flex items-center justify-between text-xs font-bold">
                    <span>{scanStage}</span>
                    <span>{scanProgress}%</span>
                  </div>
                  <progress value={scanProgress} max={100} className="w-full h-3" />
                  <div className="flex justify-end">
                    <NeoButton size="sm" variant="danger" onClick={handleCancelScan}>
                      <X className="h-3.5 w-3.5" aria-hidden="true" /> Cancel Scan
                    </NeoButton>
                  </div>
                </div>
              ) : (
                <div className="flex justify-end">
                  <NeoButton variant="primary" onClick={handleRunOcr}>
                    <Sparkles className="h-4 w-4" aria-hidden="true" /> Read Schedule from Photo
                  </NeoButton>
                </div>
              )}
            </div>
          ) : (
            <div
              onDragOver={(e) => e.preventDefault()}
              onDrop={(e) => {
                e.preventDefault();
                handleImageFile(e.dataTransfer.files?.[0]);
              }}
              className="rounded-2xl border-2 border-dashed border-[var(--outline)] bg-[var(--bg-subtle)] p-10 text-center space-y-2"
            >
              <Camera className="h-9 w-9 mx-auto text-[var(--coral)]" aria-hidden="true" />
              <p className="font-display text-base font-bold">
                Drop a timetable or study-load image here
              </p>
              <p className="text-xs text-[var(--text-muted)]">
                Supports PNG, JPG, and WebP screenshots or photos.
              </p>
            </div>
          )}
        </NeoCard>
      ) : (
        <NeoCard padding="lg">
          <form onSubmit={handleParseText} className="space-y-4">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div>
                <h2 className="font-display text-lg font-bold">Paste Study Load Text or CSV</h2>
                <p className="text-xs text-[var(--text-muted)]">
                  Paste university portal rows or CSV columns (Title,Day,Start,End,Location,Instructor).
                </p>
              </div>
              <div className="flex flex-wrap gap-2">
                <NeoButton
                  size="sm"
                  variant="secondary"
                  onClick={() => setRawText(SAMPLE_STUDY_LOAD)}
                >
                  Load Sample Text
                </NeoButton>
                <label className="neo-pressable inline-flex items-center gap-1.5 rounded-xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] px-3 py-1.5 text-xs font-semibold cursor-pointer focus-within:outline-3 focus-within:outline-[var(--coral)] focus-within:outline-offset-2">
                  <Upload className="h-3.5 w-3.5" aria-hidden="true" />
                  <span>Upload .txt or .csv file</span>
                  <input
                    type="file"
                    accept=".csv,.txt,text/csv,text/plain"
                    className="visually-hidden"
                    onChange={(e) => {
                      void handleTextFile(e.target.files?.[0]);
                    }}
                  />
                </label>
              </div>
            </div>

            <div className="flex flex-col gap-1">
              <label htmlFor="paste-schedule-input" className="text-xs font-semibold">
                Schedule Text or CSV Content
              </label>
              <textarea
                id="paste-schedule-input"
                rows={8}
                required
                value={rawText}
                onChange={(e) => setRawText(e.target.value)}
                placeholder="CS 101 Data Structures MWF 08:00-09:30 Room 302 Prof. Santos"
                className="w-full rounded-2xl border-2 border-[var(--outline)] bg-[var(--bg-surface)] p-3.5 font-mono text-xs sm:text-sm"
              />
            </div>

            <div className="flex justify-end">
              <NeoButton type="submit" variant="primary">
                <Sparkles className="h-4 w-4" aria-hidden="true" /> Check My Classes
              </NeoButton>
            </div>
          </form>
        </NeoCard>
      )}

      <NeoCard padding="md" tone="yellow" className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <p className="font-display text-base font-bold">
            Need a repeating N-day shift pattern across months?
          </p>
          <p className="text-xs text-[#334155]">
            Use the Shift Pattern Builder for cycles like Off-Off-Day-Day-Swing-Swing-Night-Night with date ranges.
          </p>
        </div>
        <NeoLinkButton to="/schedule/patterns" variant="secondary" size="sm">
          <Repeat className="h-4 w-4" aria-hidden="true" /> Open Shift Builder
        </NeoLinkButton>
      </NeoCard>
    </div>
  );
}
