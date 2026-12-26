import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isked/core/errors/app_errors.dart';

final audioAlarmServiceProvider = Provider<AudioAlarmService>((ref) {
  return AudioAlarmService();
});

/// Service managing device-default native alarm sound playback, ringtones, and haptics.
class AudioAlarmService {
  static const _channel = MethodChannel('com.isked.alarm/audio');
  bool _isPlaying = false;

  bool get isPlaying => _isPlaying;

  /// Plays the device default native alarm sound via Android RingtoneManager.
  Future<void> playTimerAlarm({
    String title = 'Time is up!',
    String body = 'Your study focus block is complete.',
  }) async {
    _isPlaying = true;

    try {
      await _channel.invokeMethod('playAlarm');
    } catch (_) {
      try {
        await SystemSound.play(SystemSoundType.alert);
      } catch (error, stack) {
        _isPlaying = false;
        AppErrors.log('Play timer sound', error, stack);
      }
    }

    try {
      await HapticFeedback.heavyImpact();
      AppErrors.background(
        Future<void>.delayed(
          const Duration(milliseconds: 300),
          () => HapticFeedback.heavyImpact(),
        ),
        'vibrate timer',
      );
      AppErrors.background(
        Future<void>.delayed(
          const Duration(milliseconds: 600),
          () => HapticFeedback.heavyImpact(),
        ),
        'vibrate timer',
      );
    } catch (_) {}
  }

  /// Plays a quick preview of the device's default alarm sound for 3.5 seconds.
  Future<void> previewSound() async {
    try {
      await HapticFeedback.mediumImpact();
      await _channel.invokeMethod('playAlarm');
      // Auto-stop preview after 3.5 seconds if session is not active
      Future.delayed(const Duration(milliseconds: 3500), () {
        if (!_isPlaying) {
          stopAlarm();
        }
      });
    } catch (_) {
      try {
        await SystemSound.play(SystemSoundType.alert);
      } catch (_) {}
    }
  }

  /// Stops the alarm sound immediately.
  Future<void> stopAlarm() async {
    _isPlaying = false;
    try {
      await _channel.invokeMethod('stopAlarm');
    } catch (_) {}
  }

  void dispose() {
    stopAlarm();
  }
}
