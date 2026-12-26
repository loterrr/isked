import type { ShiftPatternSchedule } from '../types/models';
import {
  type MonthGrid,
  type ShiftWeekSlice,
  formatFixedWeekdayRulesLabel,
  formatReadableDateRange,
  generateMonthGrids,
  generateWeekSlices,
} from '../domain/shiftPatternEngine';
import { formatTimeRange } from '../domain/timeUtils';

export type ShiftExportMode = 'single' | 'monthly' | 'weekly' | 'three-months';

export interface ShiftExportPageMeta {
  index: number;
  label: string;
  filenameSuffix: string;
}

const MONTH_SHORT_UPPER = [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAY',
  'JUN',
  'JUL',
  'AUG',
  'SEP',
  'OCT',
  'NOV',
  'DEC',
] as const;

export function getShiftExportPages(
  schedule: ShiftPatternSchedule,
  mode: ShiftExportMode,
): ShiftExportPageMeta[] {
  if (mode === 'single') {
    return [
      {
        index: 0,
        label: 'All Months (Combined Sheet)',
        filenameSuffix: `${schedule.startDate}_to_${schedule.endDate}`,
      },
    ];
  }

  if (mode === 'monthly') {
    const grids = generateMonthGrids(schedule);
    return grids.map((g, idx) => ({
      index: idx,
      label: g.label,
      filenameSuffix: `${g.year}-${String(g.monthIndex + 1).padStart(2, '0')}_${g.label
        .split(' ')[0]
        .toLowerCase()}`,
    }));
  }

  if (mode === 'weekly') {
    const weeks = generateWeekSlices(schedule);
    return weeks.map((w, idx) => ({
      index: idx,
      label: w.label,
      filenameSuffix: `week_${String(idx + 1).padStart(2, '0')}_${w.startDate}`,
    }));
  }

  // 'three-months'
  const grids = generateMonthGrids(schedule);
  const pages: ShiftExportPageMeta[] = [];
  for (let i = 0; i < grids.length; i += 3) {
    const first = grids[i];
    const last = grids[Math.min(i + 2, grids.length - 1)];
    const pageNum = pages.length + 1;
    pages.push({
      index: pages.length,
      label: `Page ${pageNum} · ${first.label}${last !== first ? ` – ${last.label}` : ''}`,
      filenameSuffix: `page_${pageNum}`,
    });
  }
  return pages;
}

