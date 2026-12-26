import { makeRectFromLTRB, type OcrBlock, type OcrLine, type OcrResult } from './types';

function rgbToArgb(r: number, g: number, b: number): number {
  return ((0xff << 24) | ((r & 0xff) << 16) | ((g & 0xff) << 8) | (b & 0xff)) >>> 0;
}

function sampleDominantBlockColor(
  ctx: CanvasRenderingContext2D,
  width: number,
  height: number,
  line: OcrLine,
): number | null {
  const box = line.boundingBox;
  if (!box || box.width <= 0 || box.height <= 0) return null;
  const cx = Math.max(0, Math.min(width - 1, Math.round(box.left + box.width * 0.1)));
  const cy = Math.max(0, Math.min(height - 1, Math.round(box.top - Math.min(6, box.height * 0.25))));
  const pixel = ctx.getImageData(cx, cy, 1, 1).data;
  const [r, g, b, a] = pixel;
  if (a < 200) return null;
  // Ignore near-white paper backgrounds so only distinct colored cards carry color hints.
  if (r > 238 && g > 238 && b > 238) return null;
  return rgbToArgb(r, g, b);
}

async function prepareContrastImage(
  source: Blob | File,
): Promise<{ canvas: HTMLCanvasElement; blob: Blob }> {
  const url = URL.createObjectURL(source);
  try {
    const img = await new Promise<HTMLImageElement>((resolve, reject) => {
      const el = new Image();
      el.onload = () => resolve(el);
      el.onerror = () => reject(new Error('Could not decode selected image.'));
      el.src = url;
    });

    const scale = Math.min(2, 2400 / Math.max(img.naturalWidth, img.naturalHeight, 1));
    const width = Math.max(1, Math.round(img.naturalWidth * scale));
    const height = Math.max(1, Math.round(img.naturalHeight * scale));

    const canvas = document.createElement('canvas');
    canvas.width = width;
    canvas.height = height;
    const ctx = canvas.getContext('2d');
    if (!ctx) throw new Error('Canvas 2D context unavailable.');
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, width, height);
    ctx.drawImage(img, 0, 0, width, height);

    const enhancedCanvas = document.createElement('canvas');
    enhancedCanvas.width = width;
    enhancedCanvas.height = height;
    const eCtx = enhancedCanvas.getContext('2d')!;
    eCtx.filter = 'grayscale(1) contrast(1.35)';
    eCtx.drawImage(canvas, 0, 0);

    const blob = await new Promise<Blob>((resolve, reject) => {
      enhancedCanvas.toBlob(
        (b) => (b ? resolve(b) : reject(new Error('Could not encode preprocessed image.'))),
        'image/png',
      );
    });

    return { canvas, blob };
  } finally {
    URL.revokeObjectURL(url);
  }
}

export async function recognizeScheduleImage(
  imageSource: Blob | File,
  onProgress?: (stage: string, pct: number) => void,
  signal?: AbortSignal,
): Promise<OcrResult> {
  onProgress?.('Preparing image', 10);
  if (signal?.aborted) throw new Error('Scan cancelled.');

  const { canvas, blob } = await prepareContrastImage(imageSource);
  if (signal?.aborted) throw new Error('Scan cancelled.');

  onProgress?.('Loading offline OCR worker', 25);
  const { createWorker } = await import('tesseract.js');
  let worker: Awaited<ReturnType<typeof createWorker>>;
  try {
    worker = await createWorker('eng', undefined, {
      workerPath: '/ocr/worker.min.js',
      corePath: '/ocr',
      logger: (msg) => {
        if (msg.status === 'recognizing text' && typeof msg.progress === 'number') {
          onProgress?.('Recognizing schedule text', Math.round(35 + msg.progress * 55));
        }
      },
    });
  } catch (err) {
    if (signal?.aborted) throw new Error('Scan cancelled.');
    const detail = err instanceof Error ? err.message : String(err);
    const offlineOrNetwork =
      (typeof navigator !== 'undefined' && navigator.onLine === false) ||
      /fetch|network|load|traineddata|offline|net::|failed/i.test(detail);
    if (offlineOrNetwork) {
      throw new Error(
        'Could not load the English OCR language model (eng.traineddata.gz). Connect to the internet once for your first scan—it caches automatically for offline use afterward.',
      );
    }
    throw err;
  }

  try {
    if (signal?.aborted) throw new Error('Scan cancelled.');
    const result = await worker.recognize(blob, {}, { blocks: true });
    onProgress?.('Extracting layout & blocks', 94);

    const colorCtx = canvas.getContext('2d');
    const blocks: OcrBlock[] = [];
    const dataBlocks = result.data.blocks ?? [];

    for (const block of dataBlocks) {
      const lines: OcrLine[] = [];
      for (const para of block.paragraphs) {
        for (const line of para.lines) {
          const lineBox = makeRectFromLTRB(
            line.bbox.x0,
            line.bbox.y0,
            line.bbox.x1,
            line.bbox.y1,
          );
          const ocrLine: OcrLine = {
            text: line.text.trim(),
            boundingBox: lineBox,
            elements: line.words.map((w) => ({
              text: w.text,
              boundingBox: makeRectFromLTRB(w.bbox.x0, w.bbox.y0, w.bbox.x1, w.bbox.y1),
            })),
          };
          if (colorCtx) {
            ocrLine.sourceColor = sampleDominantBlockColor(
              colorCtx,
              canvas.width,
              canvas.height,
              ocrLine,
            );
          }
          if (ocrLine.text) lines.push(ocrLine);
        }
      }
      if (lines.length > 0) {
        blocks.push({
          text: block.text,
          boundingBox: makeRectFromLTRB(
            block.bbox.x0,
            block.bbox.y0,
            block.bbox.x1,
            block.bbox.y1,
          ),
          lines,
        });
      }
    }

    const fullText = result.data.text ?? '';
    return {
      fullText,
      blocks,
      isSuccess: fullText.trim().length > 0,
      error: fullText.trim().length === 0 ? 'No text found in the image' : null,
      warnings: [],
    };
  } finally {
    await worker.terminate();
  }
}
