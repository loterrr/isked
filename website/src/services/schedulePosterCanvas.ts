import type { ScheduleEntry } from '../types/models';
import { argbIntToHex } from '../domain/colorUtils';
import { formatTimeRange } from '../domain/timeUtils';

const DAY_LABELS: Record<number, string> = {
  1: 'MON',
  2: 'TUE',
  3: 'WED',
  4: 'THU',
  5: 'FRI',
  6: 'SAT',
  7: 'SUN',
};

function drawRoundRect(
  ctx: CanvasRenderingContext2D,
  x: number,
  y: number,
  w: number,
  h: number,
  r: number,
) {
  ctx.beginPath();
  ctx.roundRect(x, y, w, h, r);
  ctx.closePath();
}

function wrapLines(ctx: CanvasRenderingContext2D, text: string, maxWidth: number): string[] {
  const words = text.split(/\s+/).filter(Boolean);
  if (words.length === 0) return [];
  const lines: string[] = [];
  let line = words[0];
  for (let i = 1; i < words.length; i++) {
    const candidate = `${line} ${words[i]}`;
    if (ctx.measureText(candidate).width <= maxWidth) {
      line = candidate;
    } else {
      lines.push(line);
      line = words[i];
    }
  }
  lines.push(line);
  return lines;
}

function drawPosterLogo(ctx: CanvasRenderingContext2D, x: number, y: number, size: number) {
  const s = size / 88;
  ctx.save();
  ctx.translate(x, y);

  ctx.fillStyle = '#FAF6EE';
  ctx.strokeStyle = '#1E293B';
  ctx.lineWidth = 4 * s;
  drawRoundRect(ctx, 4 * s, 13 * s, 80 * s, 71 * s, 16 * s);
  ctx.fill();
  ctx.stroke();

  ctx.fillStyle = '#FF5A36';
  drawRoundRect(ctx, 6 * s, 12 * s, 76 * s, 25 * s, 10 * s);
  ctx.fill();
  ctx.stroke();

  ctx.fillStyle = '#FFC800';
  drawRoundRect(ctx, 20 * s, 4 * s, 14 * s, 20 * s, 7 * s);
  ctx.fill();
  ctx.stroke();
  drawRoundRect(ctx, 54 * s, 4 * s, 14 * s, 20 * s, 7 * s);
  ctx.fill();
  ctx.stroke();

  const colors = ['#FF5A36', '#00C9A7', '#FFC800', '#5C88DA', '#F46090', '#A855F7'];
  for (let i = 0; i < 6; i++) {
    const row = Math.floor(i / 3);
    const col = i % 3;
    ctx.fillStyle = colors[i];
    drawRoundRect(ctx, (16 + col * 20) * s, (46 + row * 17) * s, 16 * s, 12 * s, 3.5 * s);
    ctx.fill();
    ctx.stroke();
  }
  ctx.restore();
}

