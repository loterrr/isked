import 'package:isked/core/errors/app_errors.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as drift;
import 'package:isked/data/database/app_database.dart';
import 'package:isked/data/database/daos/study_session_dao.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/services/audio_alarm_service.dart';
import 'package:isked/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isked/providers/onboarding_provider.dart';

enum StudyTimerMode {
  pomodoro25, // 25 min focus
  deepFocus50, // 50 min focus
  custom, // user-defined minutes
  shortBreak5, // 5 min break
  longBreak15, // 15 min break
  stopwatch, // count up
}

enum StudyTimerStatus { initial, running, paused, completed }

class StudyTimerState {
  final StudyTimerMode mode;
  final StudyTimerStatus status;
  final int remainingSeconds;
  final int targetSeconds;
  final int elapsedSeconds;
  final String selectedSubject;
  final String? courseCode;
  final String? scheduleEntryId;
  final bool isSavingSession;
  final bool sessionSaveFailed;
  static const _unsetLink = Object();

  const StudyTimerState({
    required this.mode,
    required this.status,
    required this.remainingSeconds,
    required this.targetSeconds,
    required this.elapsedSeconds,
    required this.selectedSubject,
    this.courseCode,
    this.scheduleEntryId,
    this.isSavingSession = false,
    this.sessionSaveFailed = false,
  });

  double get progress {
    if (mode == StudyTimerMode.stopwatch) return 1.0;
    if (targetSeconds <= 0) return 0.0;
    return (targetSeconds - remainingSeconds) / targetSeconds;
  }

  String get formattedTime {
    final secs = mode == StudyTimerMode.stopwatch
        ? elapsedSeconds
        : remainingSeconds;
    final m = secs ~/ 60;
    final s = secs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  StudyTimerState copyWith({
    StudyTimerMode? mode,
    StudyTimerStatus? status,
    int? remainingSeconds,
    int? targetSeconds,
    int? elapsedSeconds,
    String? selectedSubject,
    Object? courseCode = _unsetLink,
    Object? scheduleEntryId = _unsetLink,
    bool? isSavingSession,
    bool? sessionSaveFailed,
  }) {
    return StudyTimerState(
      mode: mode ?? this.mode,
      status: status ?? this.status,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      targetSeconds: targetSeconds ?? this.targetSeconds,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      selectedSubject: selectedSubject ?? this.selectedSubject,
      courseCode: identical(courseCode, _unsetLink)
          ? this.courseCode
          : courseCode as String?,
      scheduleEntryId: identical(scheduleEntryId, _unsetLink)
          ? this.scheduleEntryId
          : scheduleEntryId as String?,
      isSavingSession: isSavingSession ?? this.isSavingSession,
      sessionSaveFailed: sessionSaveFailed ?? this.sessionSaveFailed,
    );
  }
}

final studyTimerProvider =
    StateNotifierProvider<StudyTimerNotifier, StudyTimerState>((ref) {
      final dao = ref.watch(studySessionDaoProvider);
      final alarm = ref.watch(audioAlarmServiceProvider);
      final notifications = ref.watch(notificationServiceProvider);
      return StudyTimerNotifier(
        dao,
        alarm,
        notifications,
        ref.watch(sharedPreferencesProvider),
      );
    });

class StudyTimerNotifier extends StateNotifier<StudyTimerState> {
  final StudySessionDao _dao;
  final AudioAlarmService _alarmService;
  final NotificationService _notificationService;
  final SharedPreferences _preferences;
  final DateTime Function() _clock;
  static const _storageKey = 'active_study_timer';
  bool _restoringBackup = false;
  Timer? _ticker;
  DateTime? _targetEndTime;
  DateTime? _startWallTime;
  DateTime? _completedAt;
  bool _loggingSession = false;
  String _sessionLogId = const Uuid().v4();
  int _revision = 0;

