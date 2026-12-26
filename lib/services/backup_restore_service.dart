import 'package:isked/core/errors/app_errors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:drift/drift.dart' as drift;
import 'package:crypto/crypto.dart' as crypto;
import 'package:encrypt/encrypt.dart' as enc;
import 'package:pointycastle/key_derivators/api.dart';
import 'package:pointycastle/key_derivators/pbkdf2.dart';
import 'package:pointycastle/macs/hmac.dart';
import 'package:pointycastle/digests/sha256.dart';

import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/shift_pattern_engine.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/onboarding_provider.dart';
import 'package:isked/providers/schedule_providers.dart';
import 'package:isked/providers/assignment_provider.dart';
import 'package:isked/providers/grade_provider.dart';
import 'package:isked/providers/study_timer_provider.dart';

final backupRestoreServiceProvider = Provider<BackupRestoreService>((ref) {
  return BackupRestoreService(ref);
});

class BackupSummary {
  final DateTime exportedAt;
  final int schedulesCount;
  final int classesCount;
  final int assignmentsCount;
  final int gradesCount;
  final int studySessionsCount;
  final int attendanceLogsCount;
  final String appVersion;

  const BackupSummary({
    required this.exportedAt,
    required this.schedulesCount,
    required this.classesCount,
    required this.assignmentsCount,
    required this.gradesCount,
    required this.studySessionsCount,
    required this.attendanceLogsCount,
    this.appVersion = '1.0.0+1',
  });
}

class InvalidBackupPassphraseException extends AppFailure {
  const InvalidBackupPassphraseException([
    String message = 'Incorrect password or corrupted backup file',
  ]) : super(message);
}

class BackupRestoreService {
  final Ref _ref;
  bool _restoring = false;

  BackupRestoreService(this._ref);

  static const _settingKeys = [
    'class_reminders_enabled',
    'reminder_lead_minutes',
    'daily_digest_enabled',
    'auto_mute_enabled',
    'gpa_scale_type',
  ];

  static const int _pbkdf2Iterations = 10000;
  static const int _keyLength = 32; // 256-bit

  /// Derives a 256-bit key from user passphrase and salt using PBKDF2 HMAC-SHA256
  Uint8List _deriveKey(String password, Uint8List salt) {
    final derivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
      ..init(Pbkdf2Parameters(salt, _pbkdf2Iterations, _keyLength));
    return derivator.process(Uint8List.fromList(utf8.encode(password)));
  }

  /// Generates cryptographically secure random bytes
  Uint8List _randomBytes(int length) {
    final random = Random.secure();
    final bytes = Uint8List(length);
    for (int i = 0; i < length; i++) {
      bytes[i] = random.nextInt(256);
    }
    return bytes;
  }

