import 'dart:convert';
import 'package:isked/data/database/app_database.dart';

class ShiftTypeDef {
  final String code;
  final String label;
  final bool isOff;
  final String startTime;
  final String endTime;
  final String color;

  const ShiftTypeDef({
    required this.code,
    required this.label,
    required this.isOff,
    required this.startTime,
    required this.endTime,
    required this.color,
  });

  factory ShiftTypeDef.fromJson(Map<String, dynamic> json) {
    return ShiftTypeDef(
      code: (json['code'] as String?) ?? '',
      label: (json['label'] as String?) ?? '',
      isOff: (json['isOff'] as bool?) ?? false,
      startTime: (json['startTime'] as String?) ?? '',
      endTime: (json['endTime'] as String?) ?? '',
      color: (json['color'] as String?) ?? '#E2E8F0',
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'label': label,
        'isOff': isOff,
        'startTime': startTime,
        'endTime': endTime,
        'color': color,
      };
}

class ShiftPatternPreset {
  final String key;
  final String title;
  final bool weekStartsSunday;
  final List<ShiftTypeDef> legend;
  final List<String> pattern;

  const ShiftPatternPreset({
    required this.key,
    required this.title,
    required this.weekStartsSunday,
    required this.legend,
    required this.pattern,
  });
}

class ShiftPatternModel {
  final String id;
  final String title;
  final String startDate;
  final String endDate;
  final bool weekStartsSunday;
  final List<ShiftTypeDef> legend;
  final List<String> pattern;
  final List<int> fixedOffDays;
  final Map<String, String> fixedWeekdayShifts;
  final Map<String, String> overrides;
  final Map<String, String> attendanceLogs;
  final bool isActive;

  const ShiftPatternModel({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.weekStartsSunday,
    required this.legend,
    required this.pattern,
    this.fixedOffDays = const [],
    this.fixedWeekdayShifts = const {},
    this.overrides = const {},
    this.attendanceLogs = const {},
    this.isActive = true,
  });

  factory ShiftPatternModel.fromRow(ShiftPattern row) {
    final legendDecoded = jsonDecode(row.legendJson) as List<dynamic>;
    final patternDecoded = jsonDecode(row.patternJson) as List<dynamic>;
    final fixedOffDecoded = row.fixedOffDaysJson != null
        ? (jsonDecode(row.fixedOffDaysJson!) as List<dynamic>)
        : const <dynamic>[];
    final weekdayDecoded = row.fixedWeekdayShiftsJson != null
        ? (jsonDecode(row.fixedWeekdayShiftsJson!) as Map<String, dynamic>)
        : const <String, dynamic>{};
    final overridesDecoded =
        jsonDecode(row.overridesJson) as Map<String, dynamic>;
    final attendanceDecoded =
        jsonDecode(row.attendanceLogsJson) as Map<String, dynamic>;

    return ShiftPatternModel(
      id: row.id,
      title: row.title,
      startDate: row.startDate,
      endDate: row.endDate,
      weekStartsSunday: row.weekStartsSunday,
      legend: legendDecoded
          .whereType<Map<String, dynamic>>()
          .map(ShiftTypeDef.fromJson)
          .toList(),
      pattern: patternDecoded.map((e) => e.toString()).toList(),
      fixedOffDays: fixedOffDecoded.whereType<num>().map((n) => n.toInt()).toList(),
      fixedWeekdayShifts: weekdayDecoded.map(
        (k, v) => MapEntry(k, v.toString()),
      ),
      overrides: overridesDecoded.map((k, v) => MapEntry(k, v.toString())),
      attendanceLogs: attendanceDecoded.map(
        (k, v) => MapEntry(k, v.toString()),
      ),
      isActive: row.isActive,
    );
  }

