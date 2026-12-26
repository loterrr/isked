import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isked/components/neo_brutalist/neo_coach_mark.dart';
import 'package:isked/components/neo_brutalist/skeleton_loader.dart';
import 'package:isked/components/empty_state.dart';
import 'package:isked/providers/onboarding_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('NeoCoachMark renders when hint is active and dismisses on tap', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          home: Scaffold(
            body: NeoCoachMark(
              hintKey: 'test_hint',
              title: 'Discover Timetable',
              message: 'Tap here to see your daily classes',
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    // Verify coach mark content is visible
    expect(find.text('Discover Timetable'), findsOneWidget);
    expect(find.text('Tap here to see your daily classes'), findsOneWidget);
    expect(find.text('Got it ✦'), findsOneWidget);

    // Tap "Got it ✦" to dismiss
    await tester.tap(find.text('Got it ✦'));
    await tester.pump(const Duration(milliseconds: 100));

    // Verify coach mark is dismissed and removed from view
    expect(find.text('Discover Timetable'), findsNothing);
  });

  testWidgets('EmptyState renders custom badge, title, subtitle and action', (
    WidgetTester tester,
  ) async {
    bool actionTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: Icons.calendar_today_rounded,
            title: 'No Classes Today',
            subtitle: 'Enjoy your free weekend!',
            badgeText: 'FREE DAY ✦',
            actionLabel: '+ Add Class',
            onAction: () {
              actionTapped = true;
            },
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('FREE DAY ✦'), findsOneWidget);
    expect(find.text('No Classes Today'), findsOneWidget);
    expect(find.text('Enjoy your free weekend!'), findsOneWidget);
    expect(find.text('+ Add Class'), findsOneWidget);

    await tester.tap(find.text('+ Add Class'));
    expect(actionTapped, isTrue);
  });

  testWidgets('NeoSkeletonCard renders with animated shimmer box elements', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: NeoSkeletonCard(height: 140, isHero: true)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(NeoSkeletonCard), findsOneWidget);
    expect(find.byType(NeoSkeletonBox), findsWidgets);
  });
}
