import 'package:isked/data/database/app_database.dart';
import 'time_utils.dart';

/// Represents the current state of the schedule at a point in time.
class ScheduleState {
  final ScheduleEntry? currentEvent;
  final ScheduleEntry? nextEvent;
  final List<ScheduleEntry> todayEvents;
  final List<ScheduleEntry> upcomingEvents;
  final List<ScheduleEntry> completedEvents;
  final List<FreeTimeSlot> freeTimeSlots;
  final List<ScheduleConflict> conflicts;
  final DayStats dayStats;

  /// When today is done, the first event of the next day with events.
  final ScheduleEntry? nextDayFirstEvent;
  final int? nextDayOfWeek;

  const ScheduleState({
    this.currentEvent,
    this.nextEvent,
    this.todayEvents = const [],
    this.upcomingEvents = const [],
    this.completedEvents = const [],
    this.freeTimeSlots = const [],
    this.conflicts = const [],
    this.dayStats = const DayStats(),
    this.nextDayFirstEvent,
    this.nextDayOfWeek,
  });

  bool get hasEvents => todayEvents.isNotEmpty;
  bool get isDoneForToday =>
      currentEvent == null && nextEvent == null && hasEvents;
  bool get hasNoSchedule => todayEvents.isEmpty && nextDayFirstEvent == null;
}

/// A gap between events.
class FreeTimeSlot {
  final String startTime;
  final String endTime;
  final Duration duration;

  const FreeTimeSlot({
    required this.startTime,
    required this.endTime,
    required this.duration,
  });
}

/// Two overlapping events.
class ScheduleConflict {
  final ScheduleEntry eventA;
  final ScheduleEntry eventB;
  final Duration overlapDuration;

  const ScheduleConflict({
    required this.eventA,
    required this.eventB,
    required this.overlapDuration,
  });
}

/// Daily statistics.
class DayStats {
  final int classCount;
  final Duration scheduledTime;
  final Duration freeTime;

  const DayStats({
    this.classCount = 0,
    this.scheduledTime = Duration.zero,
    this.freeTime = Duration.zero,
  });
}

/// The **canonical** Schedule Engine.
///
/// Single source of truth for schedule calculations.
/// All UI components (dashboard, widget, notifications, calendar)
/// consume this engine — never duplicate the logic.
///
/// All methods are pure functions: they take the current time and
/// a list of entries as input, and return computed results.
/// No side effects, no UI coupling.
class ScheduleEngine {
  const ScheduleEngine();

  /// Compute the full schedule state for [now].
  ScheduleState computeState(DateTime now, List<ScheduleEntry> allEntries) {
    final todayDow = TimeUtils.dayOfWeek(now);
    final nowMinutes = now.hour * 60 + now.minute;

    // Filter to today's events, sorted by start time
    final todayEvents =
        allEntries.where((e) => e.dayOfWeek == todayDow).toList()..sort(
          (a, b) => TimeUtils.timeStringToMinutes(
            a.startTime,
          ).compareTo(TimeUtils.timeStringToMinutes(b.startTime)),
        );

    // Determine current, completed, upcoming
    ScheduleEntry? currentEvent;
    final completed = <ScheduleEntry>[];
    final upcoming = <ScheduleEntry>[];

    for (final event in todayEvents) {
      final startMin = TimeUtils.timeStringToMinutes(event.startTime);
      final endMin = TimeUtils.timeStringToMinutes(event.endTime);

      if (nowMinutes >= startMin && nowMinutes < endMin) {
        currentEvent = event;
      } else if (nowMinutes >= endMin) {
        completed.add(event);
      } else {
        upcoming.add(event);
      }
    }

    // Next event is the first upcoming, or null
    final nextEvent = upcoming.isNotEmpty ? upcoming.first : null;

    // Free time slots (gaps between consecutive events today)
    final freeSlots = _calculateFreeTime(todayEvents, nowMinutes);

    // Conflicts (overlapping events across ALL entries for today's day)
    final conflicts = _detectConflicts(todayEvents);

    // Day stats
    final dayStats = _computeDayStats(todayEvents);

    // If no more events today, find the next day's first event
    ScheduleEntry? nextDayFirst;
    int? nextDayDow;
    if (currentEvent == null && nextEvent == null) {
      final result = _findNextDayEvent(allEntries, todayDow);
      nextDayFirst = result?.$1;
      nextDayDow = result?.$2;
    }

    return ScheduleState(
      currentEvent: currentEvent,
      nextEvent: nextEvent,
      todayEvents: todayEvents,
      upcomingEvents: upcoming,
      completedEvents: completed,
      freeTimeSlots: freeSlots,
      conflicts: conflicts,
      dayStats: dayStats,
      nextDayFirstEvent: nextDayFirst,
      nextDayOfWeek: nextDayDow,
    );
  }