  StudyTimerNotifier(
    this._dao,
    this._alarmService,
    this._notificationService,
    this._preferences, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(
         const StudyTimerState(
           mode: StudyTimerMode.pomodoro25,
           status: StudyTimerStatus.initial,
           remainingSeconds: 25 * 60,
           targetSeconds: 25 * 60,
           elapsedSeconds: 0,
           selectedSubject: 'General Study',
         ),
       ) {
    _restore();
  }

  bool get canRestoreBackup =>
      !_loggingSession &&
      !state.isSavingSession &&
      !state.sessionSaveFailed &&
      (state.status == StudyTimerStatus.initial ||
          state.status == StudyTimerStatus.completed);

  void beginBackupRestore() {
    if (!canRestoreBackup || _restoringBackup) {
      throw const AppFailure(
        'Save or reset your study timer before restoring a backup.',
      );
    }
    _restoringBackup = true;
  }

  void endBackupRestore() => _restoringBackup = false;

  void _persist() {
    final saved = state;
    final data = jsonEncode({
      'version': 1,
      'id': _sessionLogId,
      'mode': saved.mode.name,
      'status': saved.status.name,
      'subject': saved.selectedSubject,
      'courseCode': saved.courseCode,
      'entryId': saved.scheduleEntryId,
      'targetSeconds': saved.targetSeconds,
      'remainingSeconds': saved.remainingSeconds,
      'elapsedSeconds': saved.elapsedSeconds,
      'endAt': _targetEndTime?.toIso8601String(),
      'startedAt': _startWallTime?.toIso8601String(),
      'completedAt': _completedAt?.toIso8601String(),
      'isSavingSession': saved.isSavingSession,
      'sessionSaveFailed': saved.sessionSaveFailed,
    });
    final write = saved.status == StudyTimerStatus.initial
        ? _preferences.remove(_storageKey)
        : _preferences.setString(_storageKey, data);
    AppErrors.background(
      write.then((success) {
        if (!success) {
          throw const AppFailure(
            'Could not save timer recovery state. Keep the app open and try again.',
          );
        }
      }),
      'save timer recovery state',
      notify: true,
    );
  }

  void _restore() {
    final raw = _preferences.getString(_storageKey);
    if (raw == null) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      if (data['version'] != 1) {
        throw const FormatException('Invalid timer version');
      }
      final mode = StudyTimerMode.values.byName(data['mode'] as String);
      final status = StudyTimerStatus.values.byName(data['status'] as String);
      final id = data['id'] as String;
      final subject = data['subject'] as String;
      final target = data['targetSeconds'] as int;
      final remaining = data['remainingSeconds'] as int;
      final elapsed = data['elapsedSeconds'] as int;
      if (id.isEmpty ||
          subject.trim().isEmpty ||
          subject.length > 200 ||
          target < 0 ||
          remaining < 0 ||
          remaining > target ||
          elapsed < 0 ||
          (mode != StudyTimerMode.stopwatch && target == 0) ||
          status == StudyTimerStatus.initial) {
        throw const FormatException('Invalid timer state');
      }
      _targetEndTime = data['endAt'] == null
          ? null
          : DateTime.parse(data['endAt'] as String);
      _startWallTime = data['startedAt'] == null
          ? null
          : DateTime.parse(data['startedAt'] as String);
      _completedAt = data['completedAt'] == null
          ? null
          : DateTime.parse(data['completedAt'] as String);
      if (status == StudyTimerStatus.running &&
          (mode == StudyTimerMode.stopwatch
              ? _startWallTime == null
              : _targetEndTime == null)) {
        throw const FormatException('Missing timer time');
      }
      _sessionLogId = id;
      state = StudyTimerState(
        mode: mode,
        status: status,
        targetSeconds: target,
        remainingSeconds: remaining,
        elapsedSeconds: elapsed,
        selectedSubject: subject,
        courseCode: data['courseCode'] as String?,
        scheduleEntryId: data['entryId'] as String?,
        sessionSaveFailed:
            (data['sessionSaveFailed'] as bool? ?? false) ||
            (data['isSavingSession'] as bool? ?? false),
      );
      if (status == StudyTimerStatus.running) {
        _updateElapsedTime();
        _startTicker();
        AppErrors.background(
          Future.microtask(synchronize),
          'recover study timer',
          notify: true,
        );
      } else if (status == StudyTimerStatus.completed &&
          state.sessionSaveFailed) {
        AppErrors.background(
          Future.microtask(retryCompletedSession),
          'recover completed session',
          notify: true,
        );
      }
    } catch (_, stack) {
      AppErrors.log(
        'Read timer recovery state',
        const AppFailure('Saved timer state is invalid.'),
        stack,
      );
      _persist();
    }
  }

