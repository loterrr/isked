import 'dart:math' as math;
import 'package:isked/data/database/app_database.dart';
import 'shift_pattern_engine.dart';

class OjtProgressSummary {
  final int requiredMinutes;
  final int loggedMinutes;
  final int offsetMinutes;
  final int completedMinutes;
  final int remainingMinutes;
  final double percentComplete;
  final int weeklyCapacityMinutes;
  final int attendedDaysCount;
  final int absentDaysCount;
  final String? estimatedFinishDate;

  const OjtProgressSummary({
    required this.requiredMinutes,
    required this.loggedMinutes,
    required this.offsetMinutes,
    required this.completedMinutes,
    required this.remainingMinutes,
    required this.percentComplete,
    required this.weeklyCapacityMinutes,
    required this.attendedDaysCount,
    required this.absentDaysCount,
    required this.estimatedFinishDate,
  });
}

class OjtEngine {
  OjtEngine._();

  static const List<int> hourPresets = [240, 300, 486, 600];

  static bool isOjtSchedule(Schedule? schedule) {
    return schedule?.scheduleType == 'ojt';
  }

  static String dutyMode(Schedule schedule) {
    return schedule.ojtDutyMode == 'rotating' ? 'rotating' : 'fixed';
  }

  /// Compute net shift duration after deducting break time (handles overnight shifts).
  static int getShiftNetMinutes(
    String startTime,
    String endTime, [
    int breakMinutes = 0,
  ]) {
    final valid = RegExp(r'^\d{2}:\d{2}$');
    if (!valid.hasMatch(startTime) || !valid.hasMatch(endTime)) return 0;
    final startParts = startTime.split(':');
    final endParts = endTime.split(':');
    final start = int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
    final end = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);
    if (start == end) return 0;
    var raw = end - start;
    if (raw < 0) raw += 1440;
    return math.max(0, raw - math.max(0, breakMinutes));
  }

  static String formatMinutesAsHours(int totalMinutes) {
    final safe = math.max(0, totalMinutes);
    final hours = safe ~/ 60;
    final mins = safe % 60;
    return mins > 0 ? '${hours}h ${mins}m' : '${hours}h';
  }

  static int computeWeeklyCapacityMinutes({
    required Schedule schedule,
    required List<ScheduleEntry> entries,
    ShiftPatternModel? shiftPattern,
  }) {
    final breakMinutes = math.max(0, schedule.ojtBreakMinutes ?? 0);
    if (dutyMode(schedule) == 'rotating' &&
        shiftPattern != null &&
        shiftPattern.pattern.isNotEmpty) {
      final legendMap = {for (final l in shiftPattern.legend) l.code: l};
      var cycleMinutes = 0;
      for (final code in shiftPattern.pattern) {
        final def = legendMap[code];
        if (def != null && !def.isOff) {
          cycleMinutes += getShiftNetMinutes(
            def.startTime,
            def.endTime,
            breakMinutes,
          );
        }
      }
      return ((cycleMinutes / shiftPattern.pattern.length) * 7).round();
    }

    var total = 0;
    for (final entry in entries) {
      total += getShiftNetMinutes(entry.startTime, entry.endTime, breakMinutes);
    }
    return total;
  }

  static OjtProgressSummary computeOjtProgress({
    required Schedule schedule,
    required List<ScheduleEntry> entries,
    required List<AttendanceLog> attendanceLogs,
    ShiftPatternModel? shiftPattern,
    DateTime? today,
  }) {
    final now = today ?? DateTime.now();
    final breakMinutes = math.max(0, schedule.ojtBreakMinutes ?? 0);
    final requiredMinutes = math.max(0, schedule.ojtRequiredMinutes ?? 0);
    final offsetMinutes = math.max(0, schedule.ojtCompletedOffsetMinutes ?? 0);
    final mode = dutyMode(schedule);

    var loggedMinutes = 0;
    var attendedDaysCount = 0;
    var absentDaysCount = 0;

    if (mode == 'rotating' && shiftPattern != null) {
      for (final log in shiftPattern.attendanceLogs.entries) {
        if (log.value == 'attended') {
          final resolved = ShiftPatternEngine.resolveShiftForDate(
            shiftPattern,
            log.key,
          );
          if (resolved != null && !resolved.shift.isOff) {
            loggedMinutes += getShiftNetMinutes(
              resolved.shift.startTime,
              resolved.shift.endTime,
              breakMinutes,
            );
            attendedDaysCount += 1;
          }
        } else if (log.value == 'absent') {
          absentDaysCount += 1;
        }
      }
    } else {
      final entryMap = {for (final entry in entries) entry.id: entry};
      final attendedDates = <String>{};
      final absentDates = <String>{};
      for (final log in attendanceLogs) {
        final entry = entryMap[log.entryId];
        if (entry == null) continue;
        if (log.status == 'attended') {
          loggedMinutes += getShiftNetMinutes(
            entry.startTime,
            entry.endTime,
            breakMinutes,
          );
          attendedDates.add(log.date);
        } else if (log.status == 'absent') {
          absentDates.add(log.date);
        }
      }
      attendedDaysCount = attendedDates.length;
      absentDaysCount = absentDates.length;
    }

    final completedMinutes = offsetMinutes + loggedMinutes;
    final remainingMinutes = math.max(0, requiredMinutes - completedMinutes);
    final double percentComplete = requiredMinutes > 0
        ? math.min(100.0, (completedMinutes / requiredMinutes) * 100.0)
        : 0.0;

    final weeklyCapacity = computeWeeklyCapacityMinutes(
      schedule: schedule,
      entries: entries,
      shiftPattern: shiftPattern,
    );

    final estFinish = _estimateFinishDate(
      schedule: schedule,
      entries: entries,
      shiftPattern: shiftPattern,
      remainingMinutes: remainingMinutes,
      today: now,
    );

    return OjtProgressSummary(
      requiredMinutes: requiredMinutes,
      loggedMinutes: loggedMinutes,
      offsetMinutes: offsetMinutes,
      completedMinutes: completedMinutes,
      remainingMinutes: remainingMinutes,
      percentComplete: percentComplete,
      weeklyCapacityMinutes: weeklyCapacity,
      attendedDaysCount: attendedDaysCount,
      absentDaysCount: absentDaysCount,
      estimatedFinishDate: estFinish,
    );
  }

  static String? _estimateFinishDate({
    required Schedule schedule,
    required List<ScheduleEntry> entries,
    ShiftPatternModel? shiftPattern,
    required int remainingMinutes,
    required DateTime today,
  }) {
    final todayYmd = ShiftPatternEngine.formatYmd(today);
    if (remainingMinutes <= 0) return todayYmd;

    final breakMinutes = math.max(0, schedule.ojtBreakMinutes ?? 0);
    if (dutyMode(schedule) == 'rotating' && shiftPattern != null) {
      var needed = remainingMinutes;
      var cursor = ShiftPatternEngine.addDaysToYmd(todayYmd, 1);
      for (var i = 0; i < 1096; i++) {
        final resolved = ShiftPatternEngine.resolveShiftForDate(
          shiftPattern,
          cursor,
        );
        if (resolved != null && !resolved.shift.isOff) {
          needed -= getShiftNetMinutes(
            resolved.shift.startTime,
            resolved.shift.endTime,
            breakMinutes,
          );
          if (needed <= 0) return cursor;
        }
        cursor = ShiftPatternEngine.addDaysToYmd(cursor, 1);
      }
      return null;
    }

    final weekdayMinutes = <int, int>{};
    for (final entry in entries) {
      final net = getShiftNetMinutes(entry.startTime, entry.endTime, breakMinutes);
      if (net > 0) {
        weekdayMinutes[entry.dayOfWeek] =
            (weekdayMinutes[entry.dayOfWeek] ?? 0) + net;
      }
    }
    if (weekdayMinutes.isEmpty) return null;

    var needed = remainingMinutes;
    var cursor = ShiftPatternEngine.addDaysToYmd(todayYmd, 1);
    for (var i = 0; i < 1096; i++) {
      final dt = ShiftPatternEngine.parseYmdUtc(cursor);
      if (dt == null) break;
      final dayNet = weekdayMinutes[dt.weekday] ?? 0;
      if (dayNet > 0) {
        needed -= dayNet;
        if (needed <= 0) return cursor;
      }
      cursor = ShiftPatternEngine.addDaysToYmd(cursor, 1);
    }
    return null;
  }
}
