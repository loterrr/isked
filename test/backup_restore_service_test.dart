import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' as drift;
import 'package:crypto/crypto.dart' as crypto;
import 'package:encrypt/encrypt.dart' as enc;
import 'package:pointycastle/key_derivators/api.dart';
import 'package:pointycastle/key_derivators/pbkdf2.dart';
import 'package:pointycastle/macs/hmac.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/onboarding_provider.dart';
import 'package:isked/services/backup_restore_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late ProviderContainer container;
  late BackupRestoreService backupService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    final prefs = await SharedPreferences.getInstance();

    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );
    backupService = container.read(backupRestoreServiceProvider);
  });

  tearDown(() async {
    await db.close();
    container.dispose();
  });

  test(
    'Legacy duplicate attendance survives consolidation and encrypted backup roundtrip',
    () async {
      final payload = {
        'schemaVersion': 1,
        'app': 'iSked',
        'exportedAt': '2026-11-02T08:00:00',
        'data': {
          'schedules': [
            {'id': 'schedule', 'title': 'Synthetic schedule'},
          ],
          'scheduleEntries': [
            {
              'id': 'entry',
              'scheduleId': 'schedule',
              'title': 'Synthetic class',
              'dayOfWeek': 1,
              'startTime': '08:00',
              'endTime': '09:00',
            },
          ],
          'attendanceLogs': [
            {
              'id': 'older',
              'entryId': 'entry',
              'date': '2026-11-02',
              'status': 'absent',
              'notes': 'Keep older note',
              'createdAt': '2026-11-02T08:00:00',
            },
            {
              'id': 'newer',
              'entryId': 'entry',
              'date': '2026-11-02',
              'status': 'attended',
              'notes': 'Keep newer note',
              'createdAt': '2026-11-02T09:00:00',
            },
          ],
        },
      };
      const password = 'SyntheticArchivePassword';
      final legacy = await _createEncryptedBackupFile(
        payload,
        password,
        Directory.systemTemp,
      );
      addTearDown(() => File(legacy).delete());
      await backupService.restoreFromBackup(legacy, password);
      expect((await db.attendanceLogs.select().get()).single.id, 'newer');
      expect(
        (await db.customSelect('SELECT * FROM attendance_log_duplicates').get())
            .single
            .read<String>('notes'),
        'Keep older note',
      );
      final exported = await backupService.exportEncryptedBackup(
        password,
        outputDirectory: Directory.systemTemp,
      );
      addTearDown(() => File(exported).delete());
      await db.customStatement('DELETE FROM attendance_log_duplicates');
      await backupService.restoreFromBackup(exported, password);
      expect((await db.attendanceLogs.select().get()).single.id, 'newer');
      expect(
        (await db.customSelect('SELECT * FROM attendance_log_duplicates').get())
            .single
            .read<String>('notes'),
        'Keep older note',
      );
    },
  );

  test(
    'Restore rejects paused timer before replacing academic records',
    () async {
      final password = 'SyntheticTestPassword';
      final path = await backupService.exportEncryptedBackup(
        password,
        outputDirectory: Directory.systemTemp,
      );
      addTearDown(() => File(path).delete());
      await db.schedules.insertOne(
        SchedulesCompanion.insert(id: 'keep', title: 'Keep this schedule'),
      );
      await (await SharedPreferences.getInstance()).setString(
        'active_study_timer',
        jsonEncode({
          'version': 1,
          'id': 'paused-session',
          'mode': 'pomodoro25',
          'status': 'paused',
          'subject': 'Synthetic class',
          'targetSeconds': 1500,
          'remainingSeconds': 1200,
          'elapsedSeconds': 0,
          'isSavingSession': false,
          'sessionSaveFailed': false,
        }),
      );
      await expectLater(
        backupService.restoreFromBackup(path, password),
        throwsA(anything),
      );
      expect((await db.schedules.select().get()).single.id, 'keep');
    },
  );

  test(
    'Export, inspect, and restore roundtrip with AES-256 PBKDF2 encryption',
    () async {
      // 1. Populate test data
      await db.schedules.insertOne(
        SchedulesCompanion.insert(
          id: 'sched-1',
          title: 'Fall 2026',
          academicYear: const drift.Value('2026-2027'),
          term: const drift.Value('1st Semester'),
        ),
      );

      await db.scheduleEntries.insertOne(
        ScheduleEntriesCompanion.insert(
          id: 'entry-1',
          scheduleId: 'sched-1',
          title: 'Operating Systems',
          dayOfWeek: 1,
          startTime: '08:30',
          endTime: '10:00',
          location: const drift.Value('Room 301'),
        ),
      );

      await db.grades.insertOne(
        GradesCompanion.insert(
          id: 'grade-1',
          subjectTitle: 'Operating Systems',
          grade: 1.25,
          units: const drift.Value(3.0),
        ),
      );

      await db.assignments.insertOne(
        AssignmentsCompanion.insert(
          id: 'assign-1',
          title: 'Kernel Lab 1',
          dueDate: DateTime.now().add(const Duration(days: 3)),
        ),
      );

      await db.studySessions.insertOne(
        StudySessionsCompanion.insert(
          id: 'session-1',
          subjectTitle: 'Operating Systems',
          durationMinutes: 50,
        ),
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('class_reminders_enabled', false);
      await prefs.setInt('reminder_lead_minutes', 60);
      await prefs.setBool('daily_digest_enabled', true);
      await prefs.setBool('auto_mute_enabled', true);
      await prefs.setString('gpa_scale_type', 'percentage');
      // 2. Export Encrypted Backup
      final password = 'SuperSecretKey!2026';
      final backupPath = await backupService.exportEncryptedBackup(
        password,
        outputDirectory: Directory.systemTemp,
      );
      expect(File(backupPath).existsSync(), isTrue);

      // 3. Inspect backup summary
      final summary = await backupService.inspectBackupFile(
        backupPath,
        password,
      );
      expect(summary.schedulesCount, 1);
      expect(summary.classesCount, 1);
      expect(summary.gradesCount, 1);
      expect(summary.assignmentsCount, 1);
      expect(summary.studySessionsCount, 1);

      // 4. Verify wrong password throws InvalidBackupPassphraseException
      expect(
        () => backupService.inspectBackupFile(backupPath, 'WrongPassword'),
        throwsA(isA<InvalidBackupPassphraseException>()),
      );

      // 5. Clear DB and restore
      await db.studySessions.deleteAll();
      await db.assignments.deleteAll();
      await db.grades.deleteAll();
      await db.scheduleEntries.deleteAll();
      await db.schedules.deleteAll();

      expect((await db.schedules.select().get()).length, 0);

      await prefs.setBool('class_reminders_enabled', true);
      await prefs.setInt('reminder_lead_minutes', 5);
      await prefs.setBool('daily_digest_enabled', false);
      await prefs.setBool('auto_mute_enabled', false);
      await prefs.setString('gpa_scale_type', 'philippine');
      await prefs.setBool('has_completed_onboarding', false);
      // Restore from backup
      await backupService.restoreFromBackup(backupPath, password);

      expect(prefs.getBool('class_reminders_enabled'), false);
      expect(prefs.getInt('reminder_lead_minutes'), 60);
      expect(prefs.getBool('daily_digest_enabled'), true);
      expect(prefs.getBool('auto_mute_enabled'), true);
      expect(prefs.getString('gpa_scale_type'), 'percentage');
      expect(prefs.getBool('has_completed_onboarding'), true);
      await File(backupPath).delete();
      // Verify restored records
      final restoredSchedules = await db.schedules.select().get();
      final restoredEntries = await db.scheduleEntries.select().get();
      final restoredGrades = await db.grades.select().get();
      final restoredAssignments = await db.assignments.select().get();
      final restoredSessions = await db.studySessions.select().get();

      expect(restoredSchedules.length, 1);
      expect(restoredSchedules.first.title, 'Fall 2026');
      expect(restoredEntries.length, 1);
      expect(restoredEntries.first.title, 'Operating Systems');
      expect(restoredGrades.length, 1);
      expect(restoredGrades.first.grade, 1.25);
      expect(restoredAssignments.length, 1);
      expect(restoredAssignments.first.title, 'Kernel Lab 1');
      expect(restoredSessions.length, 1);
      expect(restoredSessions.first.durationMinutes, 50);
    },
  );

  test(
    'Older schema v1 backup restores successfully with missing optional tables',
    () async {
      final olderPayload = {
        'schemaVersion': 1,
        'app': 'iSked',
        'appVersion': '1.0.0',
        'exportedAt': DateTime.now().toIso8601String(),
        'flags': {'hasCompletedTour': true},
        'operationalSettings': {
          'class_reminders_enabled': true,
          'reminder_lead_minutes': 15,
        },
        'data': {
          'schedules': [
            {
              'id': 'sched-v1',
              'title': 'Spring 2025',
              'academicYear': '2024-2025',
              'term': '2nd Semester',
              'isActive': true,
              'createdAt': '2025-01-10T08:00:00.000',
              'updatedAt': '2025-01-10T08:00:00.000',
            },
          ],
          'scheduleEntries': [
            {
              'id': 'entry-v1',
              'scheduleId': 'sched-v1',
              'title': 'Algorithms',
              'dayOfWeek': 2,
              'startTime': '10:00',
              'endTime': '11:30',
              'location': 'CS Lab 2',
              'category': 'lecture',
              'color': 0xFF2947C7,
              'isAllDay': false,
            },
          ],
          'imports': [],
          'userPreferences': [
            {
              'id': 1,
              'themeMode': 'dark',
              'timeFormat': '24h',
              'weekStartsMonday': true,
              'defaultScheduleView': 'week',
            },
          ],
        },
      };

      final password = 'PassphraseForV1!';
      final v1BackupPath = await _createEncryptedBackupFile(
        olderPayload,
        password,
        Directory.systemTemp,
      );

      // Inspect summary
      final summary = await backupService.inspectBackupFile(
        v1BackupPath,
        password,
      );
      expect(summary.schedulesCount, 1);
      expect(summary.classesCount, 1);
      expect(summary.gradesCount, 0);
      expect(summary.assignmentsCount, 0);
      expect(summary.studySessionsCount, 0);
      expect(summary.attendanceLogsCount, 0);

      // Restore
      await backupService.restoreFromBackup(v1BackupPath, password);

      final restoredSchedules = await db.schedules.select().get();
      final restoredEntries = await db.scheduleEntries.select().get();
      expect(restoredSchedules.length, 1);
      expect(restoredSchedules.first.id, 'sched-v1');
      expect(restoredSchedules.first.title, 'Spring 2025');
      expect(restoredEntries.length, 1);
      expect(restoredEntries.first.title, 'Algorithms');

      await File(v1BackupPath).delete();
    },
  );

  test(
    'Corrupted/invalid backup payload is rejected before modifying database rows',
    () async {
      // 1. Populate initial data
      await db.schedules.insertOne(
        SchedulesCompanion.insert(
          id: 'initial-sched',
          title: 'Initial Schedule Keep Me',
        ),
      );
      await db.scheduleEntries.insertOne(
        ScheduleEntriesCompanion.insert(
          id: 'initial-entry',
          scheduleId: 'initial-sched',
          title: 'Initial Class Keep Me',
          dayOfWeek: 3,
          startTime: '13:00',
          endTime: '14:30',
        ),
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('gpa_scale_type', 'philippine');

      // 2. Create invalid payload with foreign key mismatch (scheduleId does not exist in schedules table)
      final invalidPayload = {
        'schemaVersion': 5,
        'app': 'iSked',
        'appVersion': '1.0.0+1',
        'exportedAt': DateTime.now().toIso8601String(),
        'data': {
          'schedules': [
            {'id': 'sched-valid', 'title': 'Valid Schedule', 'isActive': true},
          ],
          'scheduleEntries': [
            {
              'id': 'entry-orphan',
              'scheduleId': 'non-existent-sched-id', // Invalid reference!
              'title': 'Orphan Class',
              'dayOfWeek': 1,
              'startTime': '09:00',
              'endTime': '10:00',
            },
          ],
          'imports': [],
          'userPreferences': [],
          'attendanceLogs': [],
          'assignments': [],
          'grades': [],
          'studySessions': [],
        },
      };

      final password = 'SafePassword123!';
      final invalidPath = await _createEncryptedBackupFile(
        invalidPayload,
        password,
        Directory.systemTemp,
      );

      // Restore should fail validation
      expect(
        () => backupService.restoreFromBackup(invalidPath, password),
        throwsA(isA<Exception>()),
      );

      // Verify original data is completely untouched
      final remainingSchedules = await db.schedules.select().get();
      final remainingEntries = await db.scheduleEntries.select().get();
      expect(remainingSchedules.length, 1);
      expect(remainingSchedules.first.title, 'Initial Schedule Keep Me');
      expect(remainingEntries.length, 1);
      expect(remainingEntries.first.title, 'Initial Class Keep Me');
      expect(prefs.getString('gpa_scale_type'), 'philippine');

      await File(invalidPath).delete();
    },
  );

  test(
    'Recovery backup snapshot is created and accessible via latestRecoveryBackup()',
    () async {
      await db.schedules.insertOne(
        SchedulesCompanion.insert(
          id: 'pre-restore-sched',
          title: 'Before Restore Sched',
        ),
      );

      final validPayload = {
        'schemaVersion': 5,
        'app': 'iSked',
        'appVersion': '1.0.0+1',
        'exportedAt': DateTime.now().toIso8601String(),
        'data': {
          'schedules': [
            {'id': 'new-sched', 'title': 'New Sched', 'isActive': true},
          ],
          'scheduleEntries': [
            {
              'id': 'new-entry',
              'scheduleId': 'new-sched',
              'title': 'New Class',
              'dayOfWeek': 4,
              'startTime': '11:00',
              'endTime': '12:00',
            },
          ],
          'imports': [],
          'userPreferences': [],
          'attendanceLogs': [],
          'assignments': [],
          'grades': [],
          'studySessions': [],
        },
      };

      final password = 'RestoreSecret2026!';
      final testBackupPath = await _createEncryptedBackupFile(
        validPayload,
        password,
        Directory.systemTemp,
      );

      // Performing restore should generate automatic pre-restore recovery snapshot
      final recoveryPath = await backupService.restoreFromBackup(
        testBackupPath,
        password,
      );
      expect(recoveryPath, isNotEmpty);
      expect(File(recoveryPath).existsSync(), isTrue);

      final latestPath = await backupService.latestRecoveryBackup();
      expect(latestPath, isNotNull);
      expect(File(latestPath!).existsSync(), isTrue);

      // Verify the recovery backup contains the pre-restore data ('Before Restore Sched')
      final recoverySummary = await backupService.inspectBackupFile(
        latestPath,
        password,
      );
      expect(recoverySummary.schedulesCount, 1);

      await File(testBackupPath).delete();
      await File(recoveryPath).delete();
    },
  );

  test(
    'Schema v7 round-trips OJT schedule metadata and shiftPatterns attendanceLogs',
    () async {
      await db.shiftPatterns.insertOne(
        ShiftPatternsCompanion.insert(
          id: 'sp-ojt-1',
          title: 'Hospital Shift',
          startDate: '2026-09-01',
          endDate: '2026-12-15',
          legendJson: jsonEncode([
            {
              'code': 'D',
              'label': 'DAY',
              'isOff': false,
              'startTime': '07:00',
              'endTime': '19:00',
              'color': '#BBF7D0',
            },
            {
              'code': 'X',
              'label': 'OFF',
              'isOff': true,
              'startTime': '',
              'endTime': '',
              'color': '#E2E8F0',
            },
          ]),
          patternJson: jsonEncode(['D', 'D', 'X', 'X']),
          attendanceLogsJson: drift.Value(
            jsonEncode({'2026-09-01': 'attended', '2026-09-02': 'absent'}),
          ),
        ),
      );
      await db.schedules.insertOne(
        SchedulesCompanion.insert(
          id: 'sched-ojt-1',
          title: 'Clinical OJT',
          scheduleType: const drift.Value('ojt'),
          ojtCompany: const drift.Value('Metro Medical Center'),
          ojtRole: const drift.Value('Student Nurse'),
          ojtSupervisor: const drift.Value('RN Santos'),
          ojtRequiredMinutes: const drift.Value(486 * 60),
          ojtCompletedOffsetMinutes: const drift.Value(600),
          ojtBreakMinutes: const drift.Value(60),
          ojtDutyMode: const drift.Value('rotating'),
          ojtShiftPatternId: const drift.Value('sp-ojt-1'),
        ),
      );

      const pw = 'OjtBackupPass7!';
      final path = await backupService.exportEncryptedBackup(
        pw,
        outputDirectory: Directory.systemTemp,
      );
      addTearDown(() => File(path).delete());

      await db.schedules.deleteAll();
      await db.shiftPatterns.deleteAll();

      await backupService.restoreFromBackup(path, pw);

      final restoredSched = (await db.schedules.select().get()).single;
      expect(restoredSched.scheduleType, 'ojt');
      expect(restoredSched.ojtCompany, 'Metro Medical Center');
      expect(restoredSched.ojtRequiredMinutes, 486 * 60);
      expect(restoredSched.ojtCompletedOffsetMinutes, 600);
      expect(restoredSched.ojtBreakMinutes, 60);
      expect(restoredSched.ojtDutyMode, 'rotating');
      expect(restoredSched.ojtShiftPatternId, 'sp-ojt-1');

      final restoredPattern = (await db.shiftPatterns.select().get()).single;
      expect(
        jsonDecode(restoredPattern.attendanceLogsJson),
        {'2026-09-01': 'attended', '2026-09-02': 'absent'},
      );
    },
  );
}

Future<String> _createEncryptedBackupFile(
  Map<String, dynamic> payload,
  String password,
  Directory targetDir,
) async {
  final salt = Uint8List(16);
  for (int i = 0; i < 16; i++) {
    salt[i] = (i * 7 + 3) % 256;
  }
  final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
    ..init(Pbkdf2Parameters(salt, 10000, 32));
  final derivedKeyBytes = derivator.process(
    Uint8List.fromList(utf8.encode(password)),
  );
  final key = enc.Key(derivedKeyBytes);
  final ivBytes = Uint8List(16);
  for (int i = 0; i < 16; i++) {
    ivBytes[i] = (i * 13 + 5) % 256;
  }
  final iv = enc.IV(ivBytes);

  final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
  final encrypted = encrypter.encrypt(jsonEncode(payload), iv: iv);

  final hmac = crypto.Hmac(crypto.sha256, derivedKeyBytes);
  final tagBytes = hmac.convert([
    ...salt,
    ...iv.bytes,
    ...encrypted.bytes,
  ]).bytes;

  final container = {
    'format': 'isked_encrypted_backup',
    'version': 1,
    'salt': base64Encode(salt),
    'iv': base64Encode(iv.bytes),
    'ciphertext': encrypted.base64,
    'tag': base64Encode(tagBytes),
  };

  final file = File(
    '${targetDir.path}/test_backup_${DateTime.now().microsecondsSinceEpoch}.isked',
  );
  await file.writeAsString(jsonEncode(container), flush: true);
  return file.path;
}