  void _updateElapsedTime() {
    if (state.status != StudyTimerStatus.running) return;
    if (state.mode == StudyTimerMode.stopwatch && _startWallTime != null) {
      state = state.copyWith(
        elapsedSeconds: _clock()
            .difference(_startWallTime!)
            .inSeconds
            .clamp(0, 2147483647),
      );
    } else if (_targetEndTime != null) {
      state = state.copyWith(
        remainingSeconds: _targetEndTime!
            .difference(_clock())
            .inSeconds
            .clamp(0, state.targetSeconds),
      );
    }
  }

  Future<void> synchronize() async {
    if (!mounted || state.status != StudyTimerStatus.running) return;
    _updateElapsedTime();
    if (state.mode != StudyTimerMode.stopwatch && state.remainingSeconds == 0) {
      await _onTimerCompleted();
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      AppErrors.background(synchronize(), 'update study timer', notify: true);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _alarmService.stopAlarm();
    super.dispose();
  }

  void selectSubject(String subject, {String? courseCode, String? entryId}) {
    if (state.status == StudyTimerStatus.running ||
        state.status == StudyTimerStatus.paused ||
        state.isSavingSession ||
        state.sessionSaveFailed)
      return;
    state = state.copyWith(
      selectedSubject: subject,
      courseCode: courseCode,
      scheduleEntryId: entryId,
    );
  }

  void stopAlarm() {
    _alarmService.stopAlarm();
    AppErrors.background(
      _notificationService.cancelStudyTimerAlarm(),
      'update timer notifications',
      notify: true,
    );
  }

  void testDeviceAlarmSound() {
    _alarmService.previewSound();
  }

  void setCustomMinutes(int minutes) {
    if (minutes < 1 ||
        minutes > 180 ||
        state.status == StudyTimerStatus.running ||
        state.status == StudyTimerStatus.paused ||
        state.isSavingSession ||
        state.sessionSaveFailed)
      return;
    _revision++;
    _sessionLogId = const Uuid().v4();
    _ticker?.cancel();
    _alarmService.stopAlarm();
    AppErrors.background(
      _notificationService.cancelStudyTimerAlarm(),
      'update timer notifications',
      notify: true,
    );
    AppErrors.background(
      _notificationService.cancelStudyTimerOngoingNotification(),
      'update timer notifications',
      notify: true,
    );
    final targetSecs = minutes * 60;
    state = state.copyWith(
      mode: StudyTimerMode.custom,
      status: StudyTimerStatus.initial,
      targetSeconds: targetSecs,
      remainingSeconds: targetSecs,
      elapsedSeconds: 0,
    );
  }

  void addMinutes(int minutes) {
    if (state.isSavingSession ||
        state.sessionSaveFailed ||
        state.status == StudyTimerStatus.completed)
      return;
    final extraSecs = minutes * 60;
    final newRemaining = state.remainingSeconds + extraSecs;
    final newTarget = state.targetSeconds + extraSecs;

    if (minutes <= 0 || state.mode == StudyTimerMode.stopwatch) return;
    if (state.status == StudyTimerStatus.running && _targetEndTime != null) {
      _targetEndTime = _targetEndTime!.add(Duration(minutes: minutes));
      final isBreak =
          state.mode == StudyTimerMode.shortBreak5 ||
          state.mode == StudyTimerMode.longBreak15;
      AppErrors.background(
        _notificationService.scheduleStudyTimerAlarm(
          scheduledAt: _targetEndTime!,
          title: isBreak
              ? '☕ Break Finished!'
              : '⏰ Focus Session Finished: ${state.selectedSubject}',
          body: isBreak
              ? 'Ready to get back into focus?'
              : 'Great job! Completed ${(newTarget / 60).round()} min for ${state.selectedSubject}.',
        ),
        'update timer notifications',
        notify: true,
      );
      AppErrors.background(
        _notificationService.updateStudyTimerOngoingNotification(
          endAt: _targetEndTime!,
          subject: state.selectedSubject,
          isBreak: isBreak,
          isStopwatch: false,
        ),
        'update timer notifications',
        notify: true,
      );
    }

    state = state.copyWith(
      targetSeconds: newTarget,
      remainingSeconds: newRemaining,
    );
    _persist();
    HapticFeedback.selectionClick();
  }

  void setMode(StudyTimerMode mode) {
    if (state.status == StudyTimerStatus.running ||
        state.status == StudyTimerStatus.paused ||
        state.isSavingSession ||
        state.sessionSaveFailed)
      return;
    _revision++;
    _sessionLogId = const Uuid().v4();
    _ticker?.cancel();
    _alarmService.stopAlarm();
    AppErrors.background(
      _notificationService.cancelStudyTimerAlarm(),
      'update timer notifications',
      notify: true,
    );
    AppErrors.background(
      _notificationService.cancelStudyTimerOngoingNotification(),
      'update timer notifications',
      notify: true,
    );
    int targetSecs;
    switch (mode) {
      case StudyTimerMode.pomodoro25:
        targetSecs = 25 * 60;
        break;
      case StudyTimerMode.deepFocus50:
        targetSecs = 50 * 60;
        break;
      case StudyTimerMode.custom:
        targetSecs = state.targetSeconds > 0 ? state.targetSeconds : 30 * 60;
        break;
      case StudyTimerMode.shortBreak5:
        targetSecs = 5 * 60;
        break;
      case StudyTimerMode.longBreak15:
        targetSecs = 15 * 60;
        break;
      case StudyTimerMode.stopwatch:
        targetSecs = 0;
        break;
    }

    state = state.copyWith(
      mode: mode,
      status: StudyTimerStatus.initial,
      targetSeconds: targetSecs,
      remainingSeconds: targetSecs,
      elapsedSeconds: 0,
    );
  }

  void start() {
    if (_restoringBackup ||
        state.status == StudyTimerStatus.running ||
        state.isSavingSession ||
        state.sessionSaveFailed)
      return;
    if (state.status == StudyTimerStatus.completed) reset();
    _completedAt = null;

    _alarmService.stopAlarm();
    state = state.copyWith(status: StudyTimerStatus.running);
    HapticFeedback.lightImpact();

    final isBreak =
        state.mode == StudyTimerMode.shortBreak5 ||
        state.mode == StudyTimerMode.longBreak15;

    if (state.mode == StudyTimerMode.stopwatch) {
      _startWallTime = _clock().subtract(
        Duration(seconds: state.elapsedSeconds),
      );
      AppErrors.background(
        _notificationService.updateStudyTimerOngoingNotification(
          endAt: _clock(),
          subject: state.selectedSubject,
          isBreak: false,
          isStopwatch: true,
          stopwatchStartedAt: _startWallTime,
        ),
        'update timer notifications',
        notify: true,
      );
    } else {
      _targetEndTime = _clock().add(Duration(seconds: state.remainingSeconds));
      // Schedule exact system alarm notification that rings even if app is closed or in another app
      AppErrors.background(
        _notificationService.scheduleStudyTimerAlarm(
          scheduledAt: _targetEndTime!,
          title: isBreak
              ? '☕ Break Finished!'
              : '⏰ Focus Session Finished: ${state.selectedSubject}',
          body: isBreak
              ? 'Ready to get back into focus?'
              : 'Great job! You completed ${(state.targetSeconds / 60).round()} min of focus.',
        ),
        'update timer notifications',
        notify: true,
      );
      // Real-time live countdown chronometer on lock screen / notification shade
      AppErrors.background(
        _notificationService.updateStudyTimerOngoingNotification(
          endAt: _targetEndTime!,
          subject: state.selectedSubject,
          isBreak: isBreak,
          isStopwatch: false,
        ),
        'update timer notifications',
        notify: true,
      );
    }

    _persist();
    _startTicker();
  }

  void pause() {
    if (state.status != StudyTimerStatus.running ||
        state.isSavingSession ||
        state.sessionSaveFailed)
      return;
    _updateElapsedTime();
    _ticker?.cancel();
    _alarmService.stopAlarm();
    AppErrors.background(
      _notificationService.cancelStudyTimerAlarm(),
      'update timer notifications',
      notify: true,
    );
    AppErrors.background(
      _notificationService.cancelStudyTimerOngoingNotification(),
      'update timer notifications',
      notify: true,
    );
    state = state.copyWith(status: StudyTimerStatus.paused);
    _persist();
    HapticFeedback.selectionClick();
  }

  void reset() {
    if (state.isSavingSession || state.sessionSaveFailed) return;
    _revision++;
    _sessionLogId = const Uuid().v4();
    _ticker?.cancel();
    _alarmService.stopAlarm();
    AppErrors.background(
      _notificationService.cancelStudyTimerAlarm(),
      'update timer notifications',
      notify: true,
    );
    AppErrors.background(
      _notificationService.cancelStudyTimerOngoingNotification(),
      'update timer notifications',
      notify: true,
    );
    _targetEndTime = null;
    _startWallTime = null;
    state = state.copyWith(
      status: StudyTimerStatus.initial,
      remainingSeconds: state.targetSeconds,
      elapsedSeconds: 0,
    );
    _persist();
    HapticFeedback.selectionClick();
  }

  Future<void> _onTimerCompleted() async {
    if (!mounted || state.status == StudyTimerStatus.completed) return;
    _ticker?.cancel();
    AppErrors.background(
      _notificationService.cancelStudyTimerAlarm(),
      'update timer notifications',
      notify: true,
    );
    AppErrors.background(
      _notificationService.cancelStudyTimerOngoingNotification(),
      'update timer notifications',
      notify: true,
    );
    _completedAt = _targetEndTime ?? _clock();
    _targetEndTime = null;
    _startWallTime = null;

    state = state.copyWith(
      remainingSeconds: 0,
      status: StudyTimerStatus.completed,
      isSavingSession: true,
      sessionSaveFailed: false,
    );
    _persist();

    final completed = state;
    final completedLogId = _sessionLogId;
    // Play device default alarm sound & alert notification
    final isBreak =
        completed.mode == StudyTimerMode.shortBreak5 ||
        completed.mode == StudyTimerMode.longBreak15;
    try {
      await _alarmService.playTimerAlarm(
        title: isBreak ? 'Break Finished' : 'Focus Session Finished',
        body: isBreak
            ? 'Ready to get back into focus?'
            : 'Completed ${(completed.targetSeconds / 60).round()} min for ${completed.selectedSubject}.',
      );
    } catch (error, stack) {
      AppErrors.log('play timer alarm', error, stack);
    }

    // Automatically log completed session into Drift SQLite
    final minutes = (completed.targetSeconds / 60).round();
    if (minutes > 0 &&
        completed.mode != StudyTimerMode.shortBreak5 &&
        completed.mode != StudyTimerMode.longBreak15) {
      final saved = await _logSession(
        minutes: minutes,
        snapshot: completed,
        logId: completedLogId,
      );
      if (mounted && _sessionLogId == completedLogId) {
        state = state.copyWith(
          isSavingSession: false,
          sessionSaveFailed: !saved,
        );
      }
    } else if (mounted && _sessionLogId == completedLogId) {
      state = state.copyWith(isSavingSession: false);
    }
    if (mounted) _persist();
  }

  Future<void> retryCompletedSession() async {
    if (state.status != StudyTimerStatus.completed ||
        state.isSavingSession ||
        !state.sessionSaveFailed)
      return;
    state = state.copyWith(isSavingSession: true);
    if (state.mode == StudyTimerMode.shortBreak5 ||
        state.mode == StudyTimerMode.longBreak15) {
      state = state.copyWith(isSavingSession: false, sessionSaveFailed: false);
      _persist();
      return;
    }
    final snapshot = state;
    final logId = _sessionLogId;
    final saved = await _logSession(
      minutes: (snapshot.targetSeconds / 60).round(),
      snapshot: snapshot,
      logId: logId,
    );
    if (mounted && _sessionLogId == logId) {
      state = state.copyWith(isSavingSession: false, sessionSaveFailed: !saved);
      _persist();
    }
  }

  Future<void> endEarlyAndSave() async {
    if (_loggingSession || state.isSavingSession)
      throw const AppFailure('Your session is still saving. Please wait.');
    final revision = _revision;
    _updateElapsedTime();
    _completedAt ??= _clock();
    _ticker?.cancel();
    state = state.copyWith(
      status: StudyTimerStatus.paused,
      isSavingSession: true,
      sessionSaveFailed: false,
    );
    _persist();
    _alarmService.stopAlarm();
    AppErrors.background(
      _notificationService.cancelStudyTimerAlarm(),
      'update timer notifications',
      notify: true,
    );
    AppErrors.background(
      _notificationService.cancelStudyTimerOngoingNotification(),
      'update timer notifications',
      notify: true,
    );
    _targetEndTime = null;
    _startWallTime = null;
    final seconds = state.mode == StudyTimerMode.stopwatch
        ? state.elapsedSeconds
        : state.targetSeconds - state.remainingSeconds;
    final minutes = (seconds / 60).round();
    final isBreak =
        state.mode == StudyTimerMode.shortBreak5 ||
        state.mode == StudyTimerMode.longBreak15;
    final saved =
        minutes <= 0 || isBreak || await _logSession(minutes: minutes);
    if (!mounted || revision != _revision) return;
    state = state.copyWith(isSavingSession: false, sessionSaveFailed: !saved);
    _persist();
    if (!saved)
      throw const AppFailure(
        'Study session was not saved. Your timer is paused; try saving again.',
      );
    reset();
  }

  Future<void> saveStopwatchSession() => endEarlyAndSave();

  Future<bool> _logSession({
    required int minutes,
    StudyTimerState? snapshot,
    String? logId,
  }) async {
    if (_loggingSession) return false;
    _loggingSession = true;
    final session = snapshot ?? state;
    try {
      await _dao
          .into(_dao.studySessions)
          .insert(
            StudySessionsCompanion(
              id: drift.Value(logId ?? _sessionLogId),
              subjectTitle: drift.Value(session.selectedSubject),
              courseCode: drift.Value(session.courseCode),
              scheduleEntryId: drift.Value(session.scheduleEntryId),
              durationMinutes: drift.Value(minutes),
              sessionType: drift.Value(session.mode.name),
              completedAt: drift.Value(_completedAt ?? _clock()),
            ),
            mode: drift.InsertMode.insertOrIgnore,
          );
      return true;
    } catch (error, stack) {
      AppErrors.log('Save study session', error, stack);
      AppErrors.messengerKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text(
            'Study session was not saved. Try saving again before resetting.',
          ),
        ),
      );
      return false;
    } finally {
      _loggingSession = false;
    }
  }
}

/// Stream of all recorded study sessions.
final allStudySessionsProvider = StreamProvider<List<StudySession>>((ref) {
  return ref.watch(studySessionDaoProvider).watchAll();
});
