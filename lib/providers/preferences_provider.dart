import 'package:isked/core/errors/app_errors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/services/notification_service.dart';
import 'database_provider.dart';

/// Stream of user preferences.
final preferencesProvider = StreamProvider<UserPreference>((ref) {
  return ref.watch(preferencesDaoProvider).watchPreferences();
});

/// Current theme mode string.
final themeModeProvider = Provider<String>((ref) {
  return ref.watch(preferencesProvider).valueOrNull?.themeMode ?? 'light';
});

/// Whether to use 24-hour time format.
final use24hProvider = Provider<bool>((ref) {
  final format =
      ref.watch(preferencesProvider).valueOrNull?.timeFormat ?? '12h';
  return format == '24h';
});

/// Default schedule view.
final defaultViewProvider = Provider<String>((ref) {
  return ref.watch(preferencesProvider).valueOrNull?.defaultScheduleView ??
      'week';
});

/// Class reminders enabled toggle.
final classRemindersEnabledProvider =
    StateNotifierProvider<ClassRemindersNotifier, bool>((ref) {
      return ClassRemindersNotifier(ref);
    });

class ClassRemindersNotifier extends StateNotifier<bool> {
  final Ref _ref;
  static const _key = 'class_reminders_enabled';

  ClassRemindersNotifier(this._ref) : super(true) {
    AppErrors.background(_load(), 'load settings', notify: true);
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) state = prefs.getBool(_key) ?? true;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(_key, enabled)) {
      throw const AppFailure('Could not save settings. Try again.');
    }
    if (mounted) state = enabled;
    if (mounted && !enabled) {
      await _ref.read(notificationServiceProvider).cancelClassReminders();
    }
  }
}

/// Daily Digest enabled toggle.
final dailyDigestEnabledProvider =
    StateNotifierProvider<DailyDigestNotifier, bool>((ref) {
      return DailyDigestNotifier(ref);
    });

class DailyDigestNotifier extends StateNotifier<bool> {
  static const _key = 'daily_digest_enabled';

  DailyDigestNotifier(Ref ref) : super(false) {
    AppErrors.background(_load(), 'load settings', notify: true);
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) state = prefs.getBool(_key) ?? false;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(_key, enabled)) {
      throw const AppFailure('Could not save settings. Try again.');
    }
    if (mounted) state = enabled;
  }
}

/// Auto-mute / Do Not Disturb toggle state.
final autoMuteEnabledProvider = StateNotifierProvider<AutoMuteNotifier, bool>((
  ref,
) {
  return AutoMuteNotifier();
});

class AutoMuteNotifier extends StateNotifier<bool> {
  static const _key = 'auto_mute_enabled';

  AutoMuteNotifier() : super(false) {
    AppErrors.background(_load(), 'load settings', notify: true);
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) state = prefs.getBool(_key) ?? false;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(_key, enabled)) {
      throw const AppFailure('Could not save settings. Try again.');
    }
    if (mounted) state = enabled;
  }
}

/// Reminder lead time in minutes (e.g. 5, 10, 15, 30, 60).
final reminderLeadMinutesProvider =
    StateNotifierProvider<ReminderLeadMinutesNotifier, int>((ref) {
      return ReminderLeadMinutesNotifier();
    });

class ReminderLeadMinutesNotifier extends StateNotifier<int> {
  static const _key = 'reminder_lead_minutes';

  ReminderLeadMinutesNotifier() : super(15) {
    AppErrors.background(_load(), 'load settings', notify: true);
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) state = prefs.getInt(_key) ?? 15;
  }

  Future<void> setMinutes(int minutes) async {
    if (![5, 10, 15, 30, 60].contains(minutes)) {
      throw ArgumentError.value(minutes);
    }
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setInt(_key, minutes)) {
      throw const AppFailure('Could not save settings. Try again.');
    }
    if (mounted) state = minutes;
  }
}

/// Whether the user has completed or skipped the first-time onboarding flow.
final hasCompletedOnboardingProvider =
    StateNotifierProvider<OnboardingNotifier, bool>((ref) {
      return OnboardingNotifier();
    });

class OnboardingNotifier extends StateNotifier<bool> {
  static const _key = 'has_completed_onboarding';

  OnboardingNotifier() : super(false) {
    AppErrors.background(_load(), 'load settings', notify: true);
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) state = prefs.getBool(_key) ?? false;
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(_key, true)) {
      throw const AppFailure('Could not save settings. Try again.');
    }
    if (mounted) state = true;
  }

  Future<void> resetOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(_key, false)) {
      throw const AppFailure('Could not save settings. Try again.');
    }
    if (mounted) state = false;
  }
}

/// Selected GPA Grading Scale: 'philippine' (1.0-5.0), 'us' (4.0), 'percentage' (100%)
final gpaScaleTypeProvider = StateNotifierProvider<GpaScaleNotifier, String>((
  ref,
) {
  return GpaScaleNotifier(ref.watch(databaseProvider));
});

class GpaScaleNotifier extends StateNotifier<String> {
  static const _key = 'gpa_scale_type';
  final AppDatabase _db;
  late final Future<void> _loaded;

  GpaScaleNotifier(this._db) : super('philippine') {
    _loaded = _load();
    AppErrors.background(_loaded, 'load settings', notify: true);
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) state = prefs.getString(_key) ?? 'philippine';
  }

  Future<void> setScale(String scale) async {
    if (!['philippine', 'us', 'percentage'].contains(scale))
      throw ArgumentError.value(scale);
    await _loaded;
    if (scale == state) return;
    if (await (_db.select(_db.grades)..limit(1)).getSingleOrNull() != null) {
      throw const AppFailure(
        'The grading scale cannot change while grades are recorded. Export a backup before removing grades to use another scale.',
      );
    }
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_key, scale)) {
      throw const AppFailure('Could not save settings. Try again.');
    }
    if (mounted) state = scale;
  }
}