function drawPosterTopBand(
  ctx: CanvasRenderingContext2D,
  params: {
    schedule: ShiftPatternSchedule;
    use24h: boolean;
    width: number;
    pad: number;
    topBandH: number;
    gap: number;
    dateRangeText: string;
    subtitleBadgeText: string;
  },
) {
  const { schedule, use24h, width, pad, topBandH, gap, dateRangeText, subtitleBadgeText } =
    params;
  const titleW = 390;
  const legendW = 430;
  const patternW = width - pad * 2 - titleW - legendW - gap * 2;

  // 1. Title Card
  ctx.fillStyle = '#131F33';
  ctx.beginPath();
  ctx.roundRect(pad, pad, titleW, topBandH, 12);
  ctx.fill();
  ctx.strokeStyle = '#1E293B';
  ctx.lineWidth = 2.5;
  ctx.stroke();

  ctx.fillStyle = '#FAF6EE';
  ctx.font = '700 28px "Fredoka", sans-serif';
  ctx.fillText(schedule.title.toUpperCase().slice(0, 22), pad + 20, pad + 48, titleW - 40);

  ctx.fillStyle = '#E2E8F0';
  ctx.font = '600 14.5px "Plus Jakarta Sans", sans-serif';
  ctx.fillText(dateRangeText, pad + 20, pad + 80, titleW - 40);

  ctx.fillStyle = '#FFC800';
  ctx.font = '700 12px "Fredoka", sans-serif';
  ctx.fillText(subtitleBadgeText, pad + 20, pad + 108, titleW - 40);

  // 2. Legend Card
  const lx = pad + titleW + gap;
  ctx.fillStyle = '#FFFDF9';
  ctx.beginPath();
  ctx.roundRect(lx, pad, legendW, topBandH, 12);
  ctx.fill();
  ctx.stroke();

  ctx.fillStyle = '#131F33';
  ctx.beginPath();
  ctx.roundRect(lx, pad, legendW, 26, [12, 12, 0, 0]);
  ctx.fill();
  ctx.fillStyle = '#FFFFFF';
  ctx.font = '700 12px "Fredoka", sans-serif';
  ctx.textAlign = 'center';
  ctx.fillText('LEGEND', lx + legendW / 2, pad + 17);
  ctx.textAlign = 'left';

  const visibleLegend = schedule.legend.slice(0, 4);
  const rowH = (topBandH - 26) / Math.max(1, visibleLegend.length);
  visibleLegend.forEach((item, idx) => {
    const ry = pad + 26 + idx * rowH;
    ctx.fillStyle = item.color;
    ctx.fillRect(lx + 1, ry, legendW - 2, rowH - 1);
    ctx.strokeStyle = '#1E293B';
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(lx, ry);
    ctx.lineTo(lx + legendW, ry);
    ctx.stroke();

    ctx.fillStyle = '#1E293B';
    ctx.font = '700 13px "Fredoka", sans-serif';
    ctx.fillText(item.code, lx + 16, ry + rowH * 0.66);
    ctx.font = '700 12px "Plus Jakarta Sans", sans-serif';
    ctx.fillText(item.label.toUpperCase(), lx + 74, ry + rowH * 0.66);
    ctx.font = '600 12px "Plus Jakarta Sans", sans-serif';
    ctx.textAlign = 'right';
    ctx.fillText(
      item.isOff ? 'OFF' : formatTimeRange(item.startTime, item.endTime, use24h),
      lx + legendW - 14,
      ry + rowH * 0.66,
    );
    ctx.textAlign = 'left';
  });

  // 3. Pattern Strip Card
  const px = lx + legendW + gap;
  ctx.fillStyle = '#FFFDF9';
  ctx.beginPath();
  ctx.roundRect(px, pad, patternW, topBandH, 12);
  ctx.fill();
  ctx.strokeStyle = '#1E293B';
  ctx.lineWidth = 2.5;
  ctx.stroke();

  ctx.fillStyle = '#131F33';
  ctx.beginPath();
  ctx.roundRect(px, pad, patternW, 26, [12, 12, 0, 0]);
  ctx.fill();
  ctx.fillStyle = '#FFFFFF';
  ctx.font = '700 12px "Fredoka", sans-serif';
  ctx.textAlign = 'center';
  ctx.fillText(`SHIFT PATTERN (${schedule.pattern.length} DAYS)`, px + patternW / 2, pad + 17);
  ctx.textAlign = 'left';

  const legendMap = new Map(schedule.legend.map((l) => [l.code, l]));
  const maxShow = Math.min(schedule.pattern.length, 12);
  const availW = patternW - 24;
  const stepW = availW / Math.max(1, maxShow);
  const boxSize = Math.min(34, stepW * 0.68);
  const boxY = pad + 48;

  for (let i = 0; i < maxShow; i++) {
    const code = schedule.pattern[i];
    const def = legendMap.get(code);
    const bx = px + 12 + i * stepW + (stepW - boxSize) / 2;

    ctx.fillStyle = def?.color ?? '#E2E8F0';
    ctx.strokeStyle = '#1E293B';
    ctx.lineWidth = 1.5;
    ctx.beginPath();
    ctx.roundRect(bx, boxY, boxSize, boxSize, 6);
    ctx.fill();
    ctx.stroke();

    ctx.fillStyle = '#1E293B';
    ctx.font = '700 14px "Fredoka", sans-serif';
    ctx.textAlign = 'center';
    ctx.fillText(code, bx + boxSize / 2, boxY + boxSize * 0.66);

    ctx.font = '600 9.5px "Plus Jakarta Sans", sans-serif';
    ctx.fillStyle = '#475569';
    ctx.fillText((def?.label ?? '').slice(0, 6), bx + boxSize / 2, boxY + boxSize + 15);

    if (i < maxShow - 1) {
      ctx.fillStyle = '#1E293B';
      ctx.font = '700 12px "Plus Jakarta Sans", sans-serif';
      ctx.fillText('→', bx + boxSize + (stepW - boxSize) / 2, boxY + boxSize * 0.6);
    }
  }
  ctx.textAlign = 'left';
}

