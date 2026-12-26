import 'package:isked/providers/engine_providers.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'package:isked/services/widget_service.dart';
import 'dart:convert';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:isked/data/database/app_database.dart';
import 'package:isked/data/models/assignment_model.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/domain/engine/schedule_engine.dart';
import 'package:isked/services/notification_schedule.dart';
import 'package:isked/services/notification_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final pending = <int, Map<dynamic, dynamic>>{};
  final calls = <MethodCall>[];
  late AppDatabase db;
  late ProviderContainer container;
  late NotificationService service;
  final now = DateTime.utc(2030, 10, 6, 14); // Sunday 22:00 Manila
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'class_reminders_enabled': true,
      'reminder_lead_minutes': 15,
      'daily_digest_enabled': false,
    });
    pending.clear();
    calls.clear();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          switch (call.method) {
            case 'initialize':
              return true;
            case 'getNotificationAppLaunchDetails':
              return {'notificationLaunchedApp': false};
            case 'pendingNotificationRequests':
              return pending.entries
                  .map(
                    (e) => {
                      'id': e.key,
                      'title': e.value['title'],
                      'body': e.value['body'],
                      'payload': e.value['payload'],
                    },
                  )
                  .toList();
            case 'zonedSchedule':
              final data = call.arguments as Map<dynamic, dynamic>;
              pending[data['id'] as int] = data;
              return null;
            case 'cancel':
              pending.remove((call.arguments as Map)['id']);
              return null;
            default:
              return null;
          }
        });
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        widgetServiceProvider.overrideWithValue(_NoopWidgetService()),
        notificationServiceProvider.overrideWith(
          (ref) => NotificationService(
            ref,
            timeZoneLoader: () async => 'Asia/Manila',
            clock: () => now,
          ),
        ),
      ],
    );
    service = container.read(notificationServiceProvider);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
    debugDefaultTargetPlatformOverride = null;
  });
  ScheduleEntry entry(String id, {String start = '08:00'}) => ScheduleEntry(
    id: id,
    scheduleId: 'schedule',
    title: 'Math',
    dayOfWeek: 1,
    startTime: start,
    endTime: '10:00',
    category: 'class',
    color: 0,
    isAllDay: false,
    createdAt: now,
    updatedAt: now,
  );
  AssignmentItem assignment({bool completed = false, DateTime? due}) =>
      AssignmentItem(
        id: 'essay',
        title: 'Essay',
        dueDate: due ?? now.add(const Duration(days: 1)),
        type: AssignmentType.assignment,
        isCompleted: completed,
      );

  test('class reminder uses local zone and selected lead', () async {
    await service.syncNotifications(
      const ScheduleState(),
      entries: [entry('math')],
    );
    final alarm = pending.values.single;
    expect(alarm['timeZoneName'], 'Asia/Manila');
    expect(alarm['scheduledDateTime'], '2030-10-07T07:45:00');
    expect(alarm['body'], 'Starts in 15 minutes');
  });
  test('lead crossing midnight belongs to previous day', () async {
    await (await SharedPreferences.getInstance()).setInt(
      'reminder_lead_minutes',
      30,
    );
    await service.syncNotifications(
      const ScheduleState(),
      entries: [entry('math', start: '00:10')],
    );
    expect(pending.values.single['scheduledDateTime'], '2030-10-06T23:40:00');
  });
  test(
    'past advance alert moves to next week using calendar arithmetic',
    () async {
      await service.initialize();
      final date = NotificationSchedule.nextReminder(
        now: tz.TZDateTime(tz.local, 2026, 10, 5, 7, 50),
        weekday: 1,
        startTime: '08:00',
        leadMinutes: 15,
      );
      expect(date.day, 12);
      expect(date.hour, 7);
      expect(date.minute, 45);
    },
  );
  test('restart and deleted class remove old native alarm', () async {
    await service.syncNotifications(
      const ScheduleState(),
      entries: [entry('math')],
    );
    container.dispose();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        widgetServiceProvider.overrideWithValue(_NoopWidgetService()),
        notificationServiceProvider.overrideWith(
          (ref) => NotificationService(
            ref,
            timeZoneLoader: () async => 'Asia/Manila',
            clock: () => now,
          ),
        ),
      ],
    );
    service = container.read(notificationServiceProvider);
    await service.syncNotifications(const ScheduleState(), entries: []);
    expect(pending, isEmpty);
  });
  test(
    'lead changes replace prior alarm and disabling preserves other features',
    () async {
      await service.syncNotifications(
        const ScheduleState(),
        entries: [entry('math')],
      );
      await service.syncDeadlineNotifications([assignment()]);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('reminder_lead_minutes', 60);
      await service.syncNotifications(
        const ScheduleState(),
        entries: [entry('math')],
      );
      expect(
        pending.values.where((e) => (e['id'] as int) < 50000),
        hasLength(1),
      );
      expect(
        pending.values.firstWhere((e) => (e['id'] as int) < 50000)['body'],
        'Starts in 60 minutes',
      );
      pending[777001] = {'title': 'Timer'};
      await prefs.setBool('class_reminders_enabled', false);
      await service.syncNotifications(
        const ScheduleState(),
        entries: [entry('math')],
      );
      expect(pending.keys.where((id) => id < 50000), isEmpty);
      expect(
        pending.keys.where((id) => id >= 50000 && id <= 149999),
        hasLength(2),
      );
      expect(pending.containsKey(777001), isTrue);
    },
  );
  test('completed and deleted deadlines cancel both alarms', () async {
    await service.syncDeadlineNotifications([assignment()]);
    expect(pending, hasLength(2));
    await service.syncDeadlineNotifications([assignment(completed: true)]);
    expect(pending, isEmpty);
    await service.syncDeadlineNotifications([assignment()]);
    await service.syncDeadlineNotifications([]);
    expect(pending, isEmpty);
  });
  test(
    'moving due time inside two hours removes previous advance alarm',
    () async {
      await service.syncDeadlineNotifications([assignment()]);
      await service.syncDeadlineNotifications([
        assignment(due: now.add(const Duration(minutes: 30))),
      ]);
      expect(pending, hasLength(1));
      expect(pending.keys.single, inInclusiveRange(50000, 99999));
    },
  );
  test('IDs are unique and stable for many class reminders', () async {
    final entries = List.generate(300, (i) => entry('course-$i'));
    await service.syncNotifications(const ScheduleState(), entries: entries);
    expect(pending, hasLength(300));
    final ids = pending.keys.toSet();
    await service.syncNotifications(
      const ScheduleState(),
      entries: entries.reversed.toList(),
    );
    expect(pending.keys.toSet(), ids);
  });
  test('daily digest schedules correct count for each weekday', () async {
    await (await SharedPreferences.getInstance()).setBool(
      'daily_digest_enabled',
      true,
    );
    await service.scheduleDailyDigest(
      enabled: true,
      todayEvents: [entry('math')],
    );
    expect(pending, hasLength(7));
    final monday = pending.values.singleWhere(
      (e) => DateTime.parse(e['scheduledDateTime'] as String).weekday == 1,
    );
    final tuesday = pending.values.singleWhere(
      (e) => DateTime.parse(e['scheduledDateTime'] as String).weekday == 2,
    );
    expect(monday['body'], 'You have 1 class scheduled for today.');
    expect(tuesday['body'], contains('No classes'));
  });
  test(
    'background attendance is idempotent and snooze creates actual alarm',
    () async {
      await db
          .into(db.schedules)
          .insert(SchedulesCompanion.insert(id: 'schedule', title: 'Schedule'));
      await db
          .into(db.scheduleEntries)
          .insert(
            ScheduleEntriesCompanion.insert(
              id: 'math',
              scheduleId: 'schedule',
              title: 'Math',
              dayOfWeek: 1,
              startTime: '00:10',
              endTime: '01:00',
            ),
          );
      final payload = jsonEncode({'kind': 'class', 'id': 'math'});
      final attend = NotificationResponse(
        notificationResponseType:
            NotificationResponseType.selectedNotificationAction,
        actionId: 'action_attend',
        payload: payload,
      );
      await service.handleAction(attend, background: true);
      await service.handleAction(attend, background: true);
      final logs = await db.select(db.attendanceLogs).get();
      expect(logs, hasLength(1));
      expect(logs.single.date, '2030-10-07');
      await service.handleAction(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotificationAction,
          actionId: 'action_snooze',
          payload: payload,
        ),
        background: true,
      );
      expect(pending.keys.single, inInclusiveRange(150010, 199999));
      expect(pending.values.single['scheduledDateTime'], '2030-10-06T22:10:00');
    },
  );
  test(
    'active sync listener reacts to database edits and reminder settings',
    () async {
      final listener = container.listen(
        nativeSyncProvider,
        (_, _) {},
        fireImmediately: true,
      );
      Future<void> until(bool Function() ready) async {
        for (var i = 0; i < 200 && !ready(); i++) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
        expect(ready(), isTrue);
      }

      await db
          .into(db.schedules)
          .insert(SchedulesCompanion.insert(id: 'schedule', title: 'Schedule'));
      await db
          .into(db.scheduleEntries)
          .insert(
            ScheduleEntriesCompanion.insert(
              id: 'math',
              scheduleId: 'schedule',
              title: 'Math',
              dayOfWeek: 1,
              startTime: '08:00',
              endTime: '10:00',
            ),
          );
      await until(
        () => pending.values.any((a) => a['body'] == 'Starts in 15 minutes'),
      );
      await container.read(reminderLeadMinutesProvider.notifier).setMinutes(30);
      await until(
        () => pending.values.any((a) => a['body'] == 'Starts in 30 minutes'),
      );
      await db.delete(db.scheduleEntries).go();
      await until(() => pending.keys.where((id) => id < 50000).isEmpty);
      listener.close();
    },
  );
  test(
    'attendance dates handle delayed midnight actions and reject stale days',
    () {
      expect(
        NotificationSchedule.attendanceDate(DateTime(2030, 10, 8, 0, 5), 1),
        DateTime(2030, 10, 7),
      );
      expect(
        NotificationSchedule.attendanceDate(DateTime(2030, 10, 6, 23, 40), 1),
        DateTime(2030, 10, 7),
      );
      expect(
        NotificationSchedule.attendanceDate(DateTime(2030, 10, 10), 1),
        isNull,
      );
    },
  );
  test('invalid entries are not scheduled', () async {
    await service.syncNotifications(
      const ScheduleState(),
      entries: [entry('invalid', start: '08:99')],
    );
    expect(pending, isEmpty);
  });
}

class _NoopWidgetService extends WidgetService {
  @override
  Future<void> syncWidgetState(
    ScheduleState state, {
    List<ScheduleEntry> entries = const [],
    bool use24h = false,
    int reminderLeadMinutes = 15,
  }) async {}
  @override
  Future<void> syncDeadlinesWidget(
    List<AssignmentItem> assignments, {
    bool use24h = false,
  }) async {}
}
