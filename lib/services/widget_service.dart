import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:isked/core/errors/app_errors.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/data/models/assignment_model.dart';
import 'package:isked/domain/engine/schedule_engine.dart';
import 'package:isked/domain/engine/schedule_validation.dart';

final widgetServiceProvider = Provider<WidgetService>((ref) => WidgetService());

class WidgetService {
  static const String schedAIAndroidWidget = 'SchedAIWidgetProvider';
  static const String weeklyCalendarAndroidWidget =
      'WeeklyCalendarWidgetProvider';
  static const String deadlinesAndroidWidget = 'DeadlinesWidgetProvider';
  // This project currently ships Android providers, with no iOS WidgetKit extension.
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  Future<void> _queue = Future.value();

  Future<void> initialize() async {}

  Future<void> _serialize(Future<void> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );
    return result;
  }

  Future<void> _publish(
    String key,
    String snapshot,
    List<String> providers,
  ) async {
    if (await HomeWidget.saveWidgetData<String>(key, snapshot) != true) {
      throw const AppFailure(
        'Could not update home widgets. Open the app to retry.',
      );
    }
    Object? firstError;
    StackTrace? firstStack;
    for (final provider in providers) {
      try {
        if (await HomeWidget.updateWidget(androidName: provider) != true) {
          throw const AppFailure(
            'Could not refresh a home widget. Open the app to retry.',
          );
        }
      } catch (error, stack) {
        firstError ??= error;
        firstStack ??= stack;
        AppErrors.log('Refresh $provider', error, stack);
      }
    }
    if (firstError != null) Error.throwWithStackTrace(firstError, firstStack!);
  }

  Future<void> syncWidgetState(
    ScheduleState state, {
    List<ScheduleEntry> entries = const [],
    bool use24h = false,
    int reminderLeadMinutes = 15,
  }) {
    if (!supported) return Future.value();
    final sorted = List<ScheduleEntry>.of(entries)
      ..sort((a, b) {
        final day = a.dayOfWeek.compareTo(b.dayOfWeek);
        return day != 0 ? day : a.startTime.compareTo(b.startTime);
      });
    final snapshot = jsonEncode({
      'version': 1,
      'use24h': use24h,
      'leadMinutes': reminderLeadMinutes.clamp(0, 120),
      'entries': sorted
          .where(
            (e) =>
                ScheduleValidation.eventError(
                  title: e.title,
                  weekday: e.dayOfWeek,
                  start: e.startTime,
                  end: e.endTime,
                ) ==
                null,
          )
          .map(
            (e) => {
              'id': e.id,
              'title': e.title,
              'dayOfWeek': e.dayOfWeek,
              'startTime': e.startTime,
              'endTime': e.endTime,
              'location': e.location ?? '',
              'category': e.category,
              'color': e.color,
            },
          )
          .toList(),
    });
    return _serialize(
      () => _publish('schedule_snapshot_json', snapshot, [
        schedAIAndroidWidget,
        weeklyCalendarAndroidWidget,
      ]),
    );
  }

  Future<void> syncDeadlinesWidget(
    List<AssignmentItem> assignments, {
    bool use24h = false,
  }) {
    if (!supported) return Future.value();
    final pending = assignments.where((a) => !a.isCompleted).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final snapshot = jsonEncode({
      'version': 1,
      'use24h': use24h,
      'tasks': pending
          .map(
            (a) => {
              'id': a.id,
              'title': a.title,
              'type': a.type.name,
              'dueMillis': a.dueDate.millisecondsSinceEpoch,
            },
          )
          .toList(),
    });
    return _serialize(
      () => _publish('deadlines_snapshot_json', snapshot, [
        deadlinesAndroidWidget,
      ]),
    );
  }
}
