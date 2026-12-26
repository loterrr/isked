import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isked/services/notification_service.dart';

/// Service coordinator that organizes app initialization into:
/// 1. Critical (Pre-runApp synchronous or pre-warmed)
/// 2. Deferred (Run asynchronously after the first UI shell frame is rendered)
/// 3. Lazy (Initialized on-demand when the user opens specific features)
final initializationCoordinatorProvider = Provider<InitializationCoordinator>((
  ref,
) {
  return InitializationCoordinator(ref);
});

class InitializationCoordinator {
  final Ref _ref;
  bool _deferredInitialized = false;

  InitializationCoordinator(this._ref);

  Future<void>? _initialization;

  /// Failed initialization remains retryable; all callers observe its future.
  Future<void> runDeferredInitialization() async {
    if (_deferredInitialized) return;
    await (_initialization ??= _initialize().whenComplete(
      () => _initialization = null,
    ));
  }

  Future<void> _initialize() async {
    await _ref.read(notificationServiceProvider).initialize();
    _deferredInitialized = true;
  }
}
