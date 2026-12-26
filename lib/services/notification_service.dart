import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:async';
import 'dart:convert';
import 'dart:ui' show DartPluginRegistrant;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:isked/data/database/app_database.dart';
import 'package:isked/data/models/assignment_model.dart';
import 'package:isked/domain/engine/schedule_engine.dart';
import 'package:isked/domain/engine/schedule_validation.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/core/router/app_router.dart';
import 'package:isked/domain/engine/time_utils.dart';
import 'package:isked/services/notification_schedule.dart';
import 'package:isked/providers/schedule_providers.dart';
import 'package:isked/core/errors/app_errors.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(ref),
);

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) async {
  ProviderContainer? container;
  try {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    container = ProviderContainer(
      overrides: [
        notificationServiceProvider.overrideWith(
          (ref) => NotificationService(ref, processLaunch: false),
        ),
      ],
    );
    await container
        .read(notificationServiceProvider)
        .handleAction(response, background: true);
  } catch (e) {
    debugPrint('Background notification action failed: $e');
  } finally {
    container?.dispose();
  }
}

class ReminderDiagnostics {
  final DateTime? nextAt;
  final String? title;
  final int scheduledCount;
  final bool enabled;
  const ReminderDiagnostics({
    this.nextAt,
    this.title,
    required this.scheduledCount,
    required this.enabled,
  });
}

class NotificationService {
  final Ref _ref;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final Future<String> Function()? timeZoneLoader;
  final DateTime Function() clock;
  final bool processLaunch;
  bool _initialized = false;
  Future<void>? _initialization;
  Future<void> _queue = Future.value();
  static const _timezoneChannel = MethodChannel('com.isked.timezone');
  static const int _liveClassNotificationId = 999901;
  static const int dailyDigestNotificationId = 999999; // legacy digest

  NotificationService(
    this._ref, {
    this.timeZoneLoader,
    this.processLaunch = true,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  Future<void> initialize() async {
    if (kIsWeb) return;
    if (_initialized) return;
    await (_initialization ??= _initialize().whenComplete(
      () => _initialization = null,
    ));
  }

  Future<void> _initialize() async {
    tz.initializeTimeZones();
    await refreshTimeZone();
    final initialized = await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          notificationCategories: [
            DarwinNotificationCategory(
              'class_reminder_category',
              actions: [
                DarwinNotificationAction.plain(
                  'action_attend',
                  'Mark Attended',
                ),
                DarwinNotificationAction.plain('action_snooze', 'Snooze 10m'),
              ],
            ),
            DarwinNotificationCategory(
              'deadline_reminder_category',
              actions: [
                DarwinNotificationAction.plain(
                  'action_view',
                  'View Deadline',
                  options: {DarwinNotificationActionOption.foreground},
                ),
              ],
            ),
          ],
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        unawaited(
          handleAction(response).catchError((Object e) {
            debugPrint('Notification action failed: $e');
          }),
        );
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
    if (initialized == false) {
      throw StateError('Notification initialization failed');
    }
    if (!processLaunch) {
      _initialized = true;
      return;
    }
    final launch = await _plugin.getNotificationAppLaunchDetails();
    _initialized = true;
    if (launch?.didNotificationLaunchApp == true &&
        launch?.notificationResponse != null) {
      // Allow router and first frame to settle before handling cold-launch navigation.
      WidgetsBinding.instance.scheduleFrame();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(
          handleAction(launch!.notificationResponse!).catchError((Object e) {
            debugPrint('Notification launch action failed: $e');
          }),
        );
      });
    }
  }