export async function renderSchedulePosterPng(params: {
  entries: ScheduleEntry[];
  scheduleTitle: string;
  use24h: boolean;
}): Promise<{ dataUrl: string; blob: Blob; filename: string }> {
  const { entries, scheduleTitle, use24h } = params;
  const visibleEntries = entries.filter((e) => e.dayOfWeek >= 1 && e.dayOfWeek <= 7);
  const dayCount = visibleEntries.some((e) => e.dayOfWeek > 5) ? 7 : 5;
  const width = dayCount === 7 ? 1344 : 960;
  const pad = 28;
  const gap = 10;
  const colWidth = (width - pad * 2 - gap * (dayCount - 1)) / dayCount;

  // Measure dynamic column height using a scratch canvas.
  const measureCanvas = document.createElement('canvas');
  const mCtx = measureCanvas.getContext('2d');
  if (!mCtx) {
    throw new Error('Canvas 2D context unavailable.');
  }

  const perDay = Array.from({ length: dayCount }, (_, idx) => {
    const dayNum = idx + 1;
    return visibleEntries
      .filter((e) => e.dayOfWeek === dayNum)
      .sort((a, b) => a.startTime.localeCompare(b.startTime));
  });

  const colHeights = perDay.map((dayEvents) => {
    if (dayEvents.length === 0) return 96;
    let total = 0;
    for (const ev of dayEvents) {
      mCtx.font = '700 13px "Fredoka", sans-serif';
      const titleLines = wrapLines(mCtx, ev.title, colWidth - 20);
      let h = 36 + titleLines.length * 16 + 20;
      if (ev.location) h += 16;
      if (ev.instructor) h += 16;
      total += h + 10;
    }
    return total;
  });

  const headerHeight = 112;
  const dayPillHeight = 36;
  const footerHeight = 46;
  const height = pad + headerHeight + dayPillHeight + 16 + Math.max(...colHeights, 140) + footerHeight + pad;

  const scale = 2;
  const canvas = document.createElement('canvas');
  canvas.width = width * scale;
  canvas.height = height * scale;
  const ctx = canvas.getContext('2d')!;
  ctx.scale(scale, scale);

  // Canvas warm cream background & border.
  ctx.fillStyle = '#FAF6EE';
  ctx.fillRect(0, 0, width, height);
  ctx.strokeStyle = '#1E293B';
  ctx.lineWidth = 4;
  ctx.strokeRect(2, 2, width - 4, height - 4);

  // Header badge & title.
  ctx.fillStyle = '#FF5A36';
  drawRoundRect(ctx, pad, pad, 198, 24, 12);
  ctx.fill();
  ctx.lineWidth = 2;
  ctx.stroke();
  ctx.fillStyle = '#FFFFFF';
  ctx.font = '700 10.5px "Fredoka", sans-serif';
  ctx.fillText('CLASSES & SCHEDULE', pad + 14, pad + 16);

  ctx.fillStyle = '#475569';
  ctx.font = '600 12px "Fredoka", sans-serif';
  ctx.fillText('iSked Timetable', pad + 210, pad + 16);

  ctx.fillStyle = '#1E293B';
  ctx.font = '700 26px "Fredoka", sans-serif';
  ctx.fillText(scheduleTitle.trim() || 'Weekly Class Schedule', pad, pad + 56);

  ctx.fillStyle = '#475569';
  ctx.font = '600 13px "Plus Jakarta Sans", sans-serif';
  ctx.fillText(
    `${visibleEntries.length} classes · Monday – ${dayCount === 7 ? 'Sunday' : 'Friday'}`,
    pad,
    pad + 80,
  );

  drawPosterLogo(ctx, width - pad - 50, pad + 6, 50);

  // Divider line.
  const gridTop = pad + headerHeight;
  ctx.fillStyle = '#1E293B';
  ctx.fillRect(pad, gridTop - 16, width - pad * 2, 2.5);

  // Day columns.
  for (let i = 0; i < dayCount; i++) {
    const x = pad + i * (colWidth + gap);
    const dayNum = i + 1;
    const dayEvents = perDay[i];

    ctx.fillStyle = '#1E293B';
    drawRoundRect(ctx, x, gridTop, colWidth, 28, 8);
    ctx.fill();
    ctx.fillStyle = '#FFFFFF';
    ctx.font = '700 12px "Fredoka", sans-serif';
    ctx.textAlign = 'center';
    ctx.fillText(DAY_LABELS[dayNum], x + colWidth / 2, gridTop + 18);
    ctx.textAlign = 'left';

    let y = gridTop + dayPillHeight;
    if (dayEvents.length === 0) {
      ctx.fillStyle = 'rgba(0,0,0,0.03)';
      ctx.strokeStyle = 'rgba(30,41,59,0.2)';
      ctx.lineWidth = 1.5;
      drawRoundRect(ctx, x, y, colWidth, 72, 10);
      ctx.fill();
      ctx.stroke();
      ctx.fillStyle = '#64748B';
      ctx.font = '500 11px "Plus Jakarta Sans", sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText('Free Day', x + colWidth / 2, y + 40);
      ctx.textAlign = 'left';
      continue;
    }

    for (const ev of dayEvents) {
      ctx.font = '700 13px "Fredoka", sans-serif';
      const titleLines = wrapLines(ctx, ev.title, colWidth - 20);
      let cardH = 36 + titleLines.length * 16 + 20;
      if (ev.location) cardH += 16;
      if (ev.instructor) cardH += 16;

      // Hard offset shadow.
      ctx.fillStyle = '#1E293B';
      drawRoundRect(ctx, x + 2.5, y + 2.5, colWidth, cardH, 10);
      ctx.fill();

      ctx.fillStyle = '#FFFFFF';
      ctx.strokeStyle = '#1E293B';
      ctx.lineWidth = 2;
      drawRoundRect(ctx, x, y, colWidth, cardH, 10);
      ctx.fill();
      ctx.stroke();

      const accent = argbIntToHex(ev.color);
      ctx.fillStyle = accent;
      ctx.beginPath();
      ctx.arc(x + 14, y + 15, 4.5, 0, Math.PI * 2);
      ctx.fill();
      ctx.lineWidth = 1;
      ctx.stroke();

      ctx.font = '700 9.5px "Fredoka", sans-serif';
      ctx.fillStyle = '#1E293B';
      ctx.fillText(ev.category.toUpperCase(), x + 24, y + 18);

      ctx.font = '700 13px "Fredoka", sans-serif';
      ctx.fillStyle = '#1E293B';
      let ty = y + 36;
      for (const line of titleLines) {
        ctx.fillText(line, x + 10, ty);
        ty += 16;
      }

      ctx.font = '600 10.5px "Plus Jakarta Sans", sans-serif';
      ctx.fillStyle = '#334155';
      ctx.fillText(formatTimeRange(ev.startTime, ev.endTime, use24h), x + 10, ty + 2);
      ty += 16;

      if (ev.location) {
        ctx.fillStyle = '#475569';
        ctx.fillText(ev.location.slice(0, 26), x + 10, ty + 2);
        ty += 16;
      }
      if (ev.instructor) {
        ctx.fillStyle = '#475569';
        ctx.fillText(ev.instructor.slice(0, 26), x + 10, ty + 2);
      }

      y += cardH + 10;
    }
  }

  // Footer watermark.
  const footerY = height - pad - 14;
  ctx.fillStyle = '#1E293B';
  ctx.fillRect(pad, footerY - 18, width - pad * 2, 2);
  ctx.fillStyle = '#475569';
  ctx.font = '600 11px "Fredoka", sans-serif';
  ctx.fillText('✦ iSked Weekly Timetable', pad, footerY);
  ctx.textAlign = 'right';
  ctx.fillText('iSked', width - pad, footerY);
  ctx.textAlign = 'left';

  const dataUrl = canvas.toDataURL('image/png');
  const blob = await new Promise<Blob>((resolve, reject) => {
    canvas.toBlob((b) => (b ? resolve(b) : reject(new Error('Could not export PNG.'))), 'image/png');
  });

  const safeTitle =
    scheduleTitle
      .trim()
      .toLowerCase()
      .replace(/[^\w\s-]/g, '')
      .replace(/\s+/g, '_')
      .slice(0, 60) || 'schedule';

  return {
    dataUrl,
    blob,
    filename: `${safeTitle}_isked_${Date.now()}.png`,
  };
}
