import 'dart:convert';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/data/database/daos/study_session_dao.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/onboarding_provider.dart';
import 'package:isked/providers/study_timer_provider.dart';
import 'package:isked/services/audio_alarm_service.dart';
import 'package:isked/services/notification_service.dart';

class SilentAlarm extends AudioAlarmService {
  @override
  Future<void> stopAlarm() async {}
  @override
  Future<void> playTimerAlarm({String title = '', String body = ''}) async {}
}

class SilentNotifications extends NotificationService {
  SilentNotifications(super.ref);
  @override
  Future<void> cancelStudyTimerAlarm() async {}
  @override
  Future<void> cancelStudyTimerOngoingNotification() async {}
  @override
  Future<void> scheduleStudyTimerAlarm({
    required DateTime scheduledAt,
    required String title,
    required String body,
  }) async {}
  @override
  Future<void> updateStudyTimerOngoingNotification({
    required DateTime endAt,
    required String subject,
    required bool isBreak,
    required bool isStopwatch,
    DateTime? stopwatchStartedAt,
  }) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late SharedPreferences prefs;
  late ProviderContainer container;

  ProviderContainer open() => ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      sharedPreferencesProvider.overrideWithValue(prefs),
      audioAlarmServiceProvider.overrideWithValue(SilentAlarm()),
      notificationServiceProvider.overrideWith(
        (ref) => SilentNotifications(ref),
      ),
    ],
  );

  Map<String, Object?> snapshot({
    String status = 'running',
    String mode = 'pomodoro25',
    DateTime? endAt,
  }) => {
    'version': 1,
    'id': 'synthetic-session',
    'mode': mode,
    'status': status,
    'subject': 'Synthetic class',
    'courseCode': null,
    'entryId': null,
    'targetSeconds': 1500,
    'remainingSeconds': 1200,
    'elapsedSeconds': 120,
    'endAt': (endAt ?? DateTime.now().add(const Duration(minutes: 20)))
        .toIso8601String(),
    'startedAt': DateTime.now()
        .subtract(const Duration(minutes: 2))
        .toIso8601String(),
    'isSavingSession': false,
    'sessionSaveFailed': false,
  };

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = open();
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test(
    'restart restores running countdown subject and remaining wall time',
    () async {
      await prefs.setString('active_study_timer', jsonEncode(snapshot()));
      final timer = container.read(studyTimerProvider);
      expect(timer.status, StudyTimerStatus.running);
      expect(timer.selectedSubject, 'Synthetic class');
      expect(timer.remainingSeconds, inInclusiveRange(1198, 1200));
    },
  );

  test(
    'restart preserves paused timer and resume keeps its session identity',
    () async {
      await prefs.setString(
        'active_study_timer',
        jsonEncode(snapshot(status: 'paused')),
      );
      final notifier = container.read(studyTimerProvider.notifier);
      expect(notifier.state.status, StudyTimerStatus.paused);
      expect(notifier.state.remainingSeconds, 1200);
      notifier.start();
      notifier.pause();
      await notifier.endEarlyAndSave();
      final rows = await db.select(db.studySessions).get();
      expect(rows.single.id, 'synthetic-session');
      expect(rows.single.durationMinutes, 5);
    },
  );

  test(
    'expired countdown recovers one completed history record across restarts',
    () async {
      final endedAt = DateTime(2026, 11, 1, 23, 59);
      await prefs.setString(
        'active_study_timer',
        jsonEncode(snapshot(endAt: endedAt)),
      );
      container.read(studyTimerProvider);
      final rows = await db
          .select(db.studySessions)
          .watch()
          .firstWhere((rows) => rows.isNotEmpty)
          .timeout(const Duration(seconds: 2));
      expect(rows.single.id, 'synthetic-session');
      expect(rows.single.durationMinutes, 25);
      expect(rows.single.completedAt, endedAt);
      container.dispose();
      container = open();
      container.read(studyTimerProvider);
      expect((await db.select(db.studySessions).get()).length, 1);
    },
  );

  test(
    'restart recovers elapsed stopwatch and persists pause and reset',
    () async {
      await prefs.setString(
        'active_study_timer',
        jsonEncode(snapshot(mode: 'stopwatch')),
      );
      final notifier = container.read(studyTimerProvider.notifier);
      expect(notifier.state.elapsedSeconds, inInclusiveRange(120, 122));
      notifier.pause();
      container.dispose();
      container = open();
      final restored = container.read(studyTimerProvider.notifier);
      expect(restored.state.status, StudyTimerStatus.paused);
      expect(restored.state.elapsedSeconds, inInclusiveRange(120, 122));
      restored.reset();
      expect(prefs.getString('active_study_timer'), isNull);
    },
  );

  test(
    'interrupted completion retries using the original history ID',
    () async {
      final saved = snapshot(status: 'completed')..['isSavingSession'] = true;
      await prefs.setString('active_study_timer', jsonEncode(saved));
      container.read(studyTimerProvider);
      final rows = await db
          .select(db.studySessions)
          .watch()
          .firstWhere((rows) => rows.isNotEmpty)
          .timeout(const Duration(seconds: 2));
      expect(rows.single.id, 'synthetic-session');
      expect(rows.single.durationMinutes, 25);
    },
  );

  test(
    'invalid persisted timer does not start a session or write history',
    () async {
      await prefs.setString('active_study_timer', '{broken');
      expect(
        container.read(studyTimerProvider).status,
        StudyTimerStatus.initial,
      );
      expect(await db.select(db.studySessions).get(), isEmpty);
    },
  );

  test(
    'interrupted break completion never creates a study history row',
    () async {
      final saved = snapshot(status: 'completed', mode: 'shortBreak5')
        ..['isSavingSession'] = true
        ..['targetSeconds'] = 300
        ..['remainingSeconds'] = 0;
      await prefs.setString('active_study_timer', jsonEncode(saved));
      final notifier = container.read(studyTimerProvider.notifier);
      await notifier.retryCompletedSession();
      expect(await db.select(db.studySessions).get(), isEmpty);
    },
  );

  test(
    'countdown start pause resume and completion use actual elapsed time',
    () async {
      var now = DateTime(2026, 11, 2, 8);
      final timer = StudyTimerNotifier(
        StudySessionDao(db),
        SilentAlarm(),
        container.read(notificationServiceProvider),
        prefs,
        clock: () => now,
      );
      addTearDown(timer.dispose);
      timer.setCustomMinutes(1);
      timer.start();
      now = now.add(const Duration(seconds: 20));
      timer.pause();
      expect(timer.state.remainingSeconds, 40);
      now = now.add(const Duration(minutes: 5));
      timer.start();
      now = now.add(const Duration(seconds: 40));
      await timer.synchronize();
      expect(timer.state.status, StudyTimerStatus.completed);
      expect(
        (await db.select(db.studySessions).get()).single.durationMinutes,
        1,
      );
    },
  );

  test(
    'failed completion survives restart and retries without duplicate history',
    () async {
      var now = DateTime(2026, 11, 2, 8);
      await db.customStatement(
        "CREATE TRIGGER fail_study_session BEFORE INSERT ON study_sessions BEGIN SELECT RAISE(FAIL, 'synthetic write failure'); END",
      );
      final timer = StudyTimerNotifier(
        StudySessionDao(db),
        SilentAlarm(),
        container.read(notificationServiceProvider),
        prefs,
        clock: () => now,
      );
      timer.setCustomMinutes(1);
      timer.start();
      now = now.add(const Duration(minutes: 1));
      await timer.synchronize();
      expect(timer.state.sessionSaveFailed, isTrue);
      final id =
          (jsonDecode(prefs.getString('active_study_timer')!) as Map)['id'];
      timer.dispose();
      await db.customStatement('DROP TRIGGER fail_study_session');
      final restored = container.read(studyTimerProvider.notifier);
      final rows = await db
          .select(db.studySessions)
          .watch()
          .firstWhere((rows) => rows.isNotEmpty)
          .timeout(const Duration(seconds: 2));
      expect(rows.single.id, id);
      await restored.retryCompletedSession();
      expect((await db.select(db.studySessions).get()).length, 1);
    },
  );

  test('restore lock prevents starting a new timer until restore ends', () {
    final timer = container.read(studyTimerProvider.notifier);
    timer.beginBackupRestore();
    timer.start();
    expect(timer.state.status, StudyTimerStatus.initial);
    timer.endBackupRestore();
    timer.start();
    expect(timer.state.status, StudyTimerStatus.running);
  });
}