function drawMonthCard(
  ctx: CanvasRenderingContext2D,
  params: {
    grid: MonthGrid;
    gx: number;
    gy: number;
    cardW: number;
    cardH: number;
    cardHeaderH: number;
    weekdayHeaderH: number;
    cellH: number;
    detailed: boolean;
    use24h: boolean;
    weekdays: string[];
  },
) {
  const {
    grid,
    gx,
    gy,
    cardW,
    cardH,
    cardHeaderH,
    weekdayHeaderH,
    cellH,
    detailed,
    use24h,
    weekdays,
  } = params;

  ctx.fillStyle = '#FFFFFF';
  ctx.strokeStyle = '#1E293B';
  ctx.lineWidth = 2.5;
  ctx.beginPath();
  ctx.roundRect(gx, gy, cardW, cardH, 12);
  ctx.fill();
  ctx.stroke();

  ctx.fillStyle = '#131F33';
  ctx.beginPath();
  ctx.roundRect(gx, gy, cardW, cardHeaderH, [12, 12, 0, 0]);
  ctx.fill();
  ctx.fillStyle = '#FFFFFF';
  ctx.font = detailed ? '700 17px "Fredoka", sans-serif' : '700 15px "Fredoka", sans-serif';
  ctx.textAlign = 'center';
  ctx.fillText(grid.label, gx + cardW / 2, gy + (detailed ? 24 : 22));

  const cellW = cardW / 7;
  const wy = gy + cardHeaderH;
  ctx.fillStyle = '#F1F5F9';
  ctx.fillRect(gx + 1, wy, cardW - 2, weekdayHeaderH);
  ctx.fillStyle = '#334155';
  ctx.font = detailed ? '700 13px "Plus Jakarta Sans", sans-serif' : '700 11px "Plus Jakarta Sans", sans-serif';
  weekdays.forEach((wd, wIdx) => {
    ctx.fillText(wd, gx + wIdx * cellW + cellW / 2, wy + (detailed ? 20 : 17));
  });

  grid.weeks.forEach((week, wIdx) => {
    week.forEach((cell, dIdx) => {
      const cx = gx + dIdx * cellW;
      const cy = wy + weekdayHeaderH + wIdx * cellH;
      const bg = cell.inCurrentMonth && cell.resolved ? cell.resolved.shift.color : '#FFFFFF';

      ctx.fillStyle = bg;
      ctx.fillRect(cx, cy, cellW, cellH);
      ctx.strokeStyle = '#CBD5E1';
      ctx.lineWidth = 0.8;
      ctx.strokeRect(cx, cy, cellW, cellH);

      ctx.textAlign = 'left';
      ctx.font = cell.inCurrentMonth
        ? `600 ${detailed ? 13 : 11}px "Plus Jakarta Sans", sans-serif`
        : `400 ${detailed ? 13 : 11}px "Plus Jakarta Sans", sans-serif`;
      ctx.fillStyle = cell.inCurrentMonth ? '#1E293B' : '#94A3B8';
      ctx.fillText(String(cell.dayOfMonth), cx + 6, cy + (detailed ? 18 : 14));

      if (cell.inCurrentMonth && cell.resolved) {
        const res = cell.resolved;
        ctx.textAlign = 'center';
        ctx.fillStyle = '#1E293B';
        if (detailed) {
          ctx.font = '700 22px "Fredoka", sans-serif';
          ctx.fillText(res.shift.code, cx + cellW / 2, cy + 44);
          ctx.font = '700 11px "Plus Jakarta Sans", sans-serif';
          ctx.fillText(res.shift.label.toUpperCase(), cx + cellW / 2, cy + 60, cellW - 12);
          ctx.font = '600 10.5px "Plus Jakarta Sans", sans-serif';
          ctx.fillStyle = '#334155';
          ctx.fillText(
            res.shift.isOff ? 'OFF' : formatTimeRange(res.shift.startTime, res.shift.endTime, use24h),
            cx + cellW / 2,
            cy + 75,
            cellW - 12,
          );
        } else {
          ctx.font = '700 14px "Fredoka", sans-serif';
          ctx.fillText(res.shift.code, cx + cellW / 2, cy + 33);
        }

        if (res.isOverride) {
          ctx.fillStyle = '#FF5A36';
          ctx.beginPath();
          ctx.arc(cx + cellW - 8, cy + 9, detailed ? 4 : 3, 0, Math.PI * 2);
          ctx.fill();
        }
      }
    });
  });
  ctx.textAlign = 'left';
}