  /// Exports full encrypted snapshot of all tables & preferences to a `.isked` file.
  Future<String> exportEncryptedBackup(
    String password, {
    Directory? outputDirectory,
  }) async {
    final db = _ref.read(databaseProvider);
    final onboardingService = _ref.read(onboardingServiceProvider);

    // Read every table from the same SQLite snapshot.
    final snapshot = await db.transaction(
      () async => (
        await db.schedules.select().get(),
        await db.scheduleEntries.select().get(),
        await db.imports.select().get(),
        await db.userPreferences.select().get(),
        await db.attendanceLogs.select().get(),
        await db.assignments.select().get(),
        await db.grades.select().get(),
        await db.studySessions.select().get(),
        await db.customSelect('SELECT * FROM attendance_log_duplicates').get(),
        await db.shiftPatterns.select().get(),
      ),
    );
    final (
      schedules,
      entries,
      imports,
      preferences,
      attendance,
      assignments,
      grades,
      studySessions,
      attendanceDuplicates,
      shiftPatterns,
    ) = snapshot;

    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final payloadMap = {
      'schemaVersion': 7,
      'app': 'iSked',
      'appVersion': '1.0.0+1',
      'exportedAt': DateTime.now().toIso8601String(),
      'flags': {'hasCompletedTour': onboardingService.hasCompletedTour},
      'operationalSettings': {
        for (final key in _settingKeys)
          if (prefs.containsKey(key)) key: prefs.get(key),
      },
      'data': {
        'attendanceLogDuplicates': attendanceDuplicates.map((row) {
          final a = db.attendanceLogs.map(row.data);
          return {
            'id': a.id,
            'entryId': a.entryId,
            'date': a.date,
            'status': a.status,
            'notes': a.notes,
            'createdAt': a.createdAt.toIso8601String(),
          };
        }).toList(),
        'schedules': schedules
            .map(
              (s) => {
                'id': s.id,
                'title': s.title,
                'description': s.description,
                'academicYear': s.academicYear,
                'term': s.term,
                'startDate': s.startDate?.toIso8601String(),
                'endDate': s.endDate?.toIso8601String(),
                'isActive': s.isActive,
                'scheduleType': s.scheduleType,
                if (s.ojtCompany != null) 'ojtCompany': s.ojtCompany,
                if (s.ojtRole != null) 'ojtRole': s.ojtRole,
                if (s.ojtSupervisor != null) 'ojtSupervisor': s.ojtSupervisor,
                if (s.ojtRequiredMinutes != null)
                  'ojtRequiredMinutes': s.ojtRequiredMinutes,
                if (s.ojtCompletedOffsetMinutes != null)
                  'ojtCompletedOffsetMinutes': s.ojtCompletedOffsetMinutes,
                if (s.ojtBreakMinutes != null)
                  'ojtBreakMinutes': s.ojtBreakMinutes,
                if (s.ojtDutyMode != null) 'ojtDutyMode': s.ojtDutyMode,
                if (s.ojtShiftPatternId != null)
                  'ojtShiftPatternId': s.ojtShiftPatternId,
                'createdAt': s.createdAt.toIso8601String(),
                'updatedAt': s.updatedAt.toIso8601String(),
              },
            )
            .toList(),
        if (shiftPatterns.isNotEmpty)
          'shiftPatterns': shiftPatterns
              .map(
                (p) => ShiftPatternModel.fromRow(
                  p,
                ).toBackupJson(p.createdAt, p.updatedAt),
              )
              .toList(),
        'scheduleEntries': entries
            .map(
              (e) => {
                'id': e.id,
                'scheduleId': e.scheduleId,
                'title': e.title,
                'description': e.description,
                'dayOfWeek': e.dayOfWeek,
                'startTime': e.startTime,
                'endTime': e.endTime,
                'location': e.location,
                'instructor': e.instructor,
                'category': e.category,
                'color': e.color,
                'recurrenceRule': e.recurrenceRule,
                'isAllDay': e.isAllDay,
                'createdAt': e.createdAt.toIso8601String(),
                'updatedAt': e.updatedAt.toIso8601String(),
              },
            )
            .toList(),
        'imports': imports
            .map(
              (i) => {
                'id': i.id,
                'scheduleId': i.scheduleId,
                'fileName': i.fileName,
                'sourceType': i.sourceType,
                'processingStatus': i.processingStatus,
                'rawText': i.rawText,
                'confidence': i.confidence,
                'createdAt': i.createdAt.toIso8601String(),
              },
            )
            .toList(),
        'userPreferences': preferences
            .map(
              (p) => {
                'id': p.id,
                'themeMode': p.themeMode,
                'timeFormat': p.timeFormat,
                'weekStartsMonday': p.weekStartsMonday,
                'defaultScheduleView': p.defaultScheduleView,
                'notify30Min': p.notify30Min,
                'notify15Min': p.notify15Min,
                'notify10Min': p.notify10Min,
                'notify5Min': p.notify5Min,
                'notifyAtStart': p.notifyAtStart,
              },
            )
            .toList(),
        'attendanceLogs': attendance
            .map(
              (a) => {
                'id': a.id,
                'entryId': a.entryId,
                'date': a.date,
                'status': a.status,
                'notes': a.notes,
                'createdAt': a.createdAt.toIso8601String(),
              },
            )
            .toList(),
        'assignments': assignments
            .map(
              (a) => {
                'id': a.id,
                'title': a.title,
                'subjectTitle': a.subjectTitle,
                'dueDate': a.dueDate.toIso8601String(),
                'type': a.type,
                'isCompleted': a.isCompleted,
                'scheduleId': a.scheduleId,
                'createdAt': a.createdAt.toIso8601String(),
                'updatedAt': a.updatedAt.toIso8601String(),
              },
            )
            .toList(),
        'grades': grades
            .map(
              (g) => {
                'id': g.id,
                'scheduleId': g.scheduleId,
                'subjectTitle': g.subjectTitle,
                'courseCode': g.courseCode,
                'grade': g.grade,
                'units': g.units,
                'term': g.term,
                'isPassed': g.isPassed,
                'createdAt': g.createdAt.toIso8601String(),
                'updatedAt': g.updatedAt.toIso8601String(),
              },
            )
            .toList(),
        'studySessions': studySessions
            .map(
              (s) => {
                'id': s.id,
                'subjectTitle': s.subjectTitle,
                'courseCode': s.courseCode,
                'scheduleEntryId': s.scheduleEntryId,
                'durationMinutes': s.durationMinutes,
                'sessionType': s.sessionType,
                'notes': s.notes,
                'completedAt': s.completedAt.toIso8601String(),
              },
            )
            .toList(),
      },
    };

    final rawJson = jsonEncode(payloadMap);

    // 2. Encrypt with AES-256-CBC and PBKDF2 derived key
    final salt = _randomBytes(16);
    final derivedKeyBytes = _deriveKey(password, salt);
    final key = enc.Key(derivedKeyBytes);
    final ivBytes = _randomBytes(16);
    final iv = enc.IV(ivBytes);

    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
    final encrypted = encrypter.encrypt(rawJson, iv: iv);

    // 3. Compute HMAC-SHA256 for integrity verification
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

    final containerJson = jsonEncode(container);

    // 4. Save to target directory
    final targetDir = outputDirectory ?? await getTemporaryDirectory();
    final nowStr = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '')
        .replaceAll('-', '')
        .replaceAll('.', '');
    final filePath = '${targetDir.path}/isked_backup_$nowStr.isked';
    final file = File(filePath);
    await targetDir.create(recursive: true);
    await file.writeAsString(containerJson, flush: true);

