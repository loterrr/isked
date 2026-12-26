import 'package:flutter/material.dart';

/// Utility functions for time operations in the schedule engine.
class TimeUtils {
  TimeUtils._();

  /// Parse "HH:mm" string to [TimeOfDay].
  static TimeOfDay parseTime(String time) {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  /// Convert [TimeOfDay] to "HH:mm" string.
  static String formatTimeOfDay(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  /// Convert [TimeOfDay] to total minutes since midnight.
  static int toMinutes(TimeOfDay time) {
    return time.hour * 60 + time.minute;
  }

  /// Convert total minutes to [TimeOfDay].
  static TimeOfDay fromMinutes(int minutes) {
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  }

  /// Convert "HH:mm" to total minutes.
  static int timeStringToMinutes(String time) {
    return toMinutes(parseTime(time));
  }

  /// Create a [DateTime] for today at a given time string "HH:mm".
  static DateTime todayAt(String time, DateTime now) {
    final tod = parseTime(time);
    return DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
  }

  /// Get the day of week as 1=Monday..7=Sunday (ISO 8601).
  static int dayOfWeek(DateTime date) {
    return date.weekday; // Dart already uses 1=Mon..7=Sun
  }

  /// Format a duration into a human-readable countdown.
  /// Examples: "42m 18s", "1h 12m", "2h 30m", "5m"
  static String formatCountdown(Duration duration) {
    if (duration.isNegative) return '0m';

    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0) {
      if (minutes > 0) {
        return '${hours}h ${minutes}m';
      }
      return '${hours}h';
    }

    if (minutes > 0) {
      if (seconds > 0 && minutes < 10) {
        return '${minutes}m ${seconds}s';
      }
      return '${minutes}m';
    }

    return '${seconds}s';
  }

  /// Format time for display based on 12/24h preference.
  static String formatTimeDisplay(String time, {bool use24h = false}) {
    final tod = parseTime(time);
    if (use24h) {
      return '${tod.hour.toString().padLeft(2, '0')}:${tod.minute.toString().padLeft(2, '0')}';
    }
    // 12-hour format
    final hour = tod.hour == 0
        ? 12
        : tod.hour > 12
        ? tod.hour - 12
        : tod.hour;
    final period = tod.hour < 12 ? 'AM' : 'PM';
    final minuteStr = tod.minute.toString().padLeft(2, '0');
    return '$hour:$minuteStr $period';
  }

  /// Format a time range for display.
  static String formatTimeRange(
    String start,
    String end, {
    bool use24h = false,
  }) {
    final startStr = formatTimeDisplay(start, use24h: use24h);
    final endStr = formatTimeDisplay(end, use24h: use24h);

    // If same AM/PM, only show it on the end time in 12h mode
    if (!use24h) {
      final startTod = parseTime(start);
      final endTod = parseTime(end);
      final startPeriod = startTod.hour < 12 ? 'AM' : 'PM';
      final endPeriod = endTod.hour < 12 ? 'AM' : 'PM';

      if (startPeriod == endPeriod) {
        // Remove AM/PM from start time
        final startNoAmPm = startStr
            .replaceAll(' AM', '')
            .replaceAll(' PM', '');
        return '$startNoAmPm – $endStr';
      }
    }

    return '$startStr – $endStr';
  }

  /// Calculate the duration between two time strings.
  static Duration durationBetween(String start, String end) {
    final startMinutes = timeStringToMinutes(start);
    final endMinutes = timeStringToMinutes(end);
    return Duration(minutes: endMinutes - startMinutes);
  }

  /// Get a greeting based on time of day.
  static String greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// Get the name of a day from its ISO number (1=Mon).
  static String dayName(int dayOfWeek) {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return names[(dayOfWeek - 1).clamp(0, 6)];
  }

  /// Get the short name of a day from its ISO number.
  static String dayNameShort(int dayOfWeek) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(dayOfWeek - 1).clamp(0, 6)];
  }

  /// Get the next occurrence of a day of week from a date.
  /// If the day is today and there are still events, returns today.
  static DateTime nextDateForDay(int targetDay, DateTime from) {
    final currentDay = from.weekday;
    int daysAhead = targetDay - currentDay;
    if (daysAhead <= 0) daysAhead += 7;
    return DateTime(from.year, from.month, from.day + daysAhead);
  }

  /// Format a duration as hours and minutes: "2h 30m" or "45m".
  static String formatDurationHm(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    if (hours > 0 && minutes > 0) return '${hours}h ${minutes}m';
    if (hours > 0) return '${hours}h';
    return '${minutes}m';
  }
}