function drawWeeklyCard(
  ctx: CanvasRenderingContext2D,
  params: {
    week: ShiftWeekSlice;
    gx: number;
    gy: number;
    cardW: number;
    cardH: number;
    cardHeaderH: number;
    weekdayHeaderH: number;
    use24h: boolean;
    weekdays: string[];
  },
) {
  const { week, gx, gy, cardW, cardH, cardHeaderH, weekdayHeaderH, use24h, weekdays } = params;

  ctx.fillStyle = '#FFFFFF';
  ctx.strokeStyle = '#1E293B';
  ctx.lineWidth = 2.5;
  ctx.beginPath();
  ctx.roundRect(gx, gy, cardW, cardH, 12);
  ctx.fill();
  ctx.stroke();

  ctx.fillStyle = '#131F33';
  ctx.beginPath();
  ctx.roundRect(gx, gy, cardW, cardHeaderH, [12, 12, 0, 0]);
  ctx.fill();
  ctx.fillStyle = '#FFFFFF';
  ctx.font = '700 17px "Fredoka", sans-serif';
  ctx.textAlign = 'center';
  ctx.fillText(week.label.toUpperCase(), gx + cardW / 2, gy + 24);

  const cellW = cardW / 7;
  const wy = gy + cardHeaderH;
  ctx.fillStyle = '#F1F5F9';
  ctx.fillRect(gx + 1, wy, cardW - 2, weekdayHeaderH);
  ctx.fillStyle = '#334155';
  ctx.font = '700 13px "Plus Jakarta Sans", sans-serif';
  weekdays.forEach((wd, wIdx) => {
    ctx.fillText(wd, gx + wIdx * cellW + cellW / 2, wy + 20);
  });

  const bodyY = wy + weekdayHeaderH;
  const bodyH = cardH - cardHeaderH - weekdayHeaderH;

  week.days.forEach((cell, dIdx) => {
    const cx = gx + dIdx * cellW;
    const inRange = cell.inScheduleRange && cell.resolved !== null;
    ctx.fillStyle = inRange ? cell.resolved!.shift.color : '#F8FAFC';
    ctx.fillRect(cx, bodyY, cellW, bodyH);
    ctx.strokeStyle = '#CBD5E1';
    ctx.lineWidth = 1;
    ctx.strokeRect(cx, bodyY, cellW, bodyH);

    const [, mStr, dStr] = cell.date.split('-');
    const shortDate = `${MONTH_SHORT_UPPER[Number.parseInt(mStr, 10) - 1]} ${Number.parseInt(dStr, 10)}`;

    ctx.textAlign = 'left';
    ctx.font = '700 13px "Plus Jakarta Sans", sans-serif';
    ctx.fillStyle = inRange ? '#1E293B' : '#94A3B8';
    ctx.fillText(shortDate, cx + 10, bodyY + 24);

    if (inRange && cell.resolved) {
      const res = cell.resolved;
      ctx.textAlign = 'center';
      ctx.fillStyle = '#1E293B';
      ctx.font = '700 42px "Fredoka", sans-serif';
      ctx.fillText(res.shift.code, cx + cellW / 2, bodyY + 102);

      ctx.font = '700 15px "Plus Jakarta Sans", sans-serif';
      ctx.fillText(res.shift.label.toUpperCase(), cx + cellW / 2, bodyY + 132, cellW - 16);

      ctx.font = '600 12.5px "Plus Jakarta Sans", sans-serif';
      ctx.fillStyle = '#334155';
      ctx.fillText(
        res.shift.isOff ? 'Day Off' : formatTimeRange(res.shift.startTime, res.shift.endTime, use24h),
        cx + cellW / 2,
        bodyY + 158,
        cellW - 16,
      );

      if (res.isOverride || res.isFixedWeeklyOff) {
        ctx.font = '700 11px "Fredoka", sans-serif';
        ctx.fillStyle = res.isOverride ? '#FF5A36' : '#475569';
        ctx.fillText(
          res.isOverride ? 'OVERRIDE' : 'WEEKLY OFF',
          cx + cellW / 2,
          bodyY + 184,
          cellW - 16,
        );
      }
    } else {
      ctx.textAlign = 'center';
      ctx.font = '600 12px "Plus Jakarta Sans", sans-serif';
      ctx.fillStyle = '#94A3B8';
      ctx.fillText('Outside range', cx + cellW / 2, bodyY + bodyH / 2);
    }
  });
  ctx.textAlign = 'left';
}

