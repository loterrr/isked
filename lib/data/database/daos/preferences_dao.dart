import 'package:drift/drift.dart';
import '../app_database.dart';

part 'preferences_dao.g.dart';

/// Data access for [UserPreferences] table (singleton row).
@DriftAccessor(tables: [UserPreferences])
class PreferencesDao extends DatabaseAccessor<AppDatabase>
    with _$PreferencesDaoMixin {
  PreferencesDao(super.db);

  /// Watch the user preferences (single row).
  Stream<UserPreference> watchPreferences() {
    return (select(userPreferences)..limit(1)).watchSingle();
  }

  /// Get current preferences.
  Future<UserPreference> getPreferences() {
    return (select(userPreferences)..limit(1)).getSingle();
  }

  /// Update preferences.
  Future<void> updatePreferences(UserPreferencesCompanion prefs) {
    return (update(userPreferences)).write(prefs);
  }

  /// Update theme mode.
  Future<void> setThemeMode(String mode) {
    return updatePreferences(UserPreferencesCompanion(themeMode: Value(mode)));
  }

  /// Update time format.
  Future<void> setTimeFormat(String format) {
    return updatePreferences(
      UserPreferencesCompanion(timeFormat: Value(format)),
    );
  }

  /// Update default schedule view.
  Future<void> setDefaultView(String view) {
    return updatePreferences(
      UserPreferencesCompanion(defaultScheduleView: Value(view)),
    );
  }
}
