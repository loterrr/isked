import 'package:isked/core/errors/app_errors.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centralized service managing first-time user tour completion and contextual feature discovery hints.
class OnboardingService {
  static const String keyHasCompletedTour = 'has_completed_onboarding';

  // Contextual Hint Keys
  static const String hintDashboardScan = 'hint_dashboard_scan';
  static const String hintAddTask = 'hint_add_task';
  static const String hintTimetableGrid = 'hint_timetable_grid';
  static const String hintExportSchedule = 'hint_export_schedule';
  static const String hintGpaSimulator = 'hint_gpa_simulator';
  static const String hintFocusSubjectTag = 'hint_focus_subject_tag';

  static const List<String> allHintKeys = [
    hintDashboardScan,
    hintAddTask,
    hintTimetableGrid,
    hintExportSchedule,
    hintGpaSimulator,
    hintFocusSubjectTag,
  ];

  final SharedPreferences _prefs;

  OnboardingService(this._prefs);

  /// Check whether the welcome walkthrough tour has been completed.
  bool get hasCompletedTour => _prefs.getBool(keyHasCompletedTour) ?? false;

  /// Mark welcome walkthrough tour as completed.
  Future<bool> completeTour() async {
    if (!await _prefs.setBool(keyHasCompletedTour, true))
      throw const AppFailure('Could not save settings. Try again.');
    return true;
  }

  /// Reset welcome walkthrough tour (e.g. for replaying from settings).
  Future<bool> resetTour() async {
    if (!await _prefs.setBool(keyHasCompletedTour, false))
      throw const AppFailure('Could not save settings. Try again.');
    return true;
  }

  /// Check whether a contextual feature discovery hint should be displayed.
  /// A hint is only shown if the welcome tour has been completed and the hint hasn't been seen/dismissed yet.
  bool shouldShowHint(String hintKey) {
    if (!hasCompletedTour) return false;
    final seen = _prefs.getBool('seen_$hintKey') ?? false;
    return !seen;
  }

  /// Mark a specific contextual hint as seen/dismissed.
  Future<bool> markHintSeen(String hintKey) async {
    if (!await _prefs.setBool('seen_$hintKey', true))
      throw const AppFailure('Could not save settings. Try again.');
    return true;
  }

  /// Reset all contextual hints so they appear again on next discovery.
  Future<void> resetAllHints() async {
    for (final key in allHintKeys) {
      if (!await _prefs.remove('seen_$key'))
        throw const AppFailure('Could not reset hints. Try again.');
    }
  }

  /// Returns a snapshot of all hint statuses for debugging or settings display.
  Map<String, bool> getHintStatuses() {
    return {
      for (final key in allHintKeys) key: _prefs.getBool('seen_$key') ?? false,
    };
  }
}
