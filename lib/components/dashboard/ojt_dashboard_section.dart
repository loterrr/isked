import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:isked/core/theme/app_colors.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/ojt_engine.dart';
import 'package:isked/domain/engine/shift_pattern_engine.dart';
import 'package:isked/domain/engine/time_utils.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'package:isked/providers/schedule_providers.dart';

/// Option 3 Pure OJT Dashboard (Circular Hours Ring, Today's Punch Card, 7-day Duty Strip).
class OjtDashboardSection extends ConsumerWidget {
  final Schedule schedule;
  final List<ScheduleEntry> entries;
  final List<AttendanceLog> attendanceLogs;
  final ShiftPatternModel? shiftPattern;

  const OjtDashboardSection({
    super.key,
    required this.schedule,
    required this.entries,
    required this.attendanceLogs,
    required this.shiftPattern,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final todayYmd = ShiftPatternEngine.formatYmd(now);
    final use24h = ref.watch(use24hProvider);
    final weekStartsMonday =
        ref.watch(preferencesProvider).valueOrNull?.weekStartsMonday ?? true;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textDark : AppColors.text;
    final mutedColor = isDark ? AppColors.textMutedDark : AppColors.textMuted;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surface;
    final outlineColor = isDark ? AppColors.borderDark : AppColors.border;

    final progress = OjtEngine.computeOjtProgress(
      schedule: schedule,
      entries: entries,
      attendanceLogs: attendanceLogs,
      shiftPattern: shiftPattern,
      today: now,
    );

    final mode = OjtEngine.dutyMode(schedule);
    final breakMins = math.max(0, schedule.ojtBreakMinutes ?? 0);
    final todayFixed = entries.where((e) => e.dayOfWeek == now.weekday).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final todayRotating = mode == 'rotating' && shiftPattern != null
        ? ShiftPatternEngine.resolveShiftForDate(shiftPattern!, todayYmd)
        : null;

    final fixedStatusMap = <String, String>{
      for (final log in attendanceLogs) '${log.entryId}|${log.date}': log.status,
    };

    // Build 7-day duty strip for current week.
    final deltaToStart = weekStartsMonday ? (now.weekday - 1) : (now.weekday % 7);
    final weekStartDt = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: deltaToStart));
    final weekDays = List.generate(
      7,
      (i) => weekStartDt.add(Duration(days: i)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Circular OJT Hours Ring Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.tealMint.withValues(alpha: isDark ? 0.14 : 0.2),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: outlineColor, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 104,
                    height: 104,
                    child: CustomPaint(
                      painter: _HoursRingPainter(
                        fraction: progress.percentComplete / 100.0,
                        trackColor: outlineColor.withValues(alpha: 0.2),
                        arcColor: AppColors.tealMint,
                        centerColor: surfaceColor,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${progress.percentComplete.round()}%',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: textColor,
                              ),
                            ),
                            Text(
                              'DONE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: mutedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.tealMint,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.darkOutline),
                          ),
                          child: Text(
                            mode == 'rotating'
                                ? 'OJT · ROTATING'
                                : 'OJT · FIXED WEEKLY',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkOutline,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          schedule.ojtCompany ?? schedule.title,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                        ),
                        if (schedule.ojtRole != null ||
                            schedule.ojtSupervisor != null)
                          Text(
                            [
                              if (schedule.ojtRole != null) schedule.ojtRole,
                              if (schedule.ojtSupervisor != null)
                                'Sup: ${schedule.ojtSupervisor}',
                            ].join(' · '),
                            style: TextStyle(fontSize: 12.5, color: mutedColor),
                          ),
                        const SizedBox(height: 6),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () =>
                              context.push('/schedules/${schedule.id}'),
                          icon: const Icon(Icons.tune_rounded, size: 16),
                          label: const Text('Edit OJT Setup'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _MetricTile(
                    label: 'Completed',
                    value: OjtEngine.formatMinutesAsHours(
                      progress.completedMinutes,
                    ),
                    surfaceColor: surfaceColor,
                    outlineColor: outlineColor,
                    textColor: textColor,
                    mutedColor: mutedColor,
                  ),
                  const SizedBox(width: 8),
                  _MetricTile(
                    label: 'Required',
                    value: OjtEngine.formatMinutesAsHours(
                      progress.requiredMinutes,
                    ),
                    surfaceColor: surfaceColor,
                    outlineColor: outlineColor,
                    textColor: textColor,
                    mutedColor: mutedColor,
                  ),
                  const SizedBox(width: 8),
                  _MetricTile(
                    label: 'Remaining',
                    value: OjtEngine.formatMinutesAsHours(
                      progress.remainingMinutes,
                    ),
                    surfaceColor: surfaceColor,
                    outlineColor: outlineColor,
                    textColor: textColor,
                    mutedColor: mutedColor,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Pace: ${OjtEngine.formatMinutesAsHours(progress.weeklyCapacityMinutes)}/wk · '
                'Est. finish: ${progress.estimatedFinishDate ?? "—"} · '
                '${breakMins}m break deducted',
                style: TextStyle(fontSize: 11.5, color: mutedColor),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Today's Duty Punch Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: outlineColor, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today's Duty Punch",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: textColor,
                    ),
                  ),
                  if (mode == 'rotating')
                    TextButton.icon(
                      onPressed: () => context.push('/schedule/patterns'),
                      icon: const Icon(Icons.repeat_rounded, size: 16),
                      label: const Text('Shift Sheet'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (mode == 'rotating') ...[
                if (todayRotating != null && !todayRotating.shift.isOff) ...[
                  Builder(
                    builder: (context) {
                      final status = shiftPattern?.attendanceLogs[todayYmd];
                      final net = OjtEngine.getShiftNetMinutes(
                        todayRotating.shift.startTime,
                        todayRotating.shift.endTime,
                        breakMins,
                      );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${todayRotating.shift.code} · ${todayRotating.shift.label}  '
                            '(${TimeUtils.formatTimeRange(todayRotating.shift.startTime, todayRotating.shift.endTime, use24h: use24h)})  '
                            '+${OjtEngine.formatMinutesAsHours(net)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _PunchButtonsRow(
                            currentStatus: status,
                            onSelect: (nextStatus) async {
                              if (shiftPattern == null) return;
                              await ref
                                  .read(shiftPatternDaoProvider)
                                  .logAttendance(
                                    shiftPattern!.id,
                                    todayYmd,
                                    status == nextStatus ? null : nextStatus,
                                  );
                              ref.invalidate(allShiftPatternsProvider);
                              ref.invalidate(activeShiftPatternsProvider);
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ] else
                  Text(
                    'Scheduled rest day today.',
                    style: TextStyle(color: mutedColor),
                  ),
              ] else ...[
                if (todayFixed.isEmpty)
                  Text(
                    'No fixed duty window scheduled today.',
                    style: TextStyle(color: mutedColor),
                  )
                else
                  ...todayFixed.map((entry) {
                    final status = fixedStatusMap['${entry.id}|$todayYmd'];
                    final net = OjtEngine.getShiftNetMinutes(
                      entry.startTime,
                      entry.endTime,
                      breakMins,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${entry.title} · ${TimeUtils.formatTimeRange(entry.startTime, entry.endTime, use24h: use24h)} '
                            '(+${OjtEngine.formatMinutesAsHours(net)})',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _PunchButtonsRow(
                            currentStatus: status,
                            onSelect: (nextStatus) async {
                              await ref.read(attendanceDaoProvider).logAttendance(
                                    entry.id,
                                    todayYmd,
                                    nextStatus,
                                  );
                            },
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3. 7-Day Duty Strip
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: outlineColor, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "This Week's Duty Strip",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: weekDays.map((dt) {
                    final ymd = ShiftPatternEngine.formatYmd(dt);
                    final isToday = ymd == todayYmd;
                    const names = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                    var label = 'OFF';
                    String? status;
                    if (mode == 'rotating' && shiftPattern != null) {
                      final res = ShiftPatternEngine.resolveShiftForDate(
                        shiftPattern!,
                        ymd,
                      );
                      label = res == null || res.shift.isOff
                          ? 'OFF'
                          : res.shift.code;
                      status = shiftPattern!.attendanceLogs[ymd];
                    } else {
                      final dayEntries =
                          entries.where((e) => e.dayOfWeek == dt.weekday).toList();
                      if (dayEntries.isNotEmpty) {
                        label = dayEntries.first.startTime;
                        status = fixedStatusMap['${dayEntries.first.id}|$ymd'];
                      }
                    }

                    final bg = isToday
                        ? AppColors.brightYellow.withValues(alpha: 0.28)
                        : status == 'attended'
                            ? AppColors.tealMint.withValues(alpha: 0.24)
                            : status == 'absent'
                                ? AppColors.coralOrange.withValues(alpha: 0.22)
                                : outlineColor.withValues(alpha: 0.05);

                    return Container(
                      width: 68,
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isToday ? outlineColor : outlineColor.withValues(alpha: 0.25),
                          width: isToday ? 1.6 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${names[dt.weekday]} ${dt.day}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: mutedColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PunchButtonsRow extends StatelessWidget {
  final String? currentStatus;
  final ValueChanged<String> onSelect;

  const _PunchButtonsRow({
    required this.currentStatus,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        ChoiceChip(
          label: const Text('Present'),
          selected: currentStatus == 'attended',
          selectedColor: AppColors.tealMint,
          onSelected: (_) => onSelect('attended'),
        ),
        ChoiceChip(
          label: const Text('Absent'),
          selected: currentStatus == 'absent',
          selectedColor: AppColors.danger,
          onSelected: (_) => onSelect('absent'),
        ),
        ChoiceChip(
          label: const Text('Day Off'),
          selected: currentStatus == 'cancelled',
          selectedColor: AppColors.brightYellow,
          onSelected: (_) => onSelect('cancelled'),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color surfaceColor;
  final Color outlineColor;
  final Color textColor;
  final Color mutedColor;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.surfaceColor,
    required this.outlineColor,
    required this.textColor,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: outlineColor.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: mutedColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoursRingPainter extends CustomPainter {
  final double fraction;
  final Color trackColor;
  final Color arcColor;
  final Color centerColor;

  _HoursRingPainter({
    required this.fraction,
    required this.trackColor,
    required this.arcColor,
    required this.centerColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 8;

    final fillPaint = Paint()..color = centerColor;
    canvas.drawCircle(center, radius, fillPaint);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    final arcPaint = Paint()
      ..color = arcColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    final sweep = (fraction.clamp(0.0, 1.0)) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(_HoursRingPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.arcColor != arcColor ||
      oldDelegate.centerColor != centerColor;
}
