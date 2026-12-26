/// Validation shared by import review and notification scheduling.
class ScheduleValidation {
  static int? timeMinutes(String? value) {
    if (value == null || !RegExp(r'^\d{2}:\d{2}$').hasMatch(value)) return null;
    final parts = value.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    if (hour > 23 || minute > 59) return null;
    return hour * 60 + minute;
  }

  static bool validInterval(String? start, String? end) {
    final from = timeMinutes(start);
    final to = timeMinutes(end);
    return from != null && to != null && to > from;
  }

  static String? eventError({
    required String? title,
    required int? weekday,
    required String? start,
    required String? end,
  }) {
    if (title == null ||
        title.trim().isEmpty ||
        title == 'Class' ||
        title == 'Subject') {
      return 'Enter a subject title.';
    }
    if (weekday == null || weekday < 1 || weekday > 7) {
      return 'Choose a valid day.';
    }
    if (timeMinutes(start) == null || timeMinutes(end) == null) {
      return 'Choose valid start and end times.';
    }
    if (!validInterval(start, end)) return 'End time must be after start time.';
    return null;
  }
}