export async function renderShiftPosterPage(params: {
  schedule: ShiftPatternSchedule;
  use24h: boolean;
  mode: ShiftExportMode;
  pageIndex?: number;
}): Promise<{ dataUrl: string; blob: Blob; filename: string }> {
  const { schedule, use24h, mode } = params;
  const pages = getShiftExportPages(schedule, mode);
  const safePageIndex = Math.max(0, Math.min(pages.length - 1, params.pageIndex ?? 0));
  const pageMeta = pages[safePageIndex] ?? {
    index: 0,
    label: 'Sheet',
    filenameSuffix: `${schedule.startDate}_to_${schedule.endDate}`,
  };

  const weekdayRuleLabel = formatFixedWeekdayRulesLabel(schedule);
  const offSuffix = weekdayRuleLabel ? ` · ${weekdayRuleLabel.toUpperCase()}` : '';
  const weekdays = schedule.weekStartsSunday
    ? ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
    : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  const width = 1440;
  const pad = 28;
  const topBandH = 128;
  const gap = 18;
  const gridStartY = pad + topBandH + 22;
  const footerPad = 36;

  let bodyHeight = 200;
  let dateRangeText = formatReadableDateRange(schedule.startDate, schedule.endDate);
  let subtitleBadgeText = `${schedule.pattern.length}-DAY CYCLE${offSuffix}`;

  const allGrids = mode === 'weekly' ? [] : generateMonthGrids(schedule);
  const allWeeks = mode === 'weekly' ? generateWeekSlices(schedule) : [];

  if (mode === 'weekly') {
    const week = allWeeks[safePageIndex];
    const cardH = 300;
    bodyHeight = cardH;
    if (week) {
      dateRangeText = formatReadableDateRange(week.startDate, week.endDate);
      subtitleBadgeText = `WEEK ${safePageIndex + 1} OF ${allWeeks.length} · ${schedule.pattern.length}-DAY CYCLE${offSuffix}`;
    }
  } else if (mode === 'monthly') {
    const grid = allGrids[safePageIndex];
    const cellH = 84;
    const cardHeaderH = 38;
    const weekdayHeaderH = 30;
    const weeksCount = grid ? grid.weeks.length : 5;
    bodyHeight = cardHeaderH + weekdayHeaderH + weeksCount * cellH + 8;
    subtitleBadgeText = `MONTH ${safePageIndex + 1} OF ${allGrids.length} · ${schedule.pattern.length}-DAY CYCLE${offSuffix}`;
  } else {
    const subset =
      mode === 'three-months'
        ? allGrids.slice(safePageIndex * 3, safePageIndex * 3 + 3)
        : allGrids;
    const cols = subset.length >= 3 ? 3 : Math.max(1, subset.length);
    const rows = Math.max(1, Math.ceil(subset.length / cols));
    const maxWeeks = Math.max(5, ...subset.map((g) => g.weeks.length));
    const cellH = 44;
    const cardHeaderH = 34;
    const weekdayHeaderH = 26;
    const cardH = cardHeaderH + weekdayHeaderH + maxWeeks * cellH + 8;
    bodyHeight = rows * cardH + (rows - 1) * gap;
    subtitleBadgeText =
      mode === 'three-months'
        ? `${schedule.pattern.length}-DAY CYCLE · PAGE ${safePageIndex + 1}/${Math.max(1, pages.length)}${offSuffix}`
        : `${schedule.pattern.length}-DAY CYCLE · ${allGrids.length} MONTHS${offSuffix}`;
  }

  const height = gridStartY + bodyHeight + footerPad + pad;
  const scale = 2;
  const canvas = document.createElement('canvas');
  canvas.width = width * scale;
  canvas.height = height * scale;
  const ctx = canvas.getContext('2d');
  if (!ctx) {
    throw new Error('Canvas 2D context unavailable.');
  }
  ctx.scale(scale, scale);

  // Cream background & border frame.
  ctx.fillStyle = '#FAF6EE';
  ctx.fillRect(0, 0, width, height);
  ctx.strokeStyle = '#1E293B';
  ctx.lineWidth = 4;
  ctx.strokeRect(2, 2, width - 4, height - 4);

  drawPosterTopBand(ctx, {
    schedule,
    use24h,
    width,
    pad,
    topBandH,
    gap,
    dateRangeText,
    subtitleBadgeText,
  });

  if (mode === 'weekly') {
    const week = allWeeks[safePageIndex];
    if (week) {
      drawWeeklyCard(ctx, {
        week,
        gx: pad,
        gy: gridStartY,
        cardW: width - pad * 2,
        cardH: 300,
        cardHeaderH: 38,
        weekdayHeaderH: 30,
        use24h,
        weekdays,
      });
    }
  } else if (mode === 'monthly') {
    const grid = allGrids[safePageIndex];
    if (grid) {
      drawMonthCard(ctx, {
        grid,
        gx: pad,
        gy: gridStartY,
        cardW: width - pad * 2,
        cardH: bodyHeight,
        cardHeaderH: 38,
        weekdayHeaderH: 30,
        cellH: 84,
        detailed: true,
        use24h,
        weekdays,
      });
    }
  } else {
    const subset =
      mode === 'three-months'
        ? allGrids.slice(safePageIndex * 3, safePageIndex * 3 + 3)
        : allGrids;
    const cols = subset.length >= 3 ? 3 : Math.max(1, subset.length);
    const cardW = (width - pad * 2 - gap * (cols - 1)) / cols;
    const maxWeeks = Math.max(5, ...subset.map((g) => g.weeks.length));
    const cardHeaderH = 34;
    const weekdayHeaderH = 26;
    const cardH = cardHeaderH + weekdayHeaderH + maxWeeks * 44 + 8;

    subset.forEach((grid, gIdx) => {
      const col = gIdx % cols;
      const row = Math.floor(gIdx / cols);
      drawMonthCard(ctx, {
        grid,
        gx: pad + col * (cardW + gap),
        gy: gridStartY + row * (cardH + gap),
        cardW,
        cardH,
        cardHeaderH,
        weekdayHeaderH,
        cellH: 44,
        detailed: false,
        use24h,
        weekdays,
      });
    });
  }

  // Footer.
  ctx.fillStyle = '#475569';
  ctx.font = '600 11.5px "Fredoka", sans-serif';
  ctx.fillText('✦ iSked Rotating Shift Planner', pad, height - pad + 4);

  const dataUrl = canvas.toDataURL('image/png');
  const blob = await new Promise<Blob>((resolve, reject) => {
    canvas.toBlob((b) => (b ? resolve(b) : reject(new Error('Could not export PNG.'))), 'image/png');
  });

  const safe =
    schedule.title
      .trim()
      .toLowerCase()
      .replace(/[^\w\s-]/g, '')
      .replace(/\s+/g, '_')
      .slice(0, 50) || 'shift_schedule';

  return {
    dataUrl,
    blob,
    filename: `${safe}_${pageMeta.filenameSuffix}.png`,
  };
}

export async function renderShiftPosterPng(params: {
  schedule: ShiftPatternSchedule;
  use24h: boolean;
}): Promise<{ dataUrl: string; blob: Blob; filename: string }> {
  return renderShiftPosterPage({ ...params, mode: 'single', pageIndex: 0 });
}