  /// Get the current event at [now].
  ScheduleEntry? getCurrentEvent(DateTime now, List<ScheduleEntry> entries) {
    final todayDow = TimeUtils.dayOfWeek(now);
    final nowMinutes = now.hour * 60 + now.minute;

    for (final event in entries) {
      if (event.dayOfWeek != todayDow) continue;
      final startMin = TimeUtils.timeStringToMinutes(event.startTime);
      final endMin = TimeUtils.timeStringToMinutes(event.endTime);
      if (nowMinutes >= startMin && nowMinutes < endMin) {
        return event;
      }
    }
    return null;
  }

  /// Get the next event after [now].
  ScheduleEntry? getNextEvent(DateTime now, List<ScheduleEntry> entries) {
    final todayDow = TimeUtils.dayOfWeek(now);
    final nowMinutes = now.hour * 60 + now.minute;

    final todayUpcoming =
        entries
            .where(
              (e) =>
                  e.dayOfWeek == todayDow &&
                  TimeUtils.timeStringToMinutes(e.startTime) > nowMinutes,
            )
            .toList()
          ..sort(
            (a, b) => TimeUtils.timeStringToMinutes(
              a.startTime,
            ).compareTo(TimeUtils.timeStringToMinutes(b.startTime)),
          );

    return todayUpcoming.isNotEmpty ? todayUpcoming.first : null;
  }

  /// Calculate the time until the next event starts.
  Duration? timeUntilNext(DateTime now, ScheduleEntry? nextEvent) {
    if (nextEvent == null) return null;
    final target = TimeUtils.todayAt(nextEvent.startTime, now);
    return target.difference(now);
  }

  /// Calculate the time until the current event ends.
  Duration? timeUntilEnd(DateTime now, ScheduleEntry? currentEvent) {
    if (currentEvent == null) return null;
    final target = TimeUtils.todayAt(currentEvent.endTime, now);
    return target.difference(now);
  }

  /// Calculate free time gaps between events.
  List<FreeTimeSlot> _calculateFreeTime(
    List<ScheduleEntry> sortedEvents,
    int nowMinutes,
  ) {
    if (sortedEvents.length < 2) return [];

    final slots = <FreeTimeSlot>[];
    for (int i = 0; i < sortedEvents.length - 1; i++) {
      final endCurrent = TimeUtils.timeStringToMinutes(sortedEvents[i].endTime);
      final startNext = TimeUtils.timeStringToMinutes(
        sortedEvents[i + 1].startTime,
      );

      if (startNext > endCurrent) {
        final duration = Duration(minutes: startNext - endCurrent);
        slots.add(
          FreeTimeSlot(
            startTime: sortedEvents[i].endTime,
            endTime: sortedEvents[i + 1].startTime,
            duration: duration,
          ),
        );
      }
    }
    return slots;
  }

  /// Find the current free time slot (gap the user is currently in).
  FreeTimeSlot? getCurrentFreeTime(DateTime now, List<ScheduleEntry> entries) {
    final todayDow = TimeUtils.dayOfWeek(now);
    final nowMinutes = now.hour * 60 + now.minute;

    final todayEvents = entries.where((e) => e.dayOfWeek == todayDow).toList()
      ..sort(
        (a, b) => TimeUtils.timeStringToMinutes(
          a.startTime,
        ).compareTo(TimeUtils.timeStringToMinutes(b.startTime)),
      );

    final freeSlots = _calculateFreeTime(todayEvents, nowMinutes);
    for (final slot in freeSlots) {
      final slotStart = TimeUtils.timeStringToMinutes(slot.startTime);
      final slotEnd = TimeUtils.timeStringToMinutes(slot.endTime);
      if (nowMinutes >= slotStart && nowMinutes < slotEnd) {
        return slot;
      }
    }
    return null;
  }

