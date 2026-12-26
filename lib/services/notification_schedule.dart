import 'package:timezone/timezone.dart' as tz;
import 'package:isked/domain/engine/schedule_validation.dart';

/// Calendar calculations independent of platform notification APIs.
class NotificationSchedule {
  /// Use the nearest class day for actions tapped after midnight. Reject actions
  /// more than one day from an occurrence rather than logging a guessed week.
  static DateTime? attendanceDate(DateTime now, int weekday) {
    final forward = (weekday - now.weekday + 7) % 7;
    final offset = forward <= 3 ? forward : forward - 7;
    if (offset.abs() > 1) return null;
    return DateTime(now.year, now.month, now.day + offset);
  }

  static tz.TZDateTime nextReminder({
    required tz.TZDateTime now,
    required int weekday,
    required String startTime,
    required int leadMinutes,
  }) {
    final minutes = ScheduleValidation.timeMinutes(startTime);
    if (weekday < 1 || weekday > 7 || minutes == null || leadMinutes < 0) {
      throw ArgumentError('Invalid class reminder time');
    }
    var offset = (weekday - now.weekday + 7) % 7;
    while (true) {
      final start = tz.TZDateTime(
        now.location,
        now.year,
        now.month,
        now.day + offset,
        minutes ~/ 60,
        minutes % 60,
      );
      final reminder = start.subtract(Duration(minutes: leadMinutes));
      if (reminder.isAfter(now)) return reminder;
      offset += 7;
    }
  }
}
