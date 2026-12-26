import 'package:flutter_test/flutter_test.dart';
import 'package:isked/domain/engine/gpa_calculator.dart';

void main() {
  group('GpaCalculator.computeProgressionTrend', () {
    test(
      'orders labeled terms chronologically regardless of subject insertion',
      () {
        final trend = GpaCalculator.computeProgressionTrend(
          courses: [
            (
              term: 'Spring 2025',
              grade: 2.0,
              units: 3.0,
              isPassed: true,
              createdAt: DateTime(2026),
            ),
            (
              term: 'Fall 2024',
              grade: 1.0,
              units: 3.0,
              isPassed: true,
              createdAt: DateTime(2026, 2),
            ),
          ],
        );
        expect(trend.map((p) => p.termName), ['Fall 2024', 'Spring 2025']);
        expect(trend.map((p) => p.cumulativeGpa), [1.0, 1.5]);
      },
    );
    test('returns empty list for empty courses', () {
      final trend = GpaCalculator.computeProgressionTrend(courses: []);
      expect(trend, isEmpty);
    });

    test('computes single term progression correctly', () {
      final courses = [
        (
          term: '1st Sem 2024-2025',
          grade: 1.25,
          units: 3.0,
          isPassed: true,
          createdAt: DateTime(2024, 8, 1),
        ),
        (
          term: '1st Sem 2024-2025',
          grade: 1.50,
          units: 3.0,
          isPassed: true,
          createdAt: DateTime(2024, 8, 2),
        ),
      ];

      final trend = GpaCalculator.computeProgressionTrend(
        courses: courses,
        scaleType: GpaScaleType.philippine5Point,
      );

      expect(trend.length, 1);
      final p1 = trend.first;
      expect(p1.termName, '1st Sem 2024-2025');
      expect(p1.termGpa, 1.38); // (1.25*3 + 1.50*3) / 6 = 1.375 -> 1.38
      expect(p1.cumulativeGpa, 1.38);
      expect(p1.termUnits, 6.0);
      expect(p1.cumulativeUnits, 6.0);
      expect(p1.subjectCount, 2);
    });

    test(
      'computes multi-term running cumulative GPA curve across 3 semesters',
      () {
        final courses = [
          // Semester 1: 6 units, GPA: 1.00
          (
            term: '1st Sem 2024-2025',
            grade: 1.00,
            units: 3.0,
            isPassed: true,
            createdAt: DateTime(2024, 8, 1),
          ),
          (
            term: '1st Sem 2024-2025',
            grade: 1.00,
            units: 3.0,
            isPassed: true,
            createdAt: DateTime(2024, 8, 2),
          ),
          // Semester 2: 6 units, Term GPA: 2.00
          (
            term: '2nd Sem 2024-2025',
            grade: 2.00,
            units: 3.0,
            isPassed: true,
            createdAt: DateTime(2025, 1, 1),
          ),
          (
            term: '2nd Sem 2024-2025',
            grade: 2.00,
            units: 3.0,
            isPassed: true,
            createdAt: DateTime(2025, 1, 2),
          ),
          // Semester 3: 6 units, Term GPA: 1.50
          (
            term: '1st Sem 2025-2026',
            grade: 1.50,
            units: 6.0,
            isPassed: true,
            createdAt: DateTime(2025, 8, 1),
          ),
        ];

        final trend = GpaCalculator.computeProgressionTrend(
          courses: courses,
          scaleType: GpaScaleType.philippine5Point,
        );

        expect(trend.length, 3);

        // Term 1
        expect(trend[0].termName, '1st Sem 2024-2025');
        expect(trend[0].termGpa, 1.00);
        expect(trend[0].cumulativeGpa, 1.00);
        expect(trend[0].cumulativeUnits, 6.0);

        // Term 2: (6*1.0 + 6*2.0)/12 = 1.50
        expect(trend[1].termName, '2nd Sem 2024-2025');
        expect(trend[1].termGpa, 2.00);
        expect(trend[1].cumulativeGpa, 1.50);
        expect(trend[1].cumulativeUnits, 12.0);

        // Term 3: (6*1.0 + 6*2.0 + 6*1.5)/18 = 27/18 = 1.50
        expect(trend[2].termName, '1st Sem 2025-2026');
        expect(trend[2].termGpa, 1.50);
        expect(trend[2].cumulativeGpa, 1.50);
        expect(trend[2].cumulativeUnits, 18.0);
      },
    );

    test('handles US 4.0 grading scale correctly', () {
      final courses = [
        (
          term: 'Fall 2024',
          grade: 4.0,
          units: 3.0,
          isPassed: true,
          createdAt: DateTime(2024, 9, 1),
        ),
        (
          term: 'Spring 2025',
          grade: 3.0,
          units: 3.0,
          isPassed: true,
          createdAt: DateTime(2025, 2, 1),
        ),
      ];

      final trend = GpaCalculator.computeProgressionTrend(
        courses: courses,
        scaleType: GpaScaleType.us4Point,
      );

      expect(trend.length, 2);
      expect(trend[0].termGpa, 4.0);
      expect(trend[0].cumulativeGpa, 4.0);
      expect(trend[1].termGpa, 3.0);
      expect(trend[1].cumulativeGpa, 3.5);
    });
  });
}
