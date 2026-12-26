import 'package:isked/core/errors/app_errors.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/schedule_engine.dart';
import 'schedule_providers.dart';
import 'package:isked/services/widget_service.dart';
import 'package:isked/services/notification_service.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'package:isked/providers/assignment_provider.dart';

/// The Schedule Engine instance.
final scheduleEngineProvider = Provider<ScheduleEngine>((ref) {
  return const ScheduleEngine();
});

/// A ticker that emits the current time every 15 seconds.
/// Drives periodic UI updates without excessive recomputation.
/// The NextClassCard has its own local 1-second Timer for the countdown animation.
final tickProvider = StreamProvider<DateTime>((ref) {
  final controller = StreamController<DateTime>();
  final timer = Timer.periodic(const Duration(seconds: 15), (_) {
    if (!controller.isClosed) {
      controller.add(DateTime.now());
    }
  });
  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });
  return controller.stream;
});

final _lastLiveSyncKeyProvider = StateProvider<String?>((ref) => null);

/// The computed schedule state, updated reactively when:
/// 1. The entries change (database update)
/// 2. The clock ticks (every second)
final scheduleStateProvider = Provider<AsyncValue<ScheduleState>>((ref) {
  final entriesAsync = ref.watch(allActiveEntriesProvider);
  final tickAsync = ref.watch(tickProvider);
  final use24h = ref.watch(use24hProvider);
  var disposed = false;
  ref.onDispose(() => disposed = true);

  return entriesAsync.when(
    data: (entries) {
      final now = tickAsync.valueOrNull ?? DateTime.now();
      final engine = ref.read(scheduleEngineProvider);
      final state = engine.computeState(now, entries);

      // Refresh on minute ticks and immediately when the live event changes.
      final current = state.currentEvent;
      final key =
          '${now.millisecondsSinceEpoch ~/ 60000}|${current?.id}|${current?.title}|${current?.startTime}|${current?.endTime}|${current?.location}|$use24h';
      if (ref.read(_lastLiveSyncKeyProvider) != key) {
        Future.microtask(() async {
          if (disposed) return;
          final notifications = ref.read(notificationServiceProvider);
          final widgets = ref.read(widgetServiceProvider);
          final lead = ref.read(reminderLeadMinutesProvider);
          var success = true;
          try {
            await notifications.updateLiveClassOngoingNotification(
              current,
              use24h: use24h,
            );
          } catch (error, stack) {
            success = false;
            AppErrors.log('Live notification update', error, stack);
          }
          if (disposed) return;
          try {
            await widgets.syncWidgetState(
              state,
              entries: entries,
              use24h: use24h,
              reminderLeadMinutes: lead,
            );
          } catch (error, stack) {
            success = false;
            AppErrors.log('Live widget update', error, stack);
            if (!disposed)
              ref.read(widgetSyncErrorProvider.notifier).state =
                  'Home widgets could not refresh.';
          }
          if (!disposed && success)
            ref.read(_lastLiveSyncKeyProvider.notifier).state = key;
        });
      }

      return AsyncValue.data(state);
    },
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
  );
});

/// Convenience: current event (nullable).
final currentEventProvider = Provider<AsyncValue<ScheduleEntry?>>((ref) {
  return ref.watch(scheduleStateProvider).whenData((s) => s.currentEvent);
});

/// Convenience: next event (nullable).
final nextEventProvider = Provider<AsyncValue<ScheduleEntry?>>((ref) {
  return ref.watch(scheduleStateProvider).whenData((s) => s.nextEvent);
});

/// Convenience: today's events list.
final todayEventsProvider = Provider<AsyncValue<List<ScheduleEntry>>>((ref) {
  return ref.watch(scheduleStateProvider).whenData((s) => s.todayEvents);
});

/// Convenience: day stats.
final dayStatsProvider = Provider<AsyncValue<DayStats>>((ref) {
  return ref.watch(scheduleStateProvider).whenData((s) => s.dayStats);
});

/// Convenience: conflicts.
final conflictsProvider = Provider<AsyncValue<List<ScheduleConflict>>>((ref) {
  return ref.watch(scheduleStateProvider).whenData((s) => s.conflicts);
});

/// Convenience: free time slots.
final freeTimeSlotsProvider = Provider<AsyncValue<List<FreeTimeSlot>>>((ref) {
  return ref.watch(scheduleStateProvider).whenData((s) => s.freeTimeSlots);
});

/// Listens to entries and preferences to sync native widgets/notifications.
/// We don't watch scheduleStateProvider directly because it updates every 15 seconds (ticks).
final nativeSyncProvider = Provider<void>((ref) {
  final entriesAsync = ref.watch(allActiveEntriesProvider);
  final prefsAsync = ref.watch(preferencesProvider);
  final use24h = ref.watch(use24hProvider);
  ref.watch(classRemindersEnabledProvider);
  ref.watch(reminderLeadMinutesProvider);
  final digest = ref.watch(dailyDigestEnabledProvider);
  final assignments = ref.watch(assignmentsProvider);
  final assignmentsReady = ref.read(assignmentsProvider.notifier).hasLoaded;
  var disposed = false;
  ref.onDispose(() => disposed = true);

  // We combine both. If entries or preferences change, we resync.
  if (entriesAsync.hasValue && prefsAsync.hasValue) {
    final entries = entriesAsync.value!;
    final now = DateTime.now();
    final engine = ref.read(scheduleEngineProvider);
    final state = engine.computeState(now, entries);

    Future.microtask(() async {
      if (disposed) return;
      final notificationService = ref.read(notificationServiceProvider);
      final widgetService = ref.read(widgetServiceProvider);
      final lead = ref.read(reminderLeadMinutesProvider);
      try {
        await notificationService.syncNotifications(state, entries: entries);
        if (disposed) return;
        if (assignmentsReady)
          await notificationService.syncDeadlineNotifications(assignments);
        if (disposed) return;
        await notificationService.scheduleDailyDigest(
          enabled: digest,
          todayEvents: entries,
        );
        if (!disposed) ref.read(nativeSyncErrorProvider.notifier).state = null;
      } catch (error, stack) {
        AppErrors.log('Synchronize notifications', error, stack);
        if (!disposed)
          ref.read(nativeSyncErrorProvider.notifier).state =
              'Some reminders could not be scheduled. Check notification and alarm permissions, then try again.';
      }
      if (disposed) return;
      var widgetFailed = false;
      try {
        await widgetService.syncWidgetState(
          state,
          entries: entries,
          use24h: use24h,
          reminderLeadMinutes: lead,
        );
      } catch (error, stack) {
        widgetFailed = true;
        AppErrors.log('Synchronize schedule widgets', error, stack);
      }
      if (disposed) return;
      if (assignmentsReady) {
        try {
          await widgetService.syncDeadlinesWidget(assignments, use24h: use24h);
        } catch (error, stack) {
          widgetFailed = true;
          AppErrors.log('Synchronize deadline widget', error, stack);
        }
      }
      if (!disposed)
        ref.read(widgetSyncErrorProvider.notifier).state = widgetFailed
            ? 'Home widgets could not refresh.'
            : null;
    });
  }
});

final nativeSyncErrorProvider = StateProvider<String?>((ref) => null);

final widgetSyncErrorProvider = StateProvider<String?>((ref) => null);