    return filePath;
  }

  /// Most recent local recovery copy, retained across app restarts.
  Future<String?> latestRecoveryBackup() async {
    Directory directory;
    try {
      final documents = await getApplicationDocumentsDirectory();
      directory = Directory('${documents.path}/backup_recovery');
    } catch (_) {
      directory = Directory(
        '${Directory.systemTemp.path}/isked_backup_recovery',
      );
    }
    if (!await directory.exists()) return null;
    final files = await directory
        .list()
        .where((file) => file is File && file.path.endsWith('.isked'))
        .toList();
    files.sort((a, b) => b.path.compareTo(a.path));
    return files.isEmpty ? null : files.first.path;
  }

  /// Shares backup file via native Share Sheet.
  Future<bool> shareBackupFile(String filePath) async {
    try {
      final result = await Share.shareXFiles(
        [XFile(filePath)],
        text: 'iSked Encrypted Academic Backup',
        subject: 'iSked Backup Archive',
      );
      return result.status == ShareResultStatus.success;
    } catch (e) {
      debugPrint('Error sharing backup file: $e');
      throw const AppFailure(
        'Could not open the share sheet. Your backup was created; try sharing again.',
      );
    }
  }

  /// Decrypts and parses the backup payload without writing to DB, returning summary information.
  Future<Map<String, dynamic>> _decryptBackupPayload(
    String fileContent,
    String password,
  ) async {
    Map<String, dynamic> container;
    try {
      container = jsonDecode(fileContent) as Map<String, dynamic>;
    } catch (_) {
      throw const InvalidBackupPassphraseException(
        'File is not a valid iSked backup archive.',
      );
    }

    if (container['format'] != 'isked_encrypted_backup') {
      throw const InvalidBackupPassphraseException(
        'Unsupported backup archive format.',
      );
    }

    if (container['version'] != 1 ||
        ![
          'salt',
          'iv',
          'ciphertext',
          'tag',
        ].every((key) => container[key] is String)) {
      throw const InvalidBackupPassphraseException(
        'Unsupported or damaged backup archive.',
      );
    }
    Uint8List decodeField(String key) {
      try {
        return base64Decode(container[key] as String);
      } catch (_) {
        throw const InvalidBackupPassphraseException(
          'Backup archive is damaged.',
        );
      }
    }

    final salt = decodeField('salt');
    final ivBytes = decodeField('iv');
    final ciphertextBase64 = container['ciphertext'] as String;

    final cipherBytes = decodeField('ciphertext');
    final tagBytes = decodeField('tag');
    if (salt.length != 16 ||
        ivBytes.length != 16 ||
        tagBytes.length != 32 ||
        cipherBytes.isEmpty ||
        cipherBytes.length % 16 != 0) {
      throw const InvalidBackupPassphraseException(
        'Backup archive is damaged.',
      );
    }
    final derivedKeyBytes = _deriveKey(password, salt);

    // Verify HMAC-SHA256 Tag
    final hmac = crypto.Hmac(crypto.sha256, derivedKeyBytes);
    final calculatedTagBytes = hmac.convert([
      ...salt,
      ...ivBytes,
      ...cipherBytes,
    ]).bytes;
    var difference = 0;
    for (var i = 0; i < tagBytes.length; i++) {
      difference |= calculatedTagBytes[i] ^ tagBytes[i];
    }
    if (difference != 0) {
      throw const InvalidBackupPassphraseException(
        'Incorrect password or corrupted backup file.',
      );
    }

    // Decrypt AES
    try {
      final key = enc.Key(derivedKeyBytes);
      final iv = enc.IV(ivBytes);
      final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
      final decryptedStr = encrypter.decrypt64(ciphertextBase64, iv: iv);
      return jsonDecode(decryptedStr) as Map<String, dynamic>;
    } catch (e) {
      throw const InvalidBackupPassphraseException(
        'Decryption failed. Please check your password.',
      );
    }
  }

  /// Validate the complete archive before replacing any existing rows.
  Map<String, dynamic> _validatePayload(Map<String, dynamic> payload) {
    Never invalid(String field) => throw AppFailure(
      'Backup contains invalid $field. Existing data has not been changed.',
    );
    final version = payload['schemaVersion'];
    if (version is! int || version < 1 || version > 7) {
      throw const AppFailure(
        'Unsupported backup version. Update iSked or choose another backup.',
      );
    }
    if (payload['app'] != 'iSked') invalid('app metadata');
    final raw = payload['data'];
    if (raw is! Map<String, dynamic>) invalid('data');
    final data = Map<String, dynamic>.from(raw);
    const tables = [
      'schedules',
      'scheduleEntries',
      'imports',
      'userPreferences',
      'attendanceLogs',
      'attendanceLogDuplicates',
      'assignments',
      'grades',
      'studySessions',
    ];
    final ids = <String, Set<String>>{};
    for (final table in tables) {
      if (!data.containsKey(table)) {
        final optionalRecovery =
            table == 'attendanceLogDuplicates' && version < 6;
        if (!optionalRecovery &&
            (table == 'schedules' ||
                table == 'scheduleEntries' ||
                version >= 5)) {
          invalid(table);
        }
        data[table] = <dynamic>[];
      }
      final rows = data[table];
      if (rows is! List) invalid(table);
      ids[table] = <String>{};
      for (final row in rows) {
        if (row is! Map<String, dynamic>) invalid('$table row');
        final id = row['id'];
        if (table == 'userPreferences') {
          if (id is! int) invalid('$table ID');
        } else if (id is! String || id.isEmpty || !ids[table]!.add(id)) {
          invalid('$table ID');
        }
        for (final field in [
          'createdAt',
          'updatedAt',
          'completedAt',
          'startDate',
          'endDate',
          'dueDate',
        ]) {
          final value = row[field];
          if (value != null &&
              (value is! String || DateTime.tryParse(value) == null))
            invalid('$table $field');
        }
      }
    }
    void fields(
      String table,
      List<String> required,
      List<String> optional,
      List<String> booleans,
    ) {
      for (final row in data[table] as List) {
        for (final field in required) {
          if (row[field] is! String || (row[field] as String).trim().isEmpty)
            invalid('$table $field');
        }
        for (final field in optional) {
          if (row[field] != null && row[field] is! String)
            invalid('$table $field');
        }
        for (final field in booleans) {
          if (row[field] != null && row[field] is! bool)
            invalid('$table $field');
        }
      }
    }

    fields(
      'schedules',
      ['title'],
      [
        'description',
        'academicYear',
        'term',
        'scheduleType',
        'ojtCompany',
        'ojtRole',
        'ojtSupervisor',
        'ojtDutyMode',
        'ojtShiftPatternId',
      ],
      ['isActive'],
    );
    for (final row in data['schedules'] as List) {
      final st = row['scheduleType'];
      if (st != null && st != 'class' && st != 'ojt') {
        invalid('schedules scheduleType');
      }
      final dm = row['ojtDutyMode'];
      if (dm != null && dm != 'fixed' && dm != 'rotating') {
        invalid('schedules ojtDutyMode');
      }
      for (final field in [
        'ojtRequiredMinutes',
        'ojtCompletedOffsetMinutes',
        'ojtBreakMinutes',
      ]) {
        final v = row[field];
        if (v != null && (v is! int || v < 0)) invalid('schedules $field');
      }
    }
    final rawShifts = data['shiftPatterns'] ?? <dynamic>[];
    if (rawShifts is! List) invalid('shiftPatterns');
    final shiftIds = <String>{};
    for (final item in rawShifts) {
      if (item is! Map<String, dynamic>) invalid('shiftPatterns row');
      final id = item['id'];
      if (id is! String || id.isEmpty || !shiftIds.add(id)) {
        invalid('shiftPatterns ID');
      }
      if (item['title'] is! String ||
          item['startDate'] is! String ||
          item['endDate'] is! String ||
          item['legend'] is! List ||
          item['pattern'] is! List) {
        invalid('shiftPatterns fields');
      }
    }
    fields(
      'scheduleEntries',
      ['title', 'startTime', 'endTime', 'scheduleId'],
      ['description', 'location', 'instructor', 'category', 'recurrenceRule'],
      ['isAllDay'],
    );
    fields(
      'imports',
      ['fileName', 'sourceType'],
      ['rawText', 'processingStatus'],
      [],
    );
    fields('attendanceLogs', ['entryId', 'date', 'status'], ['notes'], []);
    fields(
      'attendanceLogDuplicates',
      ['entryId', 'date', 'status'],
      ['notes'],
      [],
    );
    fields('assignments', ['title', 'dueDate'], ['subjectTitle', 'type'], [
      'isCompleted',
    ]);
    fields('grades', ['subjectTitle'], ['courseCode', 'term'], ['isPassed']);
    fields(
      'studySessions',
      ['subjectTitle'],
      ['courseCode', 'sessionType', 'notes'],
      [],
    );
    fields(
      'userPreferences',
      [],
      ['themeMode', 'timeFormat', 'defaultScheduleView'],
      [
        'weekStartsMonday',
        'notify30Min',
        'notify15Min',
        'notify10Min',
        'notify5Min',
        'notifyAtStart',
      ],
    );
    if ((data['userPreferences'] as List).length > 1) invalid('preferences');
    void reference(
      String table,
      String field,
      String target, {
      bool required = false,
    }) {
      for (final row in data[table] as List) {
        final value = row[field];
        if (value == null && !required) continue;
        if (value is! String || !ids[target]!.contains(value))
          invalid('$table $field reference');
      }
    }

    reference('scheduleEntries', 'scheduleId', 'schedules', required: true);
    for (final table in ['imports', 'assignments', 'grades']) {
      reference(table, 'scheduleId', 'schedules');
    }
    reference('attendanceLogs', 'entryId', 'scheduleEntries', required: true);
    reference('studySessions', 'scheduleEntryId', 'scheduleEntries');
    for (final row in data['scheduleEntries'] as List) {
      final day = row['dayOfWeek'];
      if (day is! int || day < 1 || day > 7) invalid('class day');
      if (row['color'] != null && row['color'] is! int) invalid('class color');
      for (final field in ['startTime', 'endTime']) {
        if (!RegExp(
          r'^(?:[01]\d|2[0-3]):[0-5]\d$',
        ).hasMatch(row[field] as String))
          invalid('class time');
      }
    }
    for (final row in data['grades'] as List) {
      final grade = row['grade'];
      final units = row['units'];
      if (grade is! num || !grade.isFinite || grade < 0 || grade > 100)
        invalid('grade');
      if (units != null && (units is! num || !units.isFinite || units <= 0))
        invalid('grade units');
    }
    for (final row in data['imports'] as List) {
      final confidence = row['confidence'];
      if (confidence != null && (confidence is! num || !confidence.isFinite))
        invalid('import confidence');
    }
    for (final row in data['studySessions'] as List) {
      final minutes = row['durationMinutes'];
      if (minutes is! int || minutes < 0) invalid('study duration');
    }
    if (payload['exportedAt'] is! String ||
        DateTime.tryParse(payload['exportedAt']) == null)
      invalid('export date');
    if (payload['appVersion'] != null && payload['appVersion'] is! String)
      invalid('app version');
    if (payload['operationalSettings'] != null &&
        payload['operationalSettings'] is! Map<String, dynamic>)
      invalid('settings');
    if (payload['flags'] != null && payload['flags'] is! Map<String, dynamic>)
      invalid('flags');
    return data;
  }

  /// Inspects backup file and returns summary metrics
  Future<BackupSummary> inspectBackupFile(
    String filePath,
    String password,
  ) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Backup file not found at $filePath');
    }
    if (await file.length() > 64 * 1024 * 1024) {
      throw const AppFailure(
        'Backup is too large to restore safely (maximum 64 MB).',
      );
    }
    final content = await file.readAsString();
    final payload = await _decryptBackupPayload(content, password);

    final data = _validatePayload(payload);
    final schedules = (data['schedules'] as List?) ?? [];
    final entries = (data['scheduleEntries'] as List?) ?? [];
    final assignments = (data['assignments'] as List?) ?? [];
    final grades = (data['grades'] as List?) ?? [];
    final studySessions = (data['studySessions'] as List?) ?? [];
    final attendance = (data['attendanceLogs'] as List?) ?? [];

    final exportedAtStr = payload['exportedAt'] as String?;
    final exportedAt = exportedAtStr != null
        ? DateTime.tryParse(exportedAtStr) ?? DateTime.now()
        : DateTime.now();

    return BackupSummary(
      exportedAt: exportedAt,
      schedulesCount: schedules.length,
      classesCount: entries.length,
      assignmentsCount: assignments.length,
      gradesCount: grades.length,
      studySessionsCount: studySessions.length,
      attendanceLogsCount: attendance.length,
      appVersion: (payload['appVersion'] as String?) ?? '1.0.0+1',
    );
  }

  /// Restores entire database snapshot from encrypted backup file
  Future<String> restoreFromBackup(String filePath, String password) async {
    if (_restoring) throw const AppFailure('A restore is already in progress.');
    final timer = _ref.read(studyTimerProvider.notifier);
    timer.beginBackupRestore();
    _restoring = true;
    try {
      return await _restoreFromBackup(filePath, password);
    } finally {
      _restoring = false;
      timer.endBackupRestore();
    }
  }

  Future<String> _restoreFromBackup(String filePath, String password) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('Backup file not found at $filePath');
    }
    if (await file.length() > 64 * 1024 * 1024) {
      throw const AppFailure(
        'Backup is too large to restore safely (maximum 64 MB).',
      );
    }
    final content = await file.readAsString();
    final payload = await _decryptBackupPayload(content, password);
    final data = _validatePayload(payload);

    final db = _ref.read(databaseProvider);

    final settings = Map<String, dynamic>.from(
      payload['operationalSettings'] as Map? ?? {},
    );
    for (final key in _settingKeys) {
      if (!settings.containsKey(key)) continue;
      final value = settings[key];
      final valid = key == 'reminder_lead_minutes'
          ? value is int && [5, 10, 15, 30, 60].contains(value)
          : key == 'gpa_scale_type'
          ? value is String &&
                ['philippine', 'us', 'percentage'].contains(value)
          : value is bool;
      if (!valid) throw FormatException('Invalid backed-up setting: $key');
    }
    final tour = (payload['flags'] as Map?)?['hasCompletedTour'];
    if (tour != null && tour is! bool) {
      throw const FormatException('Invalid tour completion flag');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final desiredSettings = <String, Object?>{
      for (final key in _settingKeys)
        if (settings.containsKey(key)) key: settings[key],
      if (tour is bool) 'has_completed_onboarding': tour,
    };
    final previousSettings = <String, Object?>{
      for (final key in desiredSettings.keys) key: prefs.get(key),
    };
    Future<void> writeSettings(Map<String, Object?> values) async {
      for (final item in values.entries) {
        final value = item.value;
        final saved = value == null
            ? await prefs.remove(item.key)
            : value is bool
            ? await prefs.setBool(item.key, value)
            : value is int
            ? await prefs.setInt(item.key, value)
            : await prefs.setString(item.key, value as String);
        if (!saved) throw StateError('Could not restore setting: ${item.key}');
      }
    }

    // Preserve current data before replacing it. Use the restore password so
    // the user can recover this snapshot with the same password they entered.
    Directory recoveryDir;
    try {
      final documents = await getApplicationDocumentsDirectory();
      recoveryDir = Directory('${documents.path}/backup_recovery');
    } catch (_) {
      recoveryDir = Directory(
        '${Directory.systemTemp.path}/isked_backup_recovery',
      );
    }
    final recoveryPath = await exportEncryptedBackup(
      password,
      outputDirectory: recoveryDir,
    );
    try {
      await db.transaction(() async {
        await db.customStatement('DROP INDEX attendance_entry_date');
        await db.customStatement('DELETE FROM attendance_log_duplicates');
        // 1. Clear existing rows in proper child -> parent order
        await db.attendanceLogs.deleteAll();
        await db.studySessions.deleteAll();
        await db.grades.deleteAll();
        await db.assignments.deleteAll();
        await db.scheduleEntries.deleteAll();
        await db.imports.deleteAll();
        await db.schedules.deleteAll();
        await db.shiftPatterns.deleteAll();

        // 2. Insert User Preferences
        final rawPrefs = (data['userPreferences'] as List?) ?? [];
        if (rawPrefs.isNotEmpty) {
          final p = rawPrefs.first as Map<String, dynamic>;
          final existingPrefs = await db.userPreferences.select().get();
          {
            await db.userPreferences.insertOnConflictUpdate(
              UserPreferencesCompanion(
                id: drift.Value(
                  existingPrefs.isNotEmpty ? existingPrefs.first.id : 1,
                ),
                themeMode: drift.Value(p['themeMode'] ?? 'light'),
                timeFormat: drift.Value(p['timeFormat'] ?? '12h'),
                weekStartsMonday: drift.Value(p['weekStartsMonday'] ?? true),
                defaultScheduleView: drift.Value(
                  p['defaultScheduleView'] ?? 'week',
                ),
                notify30Min: drift.Value(p['notify30Min'] ?? true),
                notify15Min: drift.Value(p['notify15Min'] ?? false),
                notify10Min: drift.Value(p['notify10Min'] ?? true),
                notify5Min: drift.Value(p['notify5Min'] ?? false),
                notifyAtStart: drift.Value(p['notifyAtStart'] ?? false),
              ),
            );
          }
        }

        // 3. Insert Schedules
        final rawSchedules = (data['schedules'] as List?) ?? [];
        for (final s in rawSchedules) {
          final sm = s as Map<String, dynamic>;
          await db.schedules.insertOne(
            SchedulesCompanion(
              id: drift.Value(sm['id'] as String),
              title: drift.Value(sm['title'] as String),
              description: drift.Value(sm['description'] as String?),
              academicYear: drift.Value(sm['academicYear'] as String?),
              term: drift.Value(sm['term'] as String?),
              startDate: drift.Value(
                sm['startDate'] != null
                    ? DateTime.parse(sm['startDate'])
                    : null,
              ),
              endDate: drift.Value(
                sm['endDate'] != null ? DateTime.parse(sm['endDate']) : null,
              ),
              isActive: drift.Value(sm['isActive'] ?? true),
              scheduleType: drift.Value(
                (sm['scheduleType'] as String?) == 'ojt' ? 'ojt' : 'class',
              ),
              ojtCompany: drift.Value(sm['ojtCompany'] as String?),
              ojtRole: drift.Value(sm['ojtRole'] as String?),
              ojtSupervisor: drift.Value(sm['ojtSupervisor'] as String?),
              ojtRequiredMinutes: drift.Value(
                (sm['ojtRequiredMinutes'] as num?)?.toInt(),
              ),
              ojtCompletedOffsetMinutes: drift.Value(
                (sm['ojtCompletedOffsetMinutes'] as num?)?.toInt(),
              ),
              ojtBreakMinutes: drift.Value(
                (sm['ojtBreakMinutes'] as num?)?.toInt(),
              ),
              ojtDutyMode: drift.Value(sm['ojtDutyMode'] as String?),
              ojtShiftPatternId: drift.Value(
                sm['ojtShiftPatternId'] as String?,
              ),
              createdAt: drift.Value(
                sm['createdAt'] != null
                    ? DateTime.parse(sm['createdAt'])
                    : DateTime.now(),
              ),
              updatedAt: drift.Value(
                sm['updatedAt'] != null
                    ? DateTime.parse(sm['updatedAt'])
                    : DateTime.now(),
              ),
            ),
          );
        }

        // 3b. Insert Shift Patterns
        final rawShiftPatterns = (data['shiftPatterns'] as List?) ?? [];
        for (final sp in rawShiftPatterns) {
          final pm = sp as Map<String, dynamic>;
          await db.shiftPatterns.insertOne(
            ShiftPatternsCompanion(
              id: drift.Value(pm['id'] as String),
              title: drift.Value(pm['title'] as String),
              startDate: drift.Value(pm['startDate'] as String),
              endDate: drift.Value(pm['endDate'] as String),
              weekStartsSunday: drift.Value(
                (pm['weekStartsSunday'] as bool?) ?? true,
              ),
              legendJson: drift.Value(jsonEncode(pm['legend'] ?? [])),
              patternJson: drift.Value(jsonEncode(pm['pattern'] ?? [])),
              fixedOffDaysJson: drift.Value(
                pm['fixedOffDays'] != null
                    ? jsonEncode(pm['fixedOffDays'])
                    : null,
              ),
              fixedWeekdayShiftsJson: drift.Value(
                pm['fixedWeekdayShifts'] != null
                    ? jsonEncode(pm['fixedWeekdayShifts'])
                    : null,
              ),
              overridesJson: drift.Value(jsonEncode(pm['overrides'] ?? {})),
              attendanceLogsJson: drift.Value(
                jsonEncode(pm['attendanceLogs'] ?? {}),
              ),
              isActive: drift.Value((pm['isActive'] as bool?) ?? true),
              createdAt: drift.Value(
                pm['createdAt'] != null
                    ? DateTime.parse(pm['createdAt'] as String)
                    : DateTime.now(),
              ),
              updatedAt: drift.Value(
                pm['updatedAt'] != null
                    ? DateTime.parse(pm['updatedAt'] as String)
                    : DateTime.now(),
              ),
            ),
          );
        }

        // 4. Insert Imports
        final rawImports = (data['imports'] as List?) ?? [];
        for (final i in rawImports) {
          final im = i as Map<String, dynamic>;
          await db.imports.insertOne(
            ImportsCompanion(
              id: drift.Value(im['id'] as String),
              scheduleId: drift.Value(im['scheduleId'] as String?),
              fileName: drift.Value(im['fileName'] as String),
              sourceType: drift.Value(im['sourceType'] as String),
              processingStatus: drift.Value(
                im['processingStatus'] ?? 'completed',
              ),
              rawText: drift.Value(im['rawText'] as String?),
              confidence: drift.Value((im['confidence'] as num?)?.toDouble()),
              createdAt: drift.Value(
                im['createdAt'] != null
                    ? DateTime.parse(im['createdAt'])
                    : DateTime.now(),
              ),
            ),
          );
        }

        // 5. Insert Schedule Entries
        final rawEntries = (data['scheduleEntries'] as List?) ?? [];
        for (final e in rawEntries) {
          final em = e as Map<String, dynamic>;
          await db.scheduleEntries.insertOne(
            ScheduleEntriesCompanion(
              id: drift.Value(em['id'] as String),
              scheduleId: drift.Value(em['scheduleId'] as String),
              title: drift.Value(em['title'] as String),
              description: drift.Value(em['description'] as String?),
              dayOfWeek: drift.Value(em['dayOfWeek'] as int),
              startTime: drift.Value(em['startTime'] as String),
              endTime: drift.Value(em['endTime'] as String),
              location: drift.Value(em['location'] as String?),
              instructor: drift.Value(em['instructor'] as String?),
              category: drift.Value(em['category'] ?? 'class'),
              color: drift.Value(em['color'] ?? 0xFF2947C7),
              recurrenceRule: drift.Value(em['recurrenceRule'] as String?),
              isAllDay: drift.Value(em['isAllDay'] ?? false),
              createdAt: drift.Value(
                em['createdAt'] != null
                    ? DateTime.parse(em['createdAt'])
                    : DateTime.now(),
              ),
              updatedAt: drift.Value(
                em['updatedAt'] != null
                    ? DateTime.parse(em['updatedAt'])
                    : DateTime.now(),
              ),
            ),
          );
        }

        // 6. Insert Attendance Logs
        final rawAttendance = (data['attendanceLogs'] as List?) ?? [];
        for (final a in rawAttendance) {
          final am = a as Map<String, dynamic>;
          await db.attendanceLogs.insertOne(
            AttendanceLogsCompanion(
              id: drift.Value(am['id'] as String),
              entryId: drift.Value(am['entryId'] as String),
              date: drift.Value(am['date'] as String),
              status: drift.Value(am['status'] as String),
              notes: drift.Value(am['notes'] as String?),
              createdAt: drift.Value(
                am['createdAt'] != null
                    ? DateTime.parse(am['createdAt'])
                    : DateTime.now(),
              ),
            ),
          );
        }
        for (final raw in data['attendanceLogDuplicates'] as List) {
          final row = raw as Map<String, dynamic>;
          await db.customInsert(
            'INSERT INTO attendance_log_duplicates '
            '(id, entry_id, date, status, notes, created_at) VALUES (?, ?, ?, ?, ?, ?)',
            variables: [
              drift.Variable(row['id'] as String),
              drift.Variable(row['entryId'] as String),
              drift.Variable(row['date'] as String),
              drift.Variable(row['status'] as String),
              drift.Variable<String>(row['notes'] as String?),
              drift.Variable(
                row['createdAt'] == null
                    ? DateTime.now()
                    : DateTime.parse(row['createdAt'] as String),
              ),
            ],
          );
        }
        await db.consolidateAttendance();

        // 7. Insert Assignments
        final rawAssignments = (data['assignments'] as List?) ?? [];
        for (final a in rawAssignments) {
          final am = a as Map<String, dynamic>;
          await db.assignments.insertOne(
            AssignmentsCompanion(
              id: drift.Value(am['id'] as String),
              title: drift.Value(am['title'] as String),
              subjectTitle: drift.Value(am['subjectTitle'] as String?),
              dueDate: drift.Value(DateTime.parse(am['dueDate'] as String)),
              type: drift.Value(am['type'] ?? 'assignment'),
              isCompleted: drift.Value(am['isCompleted'] ?? false),
              scheduleId: drift.Value(am['scheduleId'] as String?),
              createdAt: drift.Value(
                am['createdAt'] != null
                    ? DateTime.parse(am['createdAt'])
                    : DateTime.now(),
              ),
              updatedAt: drift.Value(
                am['updatedAt'] != null
                    ? DateTime.parse(am['updatedAt'])
                    : DateTime.now(),
              ),
            ),
          );
        }

        // 8. Insert Grades
        final rawGrades = (data['grades'] as List?) ?? [];
        for (final g in rawGrades) {
          final gm = g as Map<String, dynamic>;
          await db.grades.insertOne(
            GradesCompanion(
              id: drift.Value(gm['id'] as String),
              scheduleId: drift.Value(gm['scheduleId'] as String?),
              subjectTitle: drift.Value(gm['subjectTitle'] as String),
              courseCode: drift.Value(gm['courseCode'] as String?),
              grade: drift.Value((gm['grade'] as num).toDouble()),
              units: drift.Value((gm['units'] as num?)?.toDouble() ?? 3.0),
              term: drift.Value(gm['term'] as String?),
              isPassed: drift.Value(gm['isPassed'] ?? true),
              createdAt: drift.Value(
                gm['createdAt'] != null
                    ? DateTime.parse(gm['createdAt'])
                    : DateTime.now(),
              ),
              updatedAt: drift.Value(
                gm['updatedAt'] != null
                    ? DateTime.parse(gm['updatedAt'])
                    : DateTime.now(),
              ),
            ),
          );
        }

        // 9. Insert Study Sessions
        final rawStudySessions = (data['studySessions'] as List?) ?? [];
        for (final s in rawStudySessions) {
          final sm = s as Map<String, dynamic>;
          await db.studySessions.insertOne(
            StudySessionsCompanion(
              id: drift.Value(sm['id'] as String),
              subjectTitle: drift.Value(sm['subjectTitle'] as String),
              courseCode: drift.Value(sm['courseCode'] as String?),
              scheduleEntryId: drift.Value(sm['scheduleEntryId'] as String?),
              durationMinutes: drift.Value(sm['durationMinutes'] as int),
              sessionType: drift.Value(sm['sessionType'] ?? 'pomodoro'),
              notes: drift.Value(sm['notes'] as String?),
              completedAt: drift.Value(
                sm['completedAt'] != null
                    ? DateTime.parse(sm['completedAt'])
                    : DateTime.now(),
              ),
            ),
          );
        }
        await writeSettings(desiredSettings);
      });
    } catch (_) {
      // SQLite rolls back automatically; compensate SharedPreferences writes too.
      try {
        await writeSettings(previousSettings);
      } catch (error) {
        debugPrint('Backup settings rollback failed: $error');
      }
      rethrow;
    }

    _ref.invalidate(classRemindersEnabledProvider);
    _ref.invalidate(reminderLeadMinutesProvider);
    _ref.invalidate(dailyDigestEnabledProvider);
    _ref.invalidate(autoMuteEnabledProvider);
    _ref.invalidate(gpaScaleTypeProvider);
    _ref.invalidate(hasCompletedOnboardingProvider);
    _ref.invalidate(contextualHintProvider);

    // Invalidate all providers
    _ref.invalidate(allActiveEntriesProvider);
    _ref.invalidate(allSchedulesProvider);
    _ref.invalidate(activeSchedulesProvider);
    _ref.invalidate(allShiftPatternsProvider);
    _ref.invalidate(activeShiftPatternsProvider);
    _ref.invalidate(isOjtModeProvider);
    _ref.invalidate(assignmentsProvider);
    _ref.invalidate(allGradesProvider);
    _ref.invalidate(cumulativeGpaProvider);
    _ref.invalidate(allStudySessionsProvider);
    return recoveryPath;
  }
}
