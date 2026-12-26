import 'package:flutter_test/flutter_test.dart';
import 'package:isked/domain/engine/gpa_calculator.dart';

void main() {
  test('feasibility uses unrounded required grades at each scale boundary', () {
    for (final input in [
      (scale: GpaScaleType.us4Point, grade: 3.0, units: 18.1, target: 3.5),
      (
        scale: GpaScaleType.philippine5Point,
        grade: 2.0,
        units: 18.1,
        target: 1.5,
      ),
      (scale: GpaScaleType.percentage, grade: 90.0, units: 18.01, target: 95.0),
    ]) {
      final current = GpaCalculator.calculate(
        courses: [(grade: input.grade, units: input.units, isPassed: true)],
        scaleType: input.scale,
      );
      final result = GpaCalculator.calculateWhatIf(
        currentSummary: current,
        targetGpa: input.target,
        remainingUnits: 18,
        scaleType: input.scale,
      );
      expect(
        result.feasibility,
        WhatIfFeasibility.impossible,
        reason: input.scale.name,
      );
    }
  });
  group('GpaCalculator Multi-Scale & Honors Tests', () {
    test('Calculates weighted GPA on Philippine 1.0-5.0 scale', () {
      final courses = [
        (grade: 1.0, units: 3.0, isPassed: true), // 3.0 points
        (grade: 1.25, units: 3.0, isPassed: true), // 3.75 points
        (grade: 1.5, units: 3.0, isPassed: true), // 4.5 points
        (grade: 2.0, units: 3.0, isPassed: true), // 6.0 points
      ];
      // Total points = 17.25, Total units = 12.0 -> GPA = 1.4375 -> rounded 1.44

      final result = GpaCalculator.calculate(
        courses: courses,
        scaleType: GpaScaleType.philippine5Point,
      );

      expect(result.totalUnits, 12.0);
      expect(result.gpa, 1.44);
      expect(result.passedSubjects, 4);
      expect(result.failedSubjects, 0);
      expect(result.honorsStanding, contains('Magna Cum Laude'));
    });

    test('Calculates Summa Cum Laude standing on 1.0-5.0 scale', () {
      final courses = [
        (grade: 1.0, units: 3.0, isPassed: true),
        (grade: 1.25, units: 3.0, isPassed: true),
      ];
      // GPA = (3.0 + 3.75) / 6 = 1.125 -> 1.13

      final result = GpaCalculator.calculate(
        courses: courses,
        scaleType: GpaScaleType.philippine5Point,
      );

      expect(result.gpa, 1.13);
      expect(result.honorsStanding, contains('Summa Cum Laude'));
    });

    test('Calculates weighted GPA on US 4.0 scale', () {
      final courses = [
        (grade: 4.0, units: 3.0, isPassed: true), // 12
        (grade: 3.7, units: 4.0, isPassed: true), // 14.8
        (grade: 3.5, units: 3.0, isPassed: true), // 10.5
      ];
      // Total points = 37.3 / 10 = 3.73

      final result = GpaCalculator.calculate(
        courses: courses,
        scaleType: GpaScaleType.us4Point,
      );

      expect(result.totalUnits, 10.0);
      expect(result.gpa, 3.73);
      expect(result.honorsStanding, contains('Magna Cum Laude'));
    });

    test('Handles empty courses gracefully', () {
      final result = GpaCalculator.calculate(
        courses: [],
        scaleType: GpaScaleType.philippine5Point,
      );

      expect(result.gpa, 0.0);
      expect(result.totalUnits, 0.0);
      expect(result.honorsStanding, 'No grades yet');
    });

    test(
      'What-If Simulator: Calculates achievable required grade on Philippine scale',
      () {
        // Current: 15 units with 1.50 GPA = 22.5 total points
        // Target: 1.35 across 15 remaining units -> Target total points = 1.35 * 30 = 40.5
        // Remaining points needed = 40.5 - 22.5 = 18.0 -> Required grade = 18.0 / 15 = 1.20
        const current = GpaSummary(
          gpa: 1.50,
          totalUnits: 15.0,
          totalGradePoints: 22.5,
          totalSubjects: 5,
          passedSubjects: 5,
          failedSubjects: 0,
          scaleType: GpaScaleType.philippine5Point,
          honorsStanding: 'Magna Cum Laude Standing',
        );

        final result = GpaCalculator.calculateWhatIf(
          currentSummary: current,
          targetGpa: 1.35,
          remainingUnits: 15.0,
          scaleType: GpaScaleType.philippine5Point,
        );

        expect(result.feasibility, WhatIfFeasibility.achievable);
        expect(result.requiredGrade, 1.20);
        expect(
          result.message,
          contains('1.20 average across your next 15.0 units'),
        );
      },
    );

    test(
      'What-If Simulator: Identifies impossible target on Philippine scale (< 1.00)',
      () {
        // Current: 30 units with 2.50 GPA = 75 points
        // Target: 1.10 with only 6 units remaining -> Total units = 36 * 1.10 = 39.6 points
        // Remaining points = 39.6 - 75 = -35.4 points -> Required grade < 0 (impossible)
        const current = GpaSummary(
          gpa: 2.50,
          totalUnits: 30.0,
          totalGradePoints: 75.0,
          totalSubjects: 10,
          passedSubjects: 10,
          failedSubjects: 0,
          scaleType: GpaScaleType.philippine5Point,
          honorsStanding: 'In Good Standing',
        );

        final result = GpaCalculator.calculateWhatIf(
          currentSummary: current,
          targetGpa: 1.10,
          remainingUnits: 6.0,
          scaleType: GpaScaleType.philippine5Point,
        );

        expect(result.feasibility, WhatIfFeasibility.impossible);
        expect(
          result.message,
          contains('exceeds the perfect 1.00 grade ceiling'),
        );
      },
    );

    test('What-If Simulator: Identifies achievable target on US 4.0 scale', () {
      // Current: 20 units with 3.50 GPA = 70 points
      // Target: 3.70 with 20 remaining units -> Total points = 3.70 * 40 = 148 points
      // Remaining points = 148 - 70 = 78 -> Required grade = 78 / 20 = 3.90
      const current = GpaSummary(
        gpa: 3.50,
        totalUnits: 20.0,
        totalGradePoints: 70.0,
        totalSubjects: 6,
        passedSubjects: 6,
        failedSubjects: 0,
        scaleType: GpaScaleType.us4Point,
        honorsStanding: 'Cum Laude Standing',
      );

      final result = GpaCalculator.calculateWhatIf(
        currentSummary: current,
        targetGpa: 3.70,
        remainingUnits: 20.0,
        scaleType: GpaScaleType.us4Point,
      );

      expect(result.feasibility, WhatIfFeasibility.achievable);
      expect(result.requiredGrade, 3.90);
    });
  });
}
