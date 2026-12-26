import 'package:flutter_test/flutter_test.dart';
import 'package:isked/providers/study_timer_provider.dart';

void main() {
  group('Study Timer & Pomodoro Tests', () {
    test('StudyTimerState initial formatting and defaults', () {
      const state = StudyTimerState(
        mode: StudyTimerMode.pomodoro25,
        status: StudyTimerStatus.initial,
        remainingSeconds: 25 * 60,
        targetSeconds: 25 * 60,
        elapsedSeconds: 0,
        selectedSubject: 'CS 101',
      );

      expect(state.formattedTime, '25:00');
      expect(state.progress, 0.0);
      expect(state.selectedSubject, 'CS 101');
    });

    test('StudyTimerState calculates progress accurately', () {
      const state = StudyTimerState(
        mode: StudyTimerMode.pomodoro25,
        status: StudyTimerStatus.running,
        remainingSeconds: 12 * 60 + 30, // 750s remaining of 1500s -> 50%
        targetSeconds: 25 * 60,
        elapsedSeconds: 0,
        selectedSubject: 'Math 53',
      );

      expect(state.formattedTime, '12:30');
      expect(state.progress, closeTo(0.5, 0.01));
    });

    test('StudyTimerState stopwatch format', () {
      const state = StudyTimerState(
        mode: StudyTimerMode.stopwatch,
        status: StudyTimerStatus.running,
        remainingSeconds: 0,
        targetSeconds: 0,
        elapsedSeconds: 3665, // 61 min 5 sec -> 61:05
        selectedSubject: 'General Study',
      );

      expect(state.formattedTime, '61:05');
      expect(state.progress, 1.0);
    });

    test('StudyTimerState custom focus mode formatting and progress', () {
      const state = StudyTimerState(
        mode: StudyTimerMode.custom,
        status: StudyTimerStatus.running,
        remainingSeconds: 15 * 60,
        targetSeconds: 45 * 60,
        elapsedSeconds: 0,
        selectedSubject: 'Physics 71',
      );

      expect(state.formattedTime, '15:00');
      expect(state.progress, closeTo(0.666, 0.01));
    });

    test('StudyTimerState state copyWith retains parameters correctly', () {
      const state = StudyTimerState(
        mode: StudyTimerMode.pomodoro25,
        status: StudyTimerStatus.initial,
        remainingSeconds: 25 * 60,
        targetSeconds: 25 * 60,
        elapsedSeconds: 0,
        selectedSubject: 'Bio 11',
      );

      final updated = state.copyWith(
        status: StudyTimerStatus.running,
        remainingSeconds: 20 * 60,
        selectedSubject: 'Chem 16',
      );
      expect(updated.status, StudyTimerStatus.running);
      expect(updated.remainingSeconds, 20 * 60);
      expect(updated.selectedSubject, 'Chem 16');
    });
  });
}
