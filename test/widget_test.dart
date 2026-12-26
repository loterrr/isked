import 'package:drift/native.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isked/app.dart';
import 'package:isked/providers/onboarding_provider.dart';
import 'package:isked/screens/onboarding/onboarding_screen.dart';
import 'package:isked/screens/dashboard/dashboard_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'First-time user launch routes directly to interactive OnboardingScreen',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'has_completed_onboarding': false,
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            databaseProvider.overrideWithValue(db),
          ],
          child: const IskedApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      // Verify OnboardingScreen is active on first-time launch
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.text('Your Schedule,\nMade Simple.'), findsOneWidget);

      // Clean unmount
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 1));
      await tester.runAsync(db.close);
    },
  );

  testWidgets(
    'Returning user launch routes directly to DashboardScreen instantly',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'has_completed_onboarding': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            databaseProvider.overrideWithValue(db),
          ],
          child: const IskedApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      // Verify DashboardScreen is active immediately without splash delay
      expect(find.byType(DashboardScreen), findsOneWidget);

      // Clean unmount
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 1));
      await tester.runAsync(db.close);
    },
  );
}