  /// Detect overlapping events.
  List<ScheduleConflict> _detectConflicts(List<ScheduleEntry> sortedEvents) {
    final conflicts = <ScheduleConflict>[];

    for (int i = 0; i < sortedEvents.length; i++) {
      for (int j = i + 1; j < sortedEvents.length; j++) {
        final aStart = TimeUtils.timeStringToMinutes(sortedEvents[i].startTime);
        final aEnd = TimeUtils.timeStringToMinutes(sortedEvents[i].endTime);
        final bStart = TimeUtils.timeStringToMinutes(sortedEvents[j].startTime);
        final bEnd = TimeUtils.timeStringToMinutes(sortedEvents[j].endTime);

        // Check for overlap
        if (aStart < bEnd && bStart < aEnd) {
          final overlapStart = aStart > bStart ? aStart : bStart;
          final overlapEnd = aEnd < bEnd ? aEnd : bEnd;
          final overlapMinutes = overlapEnd - overlapStart;

          conflicts.add(
            ScheduleConflict(
              eventA: sortedEvents[i],
              eventB: sortedEvents[j],
              overlapDuration: Duration(minutes: overlapMinutes),
            ),
          );
        }
      }
    }
    return conflicts;
  }

  /// Detect conflicts across ALL days.
  List<ScheduleConflict> detectAllConflicts(List<ScheduleEntry> entries) {
    final conflicts = <ScheduleConflict>[];

    // Group by day
    final byDay = <int, List<ScheduleEntry>>{};
    for (final entry in entries) {
      byDay.putIfAbsent(entry.dayOfWeek, () => []).add(entry);
    }

    for (final dayEntries in byDay.values) {
      dayEntries.sort(
        (a, b) => TimeUtils.timeStringToMinutes(
          a.startTime,
        ).compareTo(TimeUtils.timeStringToMinutes(b.startTime)),
      );
      conflicts.addAll(_detectConflicts(dayEntries));
    }

    return conflicts;
  }

  /// Compute daily statistics.
  DayStats _computeDayStats(List<ScheduleEntry> todayEvents) {
    if (todayEvents.isEmpty) return const DayStats();

    Duration scheduledTime = Duration.zero;
    for (final event in todayEvents) {
      scheduledTime += TimeUtils.durationBetween(
        event.startTime,
        event.endTime,
      );
    }

    // Free time = span from first to last event minus scheduled time
    if (todayEvents.length >= 2) {
      final firstStart = TimeUtils.timeStringToMinutes(
        todayEvents.first.startTime,
      );
      final lastEnd = TimeUtils.timeStringToMinutes(todayEvents.last.endTime);
      final totalSpan = Duration(minutes: lastEnd - firstStart);
      final freeTime = totalSpan - scheduledTime;

      return DayStats(
        classCount: todayEvents.length,
        scheduledTime: scheduledTime,
        freeTime: freeTime.isNegative ? Duration.zero : freeTime,
      );
    }

    return DayStats(
      classCount: todayEvents.length,
      scheduledTime: scheduledTime,
      freeTime: Duration.zero,
    );
  }

  /// Find the first event on the next day that has events.
  /// Searches forward up to 7 days.
  (ScheduleEntry, int)? _findNextDayEvent(
    List<ScheduleEntry> allEntries,
    int currentDow,
  ) {
    for (int offset = 1; offset <= 7; offset++) {
      final targetDow = ((currentDow - 1 + offset) % 7) + 1;
      final dayEntries =
          allEntries.where((e) => e.dayOfWeek == targetDow).toList()..sort(
            (a, b) => TimeUtils.timeStringToMinutes(
              a.startTime,
            ).compareTo(TimeUtils.timeStringToMinutes(b.startTime)),
          );

      if (dayEntries.isNotEmpty) {
        return (dayEntries.first, targetDow);
      }
    }
    return null;
  }

  /// Get the [DateTime] when the schedule state will next change,
  /// used to schedule a recalculation instead of polling.
  DateTime? nextStateChange(DateTime now, ScheduleState state) {
    // If currently in an event, state changes when it ends
    if (state.currentEvent != null) {
      return TimeUtils.todayAt(state.currentEvent!.endTime, now);
    }

    // If there's a next event, state changes when it starts
    if (state.nextEvent != null) {
      return TimeUtils.todayAt(state.nextEvent!.startTime, now);
    }

    // No more events today — next change is midnight
    return DateTime(now.year, now.month, now.day + 1);
  }
}
