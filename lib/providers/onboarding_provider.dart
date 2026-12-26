import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isked/services/onboarding_service.dart';

/// Pre-warmed SharedPreferences instance provider, overridden in ProviderScope at startup.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden with pre-warmed instance in ProviderScope',
  );
});

/// Central OnboardingService provider.
final onboardingServiceProvider = Provider<OnboardingService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return OnboardingService(prefs);
});

/// Reactive StateNotifier for tracking and updating contextual hint dismissals across UI.
final contextualHintProvider =
    StateNotifierProvider<ContextualHintNotifier, Map<String, bool>>((ref) {
      final service = ref.watch(onboardingServiceProvider);
      return ContextualHintNotifier(service);
    });

class ContextualHintNotifier extends StateNotifier<Map<String, bool>> {
  final OnboardingService _service;

  ContextualHintNotifier(this._service) : super(_service.getHintStatuses());

  bool shouldShowHint(String hintKey) {
    if (!_service.hasCompletedTour) return false;
    return !(state[hintKey] ?? false);
  }

  Future<void> dismissHint(String hintKey) async {
    await _service.markHintSeen(hintKey);
    if (mounted) state = {...state, hintKey: true};
  }

  Future<void> resetAllHints() async {
    await _service.resetAllHints();
    if (mounted) state = _service.getHintStatuses();
  }

  Future<void> completeTour() async {
    await _service.completeTour();
    if (mounted) state = _service.getHintStatuses();
  }

  Future<void> resetTour() async {
    await _service.resetTour();
    if (mounted) state = _service.getHintStatuses();
  }
}
