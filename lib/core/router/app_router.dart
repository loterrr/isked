import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:isked/screens/splash/splash_screen.dart';
import 'package:isked/screens/onboarding/onboarding_screen.dart';
import 'package:isked/screens/grades/grades_screen.dart';
import 'package:isked/screens/timer/study_timer_screen.dart';
import 'package:isked/screens/timer/focus_session_screen.dart';
import 'package:isked/screens/dashboard/dashboard_screen.dart';
import 'package:isked/screens/schedule/schedule_screen.dart';
import 'package:isked/screens/schedule/event_detail_screen.dart';
import 'package:isked/screens/schedule/event_form_screen.dart';
import 'package:isked/screens/schedule/manage_schedules_screen.dart';
import 'package:isked/screens/schedule/schedule_detail_screen.dart';
import 'package:isked/screens/schedule/shift_pattern_screen.dart';
import 'package:isked/screens/import/import_screen.dart';
import 'package:isked/screens/import/scan_screen.dart';
import 'package:isked/screens/import/crop_screen.dart';
import 'package:isked/screens/import/processing_screen.dart';
import 'package:isked/screens/import/review_screen.dart';
import 'package:isked/screens/tools/tools_screen.dart';
import 'package:isked/screens/settings/settings_screen.dart';
import 'package:isked/screens/settings/model_manager_screen.dart';
import 'package:isked/components/bottom_navigation.dart';
import 'package:isked/services/extraction/schedule_parser.dart';
import 'package:isked/providers/onboarding_provider.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Creates a GoRouter instance configured with synchronous initial location determination.
GoRouter createRouter({required bool hasCompletedTour}) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    errorBuilder: (context, state) => const _RouteFailure(
      message: 'This page is unavailable.',
      destination: '/',
      label: 'Dashboard',
    ),
    initialLocation: hasCompletedTour ? '/' : '/onboarding',
    routes: [
      // Splash screen animation route
      GoRoute(
        path: '/splash',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => NoTransitionPage(
          child: SplashScreen(
            onComplete: () {
              if (context.mounted) {
                if (hasCompletedTour) {
                  context.go('/');
                } else {
                  context.go('/onboarding');
                }
              }
            },
          ),
        ),
      ),

      // First-time user interactive Onboarding route
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: OnboardingScreen()),
      ),

      // Full-screen Grade & GPA Tracker route
      GoRoute(
        path: '/grades',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const GradesScreen(),
      ),

      // Full-screen Study Timer & Pomodoro Tracker route
      GoRoute(
        path: '/study-timer',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const StudyTimerScreen(),
      ),

      // Distraction-Free Zen Focus Screen route
      GoRoute(
        path: '/study-timer/focus',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const FocusSessionScreen(),
      ),

      // Each tab retains its navigation and screen state while switching tabs.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const DashboardScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/schedule',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const ScheduleScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'details/:id',
                    builder: (context, state) => ScheduleDetailScreen(
                      scheduleId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/import',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const ImportScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tools',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const ToolsScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const SettingsScreen(),
                ),
              ),
            ],
          ),
        ],
      ),

      // Full-screen routes (outside shell/bottom nav)
      // NOTE: /event/new MUST come before /event/:id to prevent GoRouter
      // from matching 'new' as an :id parameter.
      GoRoute(
        path: '/event/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final scheduleId = state.uri.queryParameters['scheduleId'];
          return EventFormScreen(scheduleId: scheduleId);
        },
      ),
      GoRoute(
        path: '/event/new/:scheduleId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final scheduleId = state.pathParameters['scheduleId'];
          return EventFormScreen(scheduleId: scheduleId);
        },
      ),
      GoRoute(
        path: '/event/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final eventId = state.pathParameters['id']!;
          return EventDetailScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/event/:id/edit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final eventId = state.pathParameters['id']!;
          return EventFormScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/schedules/manage',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ManageSchedulesScreen(),
      ),
      GoRoute(
        path: '/schedule/patterns',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ShiftPatternScreen(),
      ),
      GoRoute(
        path: '/schedules/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final scheduleId = state.pathParameters['id']!;
          return ScheduleDetailScreen(scheduleId: scheduleId);
        },
      ),
      GoRoute(
        path: '/import/scan',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ScanScreen(),
      ),
      GoRoute(
        path: '/import/crop',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final imagePath = state.extra is String
              ? state.extra as String
              : null;
          if (imagePath == null || imagePath.isEmpty)
            return const _RouteFailure(
              message: 'Select an image before scanning.',
              destination: '/import',
              label: 'Choose image',
            );
          return CropScreen(imagePath: imagePath ?? '');
        },
      ),
      GoRoute(
        path: '/import/processing',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final imagePath = state.extra is String
              ? state.extra as String
              : null;
          if (imagePath == null || imagePath.isEmpty)
            return const _RouteFailure(
              message: 'Select an image before scanning.',
              destination: '/import',
              label: 'Choose image',
            );
          return ProcessingScreen(imagePath: imagePath ?? '');
        },
      ),
      GoRoute(
        path: '/import/review',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final result = state.extra;
          if (result is! ExtractionResult)
            return const _RouteFailure(
              message: 'Scan results are unavailable. Scan the image again.',
              destination: '/import',
              label: 'Scan again',
            );
          return ReviewScreen(extractionResult: result);
        },
      ),
      GoRoute(
        path: '/settings/models',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ModelManagerScreen(),
      ),
    ],
  );
}

/// Riverpod provider for GoRouter, resolving initial route synchronously from pre-warmed state.
final appRouterProvider = Provider<GoRouter>((ref) {
  final onboardingService = ref.watch(onboardingServiceProvider);
  return createRouter(hasCompletedTour: onboardingService.hasCompletedTour);
});

/// Default router instance for backward compatibility.
final appRouter = createRouter(hasCompletedTour: false);

class _RouteFailure extends StatelessWidget {
  final String message, destination, label;
  const _RouteFailure({
    required this.message,
    required this.destination,
    required this.label,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.go(destination),
              child: Text(label),
            ),
          ],
        ),
      ),
    ),
  );
}