  Map<String, dynamic> toBackupJson(DateTime createdAt, DateTime updatedAt) {
    return {
      'id': id,
      'title': title,
      'startDate': startDate,
      'endDate': endDate,
      'weekStartsSunday': weekStartsSunday,
      'legend': legend.map((e) => e.toJson()).toList(),
      'pattern': pattern,
      if (fixedOffDays.isNotEmpty) 'fixedOffDays': fixedOffDays,
      if (fixedWeekdayShifts.isNotEmpty)
        'fixedWeekdayShifts': fixedWeekdayShifts,
      'overrides': overrides,
      if (attendanceLogs.isNotEmpty) 'attendanceLogs': attendanceLogs,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class ResolvedShiftDay {
  final String date;
  final ShiftTypeDef shift;
  final bool isOverride;
  final bool isFixedWeekdayRule;
  final int cycleIndex;

  const ResolvedShiftDay({
    required this.date,
    required this.shift,
    required this.isOverride,
    required this.isFixedWeekdayRule,
    required this.cycleIndex,
  });
}

class ShiftPatternEngine {
  ShiftPatternEngine._();

  static const Map<String, ShiftPatternPreset> presets = {
    'eightDayRotation': ShiftPatternPreset(
      key: 'eightDayRotation',
      title: 'Shift Schedule (8-Day Cycle)',
      weekStartsSunday: true,
      legend: [
        ShiftTypeDef(
          code: 'D',
          label: 'DAY',
          isOff: false,
          startTime: '06:00',
          endTime: '14:00',
          color: '#BBF7D0',
        ),
        ShiftTypeDef(
          code: 'S',
          label: 'SWING',
          isOff: false,
          startTime: '14:00',
          endTime: '22:00',
          color: '#FEF08A',
        ),
        ShiftTypeDef(
          code: 'N',
          label: 'NIGHT',
          isOff: false,
          startTime: '22:00',
          endTime: '06:00',
          color: '#BFDBFE',
        ),
        ShiftTypeDef(
          code: 'X',
          label: 'OFF',
          isOff: true,
          startTime: '',
          endTime: '',
          color: '#E2E8F0',
        ),
      ],
      pattern: ['X', 'X', 'D', 'D', 'S', 'S', 'N', 'N'],
    ),
    'fourOnFourOff': ShiftPatternPreset(
      key: 'fourOnFourOff',
      title: '4-On / 4-Off Rotation',
      weekStartsSunday: false,
      legend: [
        ShiftTypeDef(
          code: 'D',
          label: 'DAY',
          isOff: false,
          startTime: '07:00',
          endTime: '19:00',
          color: '#BBF7D0',
        ),
        ShiftTypeDef(
          code: 'N',
          label: 'NIGHT',
          isOff: false,
          startTime: '19:00',
          endTime: '07:00',
          color: '#BFDBFE',
        ),
        ShiftTypeDef(
          code: 'X',
          label: 'OFF',
          isOff: true,
          startTime: '',
          endTime: '',
          color: '#E2E8F0',
        ),
      ],
      pattern: [
        'D', 'D', 'D', 'D', 'X', 'X', 'X', 'X',
        'N', 'N', 'N', 'N', 'X', 'X', 'X', 'X',
      ],
    ),
    'panama223': ShiftPatternPreset(
      key: 'panama223',
      title: 'Panama 2-2-3 Schedule',
      weekStartsSunday: false,
      legend: [
        ShiftTypeDef(
          code: 'D',
          label: 'WORK',
          isOff: false,
          startTime: '07:00',
          endTime: '19:00',
          color: '#FDE68A',
        ),
        ShiftTypeDef(
          code: 'X',
          label: 'OFF',
          isOff: true,
          startTime: '',
          endTime: '',
          color: '#E2E8F0',
        ),
      ],
      pattern: ['D', 'D', 'X', 'X', 'D', 'D', 'D', 'X', 'X', 'D', 'D', 'X', 'X', 'X'],
    ),
  };

  static DateTime? parseYmdUtc(String ymd) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(ymd);
    if (match == null) return null;
    final y = int.parse(match.group(1)!);
    final m = int.parse(match.group(2)!);
    final d = int.parse(match.group(3)!);
    final dt = DateTime.utc(y, m, d);
    if (dt.year != y || dt.month != m || dt.day != d) return null;
    return dt;
  }

  static String formatYmd(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String addDaysToYmd(String ymd, int deltaDays) {
    final parsed = parseYmdUtc(ymd);
    if (parsed == null) return ymd;
    return formatYmd(parsed.add(Duration(days: deltaDays)));
  }

  static int calendarDayDiff(String startYmd, String endYmd) {
    final start = parseYmdUtc(startYmd);
    final end = parseYmdUtc(endYmd);
    if (start == null || end == null) return 0;
    return end.difference(start).inDays;
  }

  static ShiftTypeDef getOffShiftDef(List<ShiftTypeDef> legend) {
    for (final item in legend) {
      if (item.isOff) return item;
    }
    return const ShiftTypeDef(
      code: 'X',
      label: 'OFF',
      isOff: true,
      startTime: '',
      endTime: '',
      color: '#E2E8F0',
    );
  }

  static Map<String, String> getEffectiveWeekdayRules(ShiftPatternModel schedule) {
    final out = <String, String>{};
    final offCode = getOffShiftDef(schedule.legend).code;
    for (final d in schedule.fixedOffDays) {
      if (d >= 1 && d <= 7) {
        out[d.toString()] = offCode;
      }
    }
    final validCodes = schedule.legend.map((l) => l.code).toSet();
    for (final entry in schedule.fixedWeekdayShifts.entries) {
      final iso = int.tryParse(entry.key);
      if (iso != null && iso >= 1 && iso <= 7 && validCodes.contains(entry.value)) {
        out[entry.key] = entry.value;
      }
    }
    return out;
  }

  static ResolvedShiftDay? resolveShiftForDate(
    ShiftPatternModel schedule,
    String ymd,
  ) {
    final target = parseYmdUtc(ymd);
    final start = parseYmdUtc(schedule.startDate);
    final end = parseYmdUtc(schedule.endDate);
    if (target == null || start == null || end == null) return null;
    if (target.isBefore(start) || target.isAfter(end)) return null;
    if (schedule.pattern.isEmpty) return null;

    final diffDays = target.difference(start).inDays;
    final cycleIndex = diffDays % schedule.pattern.length;
    final legendMap = {for (final item in schedule.legend) item.code: item};

    final overrideCode = schedule.overrides[ymd];
    if (overrideCode != null && legendMap.containsKey(overrideCode)) {
      return ResolvedShiftDay(
        date: ymd,
        shift: legendMap[overrideCode]!,
        isOverride: true,
        isFixedWeekdayRule: false,
        cycleIndex: cycleIndex,
      );
    }

    final weekdayRules = getEffectiveWeekdayRules(schedule);
    final weekdayCode = weekdayRules[target.weekday.toString()];
    if (weekdayCode != null && legendMap.containsKey(weekdayCode)) {
      return ResolvedShiftDay(
        date: ymd,
        shift: legendMap[weekdayCode]!,
        isOverride: false,
        isFixedWeekdayRule: true,
        cycleIndex: cycleIndex,
      );
    }

    final code = schedule.pattern[cycleIndex];
    final shift = legendMap[code] ?? getOffShiftDef(schedule.legend);
    return ResolvedShiftDay(
      date: ymd,
      shift: shift,
      isOverride: false,
      isFixedWeekdayRule: false,
      cycleIndex: cycleIndex,
    );
  }
}
