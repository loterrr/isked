import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:isked/data/database/app_database.dart';

/// Service responsible for managing Class-time Do Not Disturb (Auto-Mute) mode.
/// When enabled, provides smart notifications and feedback during active lecture/class periods.
class AutoMuteService {
  AutoMuteService._();

  static bool _wasInClass = false;

  /// Evaluates the current class state and triggers auto-mute behaviors if enabled.
  static Future<void> handleClassTransition({
    required bool isAutoMuteEnabled,
    required ScheduleEntry? currentClass,
  }) async {
    if (!isAutoMuteEnabled) {
      _wasInClass = false;
      return;
    }

    final isInClass = currentClass != null;

    if (isInClass && !_wasInClass) {
      // 🔕 Transitioned into class -> Trigger Auto-Mute
      _wasInClass = true;
      try {
        await HapticFeedback.heavyImpact();
      } catch (e) {
        debugPrint('AutoMuteService haptic feedback error: $e');
      }
      debugPrint(
        'AutoMute: Active class in session (${currentClass.title}). Transition vibration delivered.',
      );
    } else if (!isInClass && _wasInClass) {
      // 🔔 Transitioned out of class -> Restore normal sound
      _wasInClass = false;
      try {
        await HapticFeedback.mediumImpact();
      } catch (e) {
        debugPrint('AutoMuteService haptic feedback error: $e');
      }
      debugPrint('AutoMute: Class finished. End-of-class vibration delivered.');
    }
  }
}
