import 'package:isked/services/widget_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:isked/core/router/app_router.dart';
import 'package:isked/core/theme/app_theme.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'package:isked/services/initialization_coordinator.dart';
import 'package:isked/services/notification_service.dart';
import 'package:isked/providers/engine_providers.dart';
import 'package:isked/providers/study_timer_provider.dart';
import 'package:isked/core/errors/app_errors.dart';

/// Root application widget.
class IskedApp extends ConsumerStatefulWidget {
  const IskedApp({super.key});

  @override
  ConsumerState<IskedApp> createState() => _IskedAppState();
}

class _IskedAppState extends ConsumerState<IskedApp>
    with WidgetsBindingObserver {
  StreamSubscription<Uri?>? _widgetSubscription;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setupHomeWidgetListener();

    // Run deferred initialization off the critical rendering path after first paint
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (kIsWeb) return;
      AppErrors.background(
        ref.read(initializationCoordinatorProvider).runDeferredInitialization(),
        'initialize app services',
        notify: true,
      );
      ref.read(notificationServiceProvider).requestPermissions().catchError((
        Object error,
      ) {
        debugPrint('Notification permission request failed: $error');
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final subscription = _widgetSubscription;
    if (subscription != null)
      AppErrors.background(subscription.cancel(), 'close widget listener');
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AppErrors.background(
        ref.read(studyTimerProvider.notifier).synchronize(),
        'resume study timer',
        notify: true,
      );
    }
    if (!kIsWeb && state == AppLifecycleState.resumed) {
      _refreshNotifications();
    }
  }

  Future<void> _refreshNotifications() async {
    try {
      await ref.read(notificationServiceProvider).refreshTimeZone();
      if (mounted) ref.invalidate(nativeSyncProvider);
    } catch (e) {
      debugPrint('Notification timezone refresh failed: $e');
    }
  }

  void _setupHomeWidgetListener() {
    if (!WidgetService.supported) return;
    AppErrors.background(
      HomeWidget.initiallyLaunchedFromHomeWidget().then((uri) {
        if (mounted && uri != null) {
          _handleWidgetUri(uri);
        }
      }),
      'read widget launch',
    );

    _widgetSubscription = HomeWidget.widgetClicked.listen(
      (uri) {
        if (mounted && uri != null) {
          _handleWidgetUri(uri);
        }
      },
      onError: (Object error, StackTrace stack) {
        AppErrors.log('Home widget listener', error, stack);
      },
    );
  }

  void _handleWidgetUri(Uri uri) {
    final router = ref.read(appRouterProvider);
    final target = uri.host.isNotEmpty ? uri.host : uri.path;
    if (uri.scheme != 'isked') return;
    if (target == 'event' && uri.pathSegments.length == 1) {
      router.go('/event/${Uri.encodeComponent(uri.pathSegments.first)}');
    } else if (target == 'schedule') {
      router.go('/schedule');
    } else {
      router.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.read(studyTimerProvider);
    ref.watch(nativeSyncProvider);
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(appRouterProvider);
    final resolvedThemeMode = _resolveThemeMode(themeMode);

    return MaterialApp.router(
      title: 'iSked',
      scaffoldMessengerKey: AppErrors.messengerKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: resolvedThemeMode,
      routerConfig: router,
    );
  }

  ThemeMode _resolveThemeMode(String mode) {
    switch (mode) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }
}
