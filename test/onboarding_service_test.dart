import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isked/services/onboarding_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('OnboardingService Tests', () {
    late SharedPreferences prefs;
    late OnboardingService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      service = OnboardingService(prefs);
    });

    test(
      'Initial state: tour not completed, hints should not show before tour',
      () {
        expect(service.hasCompletedTour, isFalse);
        expect(
          service.shouldShowHint(OnboardingService.hintDashboardScan),
          isFalse,
        );
      },
    );

    test(
      'After tour is completed, all unseen hints should be eligible to show',
      () async {
        await service.completeTour();
        expect(service.hasCompletedTour, isTrue);
        expect(
          service.shouldShowHint(OnboardingService.hintDashboardScan),
          isTrue,
        );
        expect(service.shouldShowHint(OnboardingService.hintAddTask), isTrue);
        expect(
          service.shouldShowHint(OnboardingService.hintTimetableGrid),
          isTrue,
        );
        expect(
          service.shouldShowHint(OnboardingService.hintGpaSimulator),
          isTrue,
        );
        expect(
          service.shouldShowHint(OnboardingService.hintFocusSubjectTag),
          isTrue,
        );
      },
    );

    test('Marking hint as seen prevents it from showing again', () async {
      await service.completeTour();
      expect(
        service.shouldShowHint(OnboardingService.hintDashboardScan),
        isTrue,
      );

      await service.markHintSeen(OnboardingService.hintDashboardScan);
      expect(
        service.shouldShowHint(OnboardingService.hintDashboardScan),
        isFalse,
      );

      // Other hints remain unaffected
      expect(service.shouldShowHint(OnboardingService.hintAddTask), isTrue);
    });

    test('Resetting all hints allows them to show again', () async {
      await service.completeTour();
      await service.markHintSeen(OnboardingService.hintDashboardScan);
      await service.markHintSeen(OnboardingService.hintAddTask);
      expect(
        service.shouldShowHint(OnboardingService.hintDashboardScan),
        isFalse,
      );
      expect(service.shouldShowHint(OnboardingService.hintAddTask), isFalse);

      await service.resetAllHints();
      expect(
        service.shouldShowHint(OnboardingService.hintDashboardScan),
        isTrue,
      );
      expect(service.shouldShowHint(OnboardingService.hintAddTask), isTrue);
    });

    test('Resetting tour marks tour incomplete', () async {
      await service.completeTour();
      expect(service.hasCompletedTour, isTrue);

      await service.resetTour();
      expect(service.hasCompletedTour, isFalse);
    });
  });
}