  Future<void> refreshTimeZone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    String? name;
    if (timeZoneLoader != null) {
      name = await timeZoneLoader!();
    } else {
      try {
        name = await _timezoneChannel.invokeMethod<String>('getLocalTimezone');
      } on MissingPluginException {
        // Background isolates have no Activity channel; use the last device zone.
        name = prefs.getString('notification_device_timezone');
      }
    }
    if (name == null || name.isEmpty) {
      throw StateError('Device timezone is unavailable');
    }
    tz.setLocalLocation(tz.getLocation(name));
    await prefs.setString('notification_device_timezone', name);
  }

  Future<T> _serialize<T>(Future<T> Function() action) {
    if (kIsWeb) return action();
    final task = _queue.then((_) => action());
    _queue = task.then<void>((_) {}, onError: (Object e) {
      debugPrint('Notification synchronization failed: $e');
    });
    return task;
  }

  Future<Map<String, int>> _registry() async {
    final db = _ref.read(databaseProvider);
    await db.customStatement('PRAGMA busy_timeout = 5000');
    await db.customStatement(
      'CREATE TABLE IF NOT EXISTS notification_ids '
      '(key TEXT PRIMARY KEY, id INTEGER NOT NULL UNIQUE)',
    );
    final rows = await db
        .customSelect('SELECT key, id FROM notification_ids')
        .get();
    return {
      for (final row in rows) row.read<String>('key'): row.read<int>('id'),
    };
  }

  Future<int> _id(
    Map<String, int> registry,
    String key,
    int minimum,
    int maximum,
  ) async {
    final db = _ref.read(databaseProvider);
    // One write statement avoids read-to-write lock upgrades between engines.
    await db.customStatement(
      'INSERT OR IGNORE INTO notification_ids (key, id) '
      'SELECT ?, candidate FROM ('
      'SELECT ? AS candidate UNION SELECT id + 1 FROM notification_ids '
      'WHERE id >= ? AND id < ?) '
      'WHERE candidate <= ? AND NOT EXISTS '
      '(SELECT 1 FROM notification_ids WHERE id = candidate) '
      'ORDER BY candidate LIMIT 1',
      [key, minimum, minimum, maximum, maximum],
    );
    final row = await db
        .customSelect(
          'SELECT id FROM notification_ids WHERE key = ?',
          variables: [Variable(key)],
        )
        .getSingleOrNull();
    if (row == null) throw StateError('Notification ID capacity exceeded');
    final id = row.read<int>('id');
    registry[key] = id;
    return id;
  }

  Future<void> _reconcile(
    Map<String, int> registry,
    String prefix,
    Set<String> desired,
    int minimum,
    int maximum,
  ) async {
    final desiredIds = desired.map((key) => registry[key]!).toSet();
    final pending = await _plugin.pendingNotificationRequests();
    final obsolete = pending
        .where(
          (n) =>
              n.id >= minimum && n.id <= maximum && !desiredIds.contains(n.id),
        )
        .map((n) => n.id)
        .toSet();
    for (final key
        in registry.keys
            .where((k) => k.startsWith(prefix) && !desired.contains(k))
            .toList()) {
      obsolete.add(registry.remove(key)!);
    }
    for (final id in obsolete) {
      await _plugin.cancel(id: id);
    }
    if (obsolete.isNotEmpty) {
      await _ref
          .read(databaseProvider)
          .customStatement(
            'DELETE FROM notification_ids WHERE id IN (${List.filled(obsolete.length, '?').join(',')})',
            obsolete.toList(),
          );
    }
  }

  static const _classDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'isked_reminders',
      'Class Reminders',
      channelDescription: 'Notifications for upcoming classes',
      importance: Importance.max,
      priority: Priority.high,
      actions: [
        AndroidNotificationAction(
          'action_attend',
          'Mark Attended',
          showsUserInterface: false,
          cancelNotification: true,
        ),
        AndroidNotificationAction(
          'action_snooze',
          'Snooze 10m',
          showsUserInterface: false,
          cancelNotification: true,
        ),
      ],
    ),
    iOS: DarwinNotificationDetails(
      categoryIdentifier: 'class_reminder_category',
    ),
  );
  static const _deadlineDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'isked_deadlines',
      'Assignment & Exam Deadlines',
      channelDescription: 'Notifications for upcoming task deadlines',
      importance: Importance.max,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(
      categoryIdentifier: 'deadline_reminder_category',
    ),
  );

  Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime date,
    required NotificationDetails details,
    String? payload,
    DateTimeComponents? repeat,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: date,
        notificationDetails: details,
        payload: payload,
        matchDateTimeComponents: repeat,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } on PlatformException catch (e) {
      if (e.code != 'exact_alarms_not_permitted') rethrow;
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: '$body (delivery may be delayed by system settings)',
        scheduledDate: date,
        notificationDetails: details,
        payload: payload,
        matchDateTimeComponents: repeat,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<ReminderDiagnostics> reminderDiagnostics() => _serialize(() async {
    if (kIsWeb)
      return const ReminderDiagnostics(scheduledCount: 0, enabled: false);
    await initialize();
    await refreshTimeZone();
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final enabled = prefs.getBool('class_reminders_enabled') ?? true;
    final lead = prefs.getInt('reminder_lead_minutes') ?? 15;
    final entries = await _ref.read(allActiveEntriesProvider.future);
    final registry = await _registry();
    final pending = (await _plugin.pendingNotificationRequests())
        .map((n) => n.id)
        .toSet();
    DateTime? nextAt;
    String? title;
    var count = 0;
    if (enabled)
      for (final entry in entries) {
        if (!ScheduleValidation.validInterval(entry.startTime, entry.endTime) ||
            entry.dayOfWeek < 1 ||
            entry.dayOfWeek > 7)
          continue;
        if (!pending.contains(registry['class:${entry.id}:$lead'])) continue;
        count++;
        final date = NotificationSchedule.nextReminder(
          now: tz.TZDateTime.from(clock(), tz.local),
          weekday: entry.dayOfWeek,
          startTime: entry.startTime,
          leadMinutes: lead,
        );
        if (nextAt == null || date.isBefore(nextAt)) {
          nextAt = date;
          title = entry.title;
        }
      }
    return ReminderDiagnostics(
      nextAt: nextAt,
      title: title,
      scheduledCount: count,
      enabled: enabled,
    );
  });

  Future<void> scheduleTestReminder() => _serialize(() async {
    if (kIsWeb)
      throw const AppFailure('Notification tests require Android or iOS.');
    await initialize();
    if ((await permissionStatus()).enabled != true) {
      throw const AppFailure(
        'Allow notifications before sending a test reminder.',
      );
    }
    await refreshTimeZone();
    await _schedule(
      id: 999902,
      title: 'iSked reminder test',
      body: 'Your device delivered this scheduled reminder.',
      date: tz.TZDateTime.from(
        clock(),
        tz.local,
      ).add(const Duration(seconds: 10)),
      details: const NotificationDetails(
        android: AndroidNotificationDetails(
          'isked_reminders',
          'Class Reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      ),
    );
  });

  Future<void> cancelClassReminders() => _serialize(() async {
    if (kIsWeb) return;
    await initialize();
    final registry = await _registry();
    await _reconcile(registry, 'class:', {}, 0, 49999);
    await _reconcile(registry, 'snooze:', {}, 150010, 199999);
  });

  Future<void> syncNotifications(
    ScheduleState state, {
    List<ScheduleEntry>? entries,
  }) => _serialize(() async {
    if (kIsWeb) return;
    await initialize();
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final enabled = prefs.getBool('class_reminders_enabled') ?? true;
    final lead = prefs.getInt('reminder_lead_minutes') ?? 15;
    if (![5, 10, 15, 30, 60].contains(lead)) {
      throw ArgumentError('Invalid reminder lead');
    }
    final registry = await _registry();
    final desired = <String>{};
    final validEntries = (entries ?? state.todayEvents)
        .where(
          (entry) =>
              entry.dayOfWeek >= 1 &&
              entry.dayOfWeek <= 7 &&
              ScheduleValidation.validInterval(entry.startTime, entry.endTime),
        )
        .toList();
    if (enabled) {
      for (final entry in validEntries) {
        final key = 'class:${entry.id}:$lead';
        desired.add(key);
        await _id(registry, key, 0, 49999);
      }
    }
    await _reconcile(registry, 'class:', desired, 0, 49999);
    final activeIds = validEntries.map((e) => e.id).toSet();
    for (final alarm in await _plugin.pendingNotificationRequests()) {
      if (alarm.id < 150010 || alarm.id > 199999) continue;
      String? entryId;
      try {
        entryId = (jsonDecode(alarm.payload ?? '{}') as Map)['id'] as String?;
      } catch (_) {
        /* Malformed old snoozes must be removed. */
      }
      if (!enabled || !activeIds.contains(entryId)) {
        await _plugin.cancel(id: alarm.id);
        await _ref.read(databaseProvider).customStatement(
          'DELETE FROM notification_ids WHERE id = ?',
          [alarm.id],
        );
      }
    }
    if (!enabled) return;
    for (final entry in validEntries) {
      final date = NotificationSchedule.nextReminder(
        now: tz.TZDateTime.from(clock(), tz.local),
        weekday: entry.dayOfWeek,
        startTime: entry.startTime,
        leadMinutes: lead,
      );
      await _schedule(
        id: registry['class:${entry.id}:$lead']!,
        title: 'Upcoming: ${entry.title}',
        body:
            'Starts in $lead minutes${entry.location?.isNotEmpty == true ? ' @ ${entry.location}' : ''}',
        date: date,
        details: _classDetails,
        repeat: DateTimeComponents.dayOfWeekAndTime,
        payload: jsonEncode({
          'kind': 'class',
          'id': entry.id,
          'title': entry.title,
          'location': entry.location,
        }),
      );
    }
  });

  Future<void> syncDeadlineNotifications(
    List<AssignmentItem> assignments,
  ) => _serialize(() async {
    if (kIsWeb) return;
    await initialize();
    final now = clock();
    final registry = await _registry();
    final desired = <String>{};
    final pending = assignments
        .where((a) => !a.isCompleted && a.dueDate.isAfter(now))
        .toList();
    for (final item in pending) {
      final key = 'deadline:${item.id}:due';
      desired.add(key);
      await _id(registry, key, 50000, 99999);
      if (item.dueDate.subtract(const Duration(hours: 2)).isAfter(now)) {
        final advance = 'deadline:${item.id}:advance';
        desired.add(advance);
        await _id(registry, advance, 100000, 149999);
      }
    }
    await _reconcile(registry, 'deadline:', desired, 50000, 149999);
    for (final item in pending) {
      final payload = jsonEncode({'kind': 'deadline', 'id': item.id});
      for (final advance in [false, true]) {
        final key = 'deadline:${item.id}:${advance ? 'advance' : 'due'}';
        if (!desired.contains(key)) continue;
        await _schedule(
          id: registry[key]!,
          title:
              '${item.type.name.toUpperCase()} ${advance ? 'Due in 2 Hours' : 'Due Now'}: ${item.title}',
          body: item.subjectTitle?.isNotEmpty == true
              ? 'For ${item.subjectTitle}'
              : 'Check your deadline.',
          date: tz.TZDateTime.from(
            advance
                ? item.dueDate.subtract(const Duration(hours: 2))
                : item.dueDate,
            tz.local,
          ),
          details: _deadlineDetails,
          payload: payload,
        );
      }
    }
  });

  Future<void> scheduleDailyDigest({
    required bool enabled,
    required List<ScheduleEntry> todayEvents,
  }) => _serialize(() async {
    if (kIsWeb) return;
    await initialize();
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    enabled = prefs.getBool('daily_digest_enabled') ?? enabled;
    await _plugin.cancel(id: dailyDigestNotificationId);
    final registry = await _registry();
    final desired = <String>{};
    if (enabled) {
      for (var day = 1; day <= 7; day++) {
        final key = 'digest:$day';
        desired.add(key);
        await _id(registry, key, 150000, 150006);
      }
    }
    await _reconcile(registry, 'digest:', desired, 150000, 150006);
    if (!enabled) return;
    for (var day = 1; day <= 7; day++) {
      final count = todayEvents
          .where(
            (e) =>
                e.dayOfWeek == day &&
                ScheduleValidation.validInterval(e.startTime, e.endTime),
          )
          .length;
      await _schedule(
        id: registry['digest:$day']!,
        title: 'Daily Schedule Digest',
        body: count == 0
            ? 'No classes scheduled for today! Enjoy your day.'
            : 'You have $count ${count == 1 ? 'class' : 'classes'} scheduled for today.',
        date: NotificationSchedule.nextReminder(
          now: tz.TZDateTime.from(clock(), tz.local),
          weekday: day,
          startTime: '07:30',
          leadMinutes: 0,
        ),
        details: const NotificationDetails(
          android: AndroidNotificationDetails(
            'isked_daily_digest',
            'Daily Digest',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        repeat: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  });

  Future<void> handleAction(
    NotificationResponse response, {
    bool background = false,
  }) async {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;
    Map<String, dynamic> data;
    try {
      data = jsonDecode(payload) as Map<String, dynamic>;
    } on FormatException {
      final old = payload.split('|');
      data = {
        'kind': 'class',
        'id': old.first,
        'title': old.length > 1 ? old[1] : 'Class',
      };
    }
    if (data['kind'] == 'deadline') {
      if (!background) _ref.read(appRouterProvider).go('/');
      return;
    }
    final id = data['id'] as String?;
    if (id == null) return;
    final db = _ref.read(databaseProvider);
    final entry = await _ref.read(scheduleEntryDaoProvider).getById(id);
    if (entry == null) return;
    final schedule = await (db.select(
      db.schedules,
    )..where((s) => s.id.equals(entry.scheduleId))).getSingleOrNull();
    if (schedule?.isActive != true) return;
    if (response.actionId == 'action_attend') {
      await initialize();
      final now = tz.TZDateTime.from(clock(), tz.local);
      final date = NotificationSchedule.attendanceDate(now, entry.dayOfWeek);
      if (date == null) return;
      final dateText =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      await _ref.read(attendanceDaoProvider).markAttended(entry.id, dateText);
    } else if (response.actionId == 'action_snooze') {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      if (!(prefs.getBool('class_reminders_enabled') ?? true)) {
        return;
      }
      await _serialize(() async {
        await initialize();
        final registry = await _registry();
        final snoozeId = await _id(
          registry,
          'snooze:${entry.id}',
          150010,
          199999,
        );
        await _schedule(
          id: snoozeId,
          title: 'Snoozed: ${entry.title}',
          body: entry.location?.isNotEmpty == true
              ? 'Class reminder @ ${entry.location}'
              : 'Class reminder',
          date: tz.TZDateTime.from(
            clock().add(const Duration(minutes: 10)),
            tz.local,
          ),
          details: _classDetails,
          payload: payload,
        );
      });
    } else if (!background) {
      _ref.read(appRouterProvider).go('/event/${entry.id}');
    }
  }

  Future<void> requestPermissions() async {
    if (kIsWeb) return;
    await initialize();
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<({bool? enabled, bool? exact})> permissionStatus() async {
    await initialize();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return (
        enabled: await android.areNotificationsEnabled(),
        exact: await android.canScheduleExactNotifications(),
      );
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final status = await ios?.checkPermissions();
    return (enabled: status?.isEnabled, exact: null);
  }

  Future<void> requestAlarmPermission() async {
    await initialize();
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestExactAlarmsPermission();
  }

  Future<void> cancelAll() => _serialize(() async {
    if (kIsWeb) return;
    await initialize();
    await _plugin.cancelAll();
  });

  Future<void> updateLiveClassOngoingNotification(
    ScheduleEntry? currentClass, {
    bool use24h = false,
  }) => _serialize(() async {
    if (kIsWeb) return;
    await initialize();
    if (currentClass == null) {
      await _plugin.cancel(id: _liveClassNotificationId);
      return;
    }
    final endAt = TimeUtils.todayAt(currentClass.endTime, clock());
    final remaining = endAt.difference(clock()).inMilliseconds;
    if (remaining <= 0) {
      await _plugin.cancel(id: _liveClassNotificationId);
      return;
    }
    await _plugin.show(
      id: _liveClassNotificationId,
      title: 'LIVE: ${currentClass.title}',
      body: TimeUtils.formatTimeRange(
        currentClass.startTime,
        currentClass.endTime,
        use24h: use24h,
      ),
      payload: jsonEncode({'kind': 'class', 'id': currentClass.id}),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'isked_live_class',
          'Active Live Class',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          when: endAt.millisecondsSinceEpoch,
          usesChronometer: true,
          chronometerCountDown: true,
          timeoutAfter: remaining,
          playSound: false,
          enableVibration: false,
          actions: const [
            AndroidNotificationAction(
              'action_attend',
              'Mark Attended',
              showsUserInterface: false,
            ),
          ],
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: false,
          presentSound: false,
          presentBadge: false,
        ),
      ),
    );
  });

  Future<void> cancelLiveClassOngoingNotification() => _serialize(() async {
    if (kIsWeb) return;
    await initialize();
    await _plugin.cancel(id: _liveClassNotificationId);
  });

  Future<void> showTestNotification({
    String title = 'iSked Reminder Test',
    String body =
        'Notification permission works. Scheduled delivery also depends on system alarm settings.',
  }) async {
    if (kIsWeb) {
      throw UnsupportedError(
        'Device notifications require the Android or iOS app.',
      );
    }
    await requestPermissions();
    await _plugin.show(
      id: 888888,
      title: title,
      body: body,
      notificationDetails: _classDetails,
    );
  }

  static const int studyTimerNotificationId = 777001;

  /// Schedules an exact alarm notification when the focus/break timer ends while in background.
  Future<void> scheduleStudyTimerAlarm({
    required DateTime scheduledAt,
    required String title,
    required String body,
  }) => _serialize(() async {
    if (kIsWeb) return;
    try {
      await initialize();
      await _plugin.cancel(id: studyTimerNotificationId);
      await _schedule(
        id: studyTimerNotificationId,
        title: title,
        body: body,
        date: tz.TZDateTime.from(scheduledAt, tz.local),
        details: const NotificationDetails(
          android: AndroidNotificationDetails(
            'isked_timer_alarm',
            'Timer & Focus Alarm',
            channelDescription: 'High-priority alert when study timer finishes',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            category: AndroidNotificationCategory.alarm,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            interruptionLevel: InterruptionLevel.timeSensitive,
          ),
        ),
      );
    } catch (e) {
      debugPrint('NotificationService.scheduleStudyTimerAlarm error: $e');
      rethrow;
    }
  });

  /// Cancels any pending background timer completion alarm.
  Future<void> cancelStudyTimerAlarm() => _serialize(() async {
    if (kIsWeb) return;
    try {
      await initialize();
      await _plugin.cancel(id: studyTimerNotificationId);
    } catch (error) {
      debugPrint('Timer alarm cancellation failed: $error');
      rethrow;
    }
  });

  static const int _studyTimerOngoingNotificationId = 777002;

  /// Updates real-time ongoing countdown chronometer on the notification shade/lock screen.
  Future<void> updateStudyTimerOngoingNotification({
    required DateTime endAt,
    required String subject,
    required bool isBreak,
    required bool isStopwatch,
    DateTime? stopwatchStartedAt,
  }) => _serialize(() async {
    if (kIsWeb) return;
    try {
      await initialize();
      final remaining = endAt.difference(clock()).inMilliseconds;
      if (!isStopwatch && remaining <= 0) {
        await _plugin.cancel(id: _studyTimerOngoingNotificationId);
        return;
      }
      final androidDetails = AndroidNotificationDetails(
        'isked_timer_ongoing',
        'Active Focus Session',
        channelDescription:
            'Real-time countdown timer on lock screen during study sessions',
        importance: Importance.low,
        priority: Priority.low,
        timeoutAfter: isStopwatch ? null : remaining,
        ongoing: true,
        autoCancel: false,
        showWhen: true,
        when: isStopwatch
            ? (stopwatchStartedAt ?? clock()).millisecondsSinceEpoch
            : endAt.millisecondsSinceEpoch,
        usesChronometer: true,
        chronometerCountDown: !isStopwatch,
        subText: isBreak
            ? 'Break Time'
            : (isStopwatch ? 'Stopwatch' : 'Focus Session'),
        playSound: false,
        enableVibration: false,
        icon: '@mipmap/ic_launcher',
        category: AndroidNotificationCategory.progress,
      );

      final title = isBreak ? '☕ Break: $subject' : '🎯 Focusing: $subject';
      final body = isStopwatch
          ? 'Study session in progress'
          : 'Counting down in real time';

      await _plugin.show(
        id: _studyTimerOngoingNotificationId,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: androidDetails,
          iOS: const DarwinNotificationDetails(
            presentAlert: false,
            presentBadge: false,
            presentSound: false,
            interruptionLevel: InterruptionLevel.passive,
          ),
        ),
      );
    } catch (e) {
      debugPrint(
        'NotificationService.updateStudyTimerOngoingNotification error: $e',
      );
      rethrow;
    }
  });

  Future<void> cancelStudyTimerOngoingNotification() => _serialize(() async {
    if (kIsWeb) return;
    try {
      await initialize();
      await _plugin.cancel(id: _studyTimerOngoingNotificationId);
    } catch (error) {
      debugPrint('Timer card cancellation failed: $error');
      rethrow;
    }
  });
}
