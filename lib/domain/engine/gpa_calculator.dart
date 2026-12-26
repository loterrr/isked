/// Grading Scale Types supported by iSked
enum GpaScaleType {
  /// 1.0 (Highest) to 5.0 (Lowest / Failed) - Standard in the Philippines & Germany
  philippine5Point,

  /// 4.0 (Highest / A) to 0.0 (F) - Standard US College scale
  us4Point,

  /// 100% to 0% Percentage grading
  percentage,
}

enum WhatIfFeasibility {
  /// Goal already secured even with passing baseline grades
  alreadySecured,

  /// Attainable with required grade within valid grade bounds
  achievable,

  /// Mathematically impossible (requires better than maximum grade e.g. < 1.0 or > 4.0)
  impossible,

  /// Out of reach (e.g. requires below failing grade to lower average)
  unrealistic,
}

class WhatIfResult {
  final double requiredGrade;
  final WhatIfFeasibility feasibility;
  final String message;
  final double targetGpa;
  final double remainingUnits;
  final String honorsStanding;

  const WhatIfResult({
    required this.requiredGrade,
    required this.feasibility,
    required this.message,
    required this.targetGpa,
    required this.remainingUnits,
    required this.honorsStanding,
  });
}

class GpaSummary {
  final double gpa;
  final double totalUnits;
  final double totalGradePoints;
  final int totalSubjects;
  final int passedSubjects;
  final int failedSubjects;
  final GpaScaleType scaleType;
  final String honorsStanding;

  const GpaSummary({
    required this.gpa,
    required this.totalUnits,
    required this.totalGradePoints,
    required this.totalSubjects,
    required this.passedSubjects,
    required this.failedSubjects,
    required this.scaleType,
    required this.honorsStanding,
  });

  factory GpaSummary.empty(GpaScaleType scale) => GpaSummary(
    gpa: 0.0,
    totalUnits: 0.0,
    totalGradePoints: 0.0,
    totalSubjects: 0,
    passedSubjects: 0,
    failedSubjects: 0,
    scaleType: scale,
    honorsStanding: 'No grades yet',
  );
}

class GpaCalculator {
  const GpaCalculator();

  /// Computes weighted GPA from a list of courses with grade and units.
  static GpaSummary calculate({
    required List<({double grade, double units, bool isPassed})> courses,
    GpaScaleType scaleType = GpaScaleType.philippine5Point,
  }) {
    if (courses.isEmpty) {
      return GpaSummary.empty(scaleType);
    }

    double totalUnits = 0.0;
    double weightedSum = 0.0;
    int passed = 0;
    int failed = 0;

    for (final course in courses) {
      final units = course.units <= 0 ? 1.0 : course.units;
      totalUnits += units;
      weightedSum += (course.grade * units);
      if (course.isPassed) {
        passed++;
      } else {
        failed++;
      }
    }

    final calculatedGpa = totalUnits > 0 ? (weightedSum / totalUnits) : 0.0;
    final honors = _evaluateHonors(calculatedGpa, scaleType);

    return GpaSummary(
      gpa: double.parse(calculatedGpa.toStringAsFixed(2)),
      totalUnits: totalUnits,
      totalGradePoints: weightedSum,
      totalSubjects: courses.length,
      passedSubjects: passed,
      failedSubjects: failed,
      scaleType: scaleType,
      honorsStanding: honors,
    );
  }

  /// Calculates the exact required grade across remaining units to reach a target GPA.
  static WhatIfResult calculateWhatIf({
    required GpaSummary currentSummary,
    required double targetGpa,
    required double remainingUnits,
    GpaScaleType scaleType = GpaScaleType.philippine5Point,
  }) {
    final honors = _evaluateHonors(targetGpa, scaleType);

    if (remainingUnits <= 0) {
      return WhatIfResult(
        requiredGrade: currentSummary.gpa,
        feasibility: WhatIfFeasibility.unrealistic,
        message: 'Enter remaining units to calculate required grade.',
        targetGpa: targetGpa,
        remainingUnits: 0,
        honorsStanding: honors,
      );
    }

    final currentUnits = currentSummary.totalUnits;
    final currentPoints = currentSummary.totalGradePoints;
    final totalUnits = currentUnits + remainingUnits;
    final targetTotalPoints = targetGpa * totalUnits;
    final remainingPoints = targetTotalPoints - currentPoints;
    final rawRequired = remainingPoints / remainingUnits;
    final requiredGrade = double.parse(rawRequired.toStringAsFixed(2));

    switch (scaleType) {
      case GpaScaleType.philippine5Point:
        // 1.0 is highest / best; 3.0 is passing; 5.0 is failing
        if (rawRequired < 1.0) {
          return WhatIfResult(
            requiredGrade: requiredGrade,
            feasibility: WhatIfFeasibility.impossible,
            message:
                'Requires ${requiredGrade.toStringAsFixed(2)} which exceeds the perfect 1.00 grade ceiling.',
            targetGpa: targetGpa,
            remainingUnits: remainingUnits,
            honorsStanding: honors,
          );
        } else if (currentUnits > 0 &&
            rawRequired >= 3.0 &&
            currentSummary.gpa <= targetGpa) {
          return WhatIfResult(
            requiredGrade: requiredGrade,
            feasibility: WhatIfFeasibility.alreadySecured,
            message:
                'Target already secured! Passing your next $remainingUnits units will maintain this standing.',
            targetGpa: targetGpa,
            remainingUnits: remainingUnits,
            honorsStanding: honors,
          );
        } else if (rawRequired > 3.0) {
          return WhatIfResult(
            requiredGrade: requiredGrade,
            feasibility: WhatIfFeasibility.unrealistic,
            message:
                'Requires an average of ${requiredGrade.toStringAsFixed(2)}, which is below passing grade (3.00).',
            targetGpa: targetGpa,
            remainingUnits: remainingUnits,
            honorsStanding: honors,
          );
        } else {
          return WhatIfResult(
            requiredGrade: requiredGrade,
            feasibility: WhatIfFeasibility.achievable,
            message:
                'Aim for a ${requiredGrade.toStringAsFixed(2)} average across your next $remainingUnits units.',
            targetGpa: targetGpa,
            remainingUnits: remainingUnits,
            honorsStanding: honors,
          );
        }

      case GpaScaleType.us4Point:
        // 4.0 is highest / A; 2.0 is C / passing; 0.0 is F
        if (rawRequired > 4.0) {
          return WhatIfResult(
            requiredGrade: requiredGrade,
            feasibility: WhatIfFeasibility.impossible,
            message:
                'Requires ${requiredGrade.toStringAsFixed(2)} which exceeds the maximum 4.00 GPA.',
            targetGpa: targetGpa,
            remainingUnits: remainingUnits,
            honorsStanding: honors,
          );
        } else if (rawRequired <= 0.0) {
          return WhatIfResult(
            requiredGrade: requiredGrade,
            feasibility: WhatIfFeasibility.alreadySecured,
            message:
                'Target secured! Passing your remaining courses will achieve this goal.',
            targetGpa: targetGpa,
            remainingUnits: remainingUnits,
            honorsStanding: honors,
          );
        } else {
          return WhatIfResult(
            requiredGrade: requiredGrade,
            feasibility: WhatIfFeasibility.achievable,
            message:
                'Aim for a ${requiredGrade.toStringAsFixed(2)} GPA across your next $remainingUnits units.',
            targetGpa: targetGpa,
            remainingUnits: remainingUnits,
            honorsStanding: honors,
          );
        }

      case GpaScaleType.percentage:
        // 100% is highest; 75% is passing
        if (rawRequired > 100.0) {
          return WhatIfResult(
            requiredGrade: requiredGrade,
            feasibility: WhatIfFeasibility.impossible,
            message:
                'Requires ${requiredGrade.toStringAsFixed(1)}% which exceeds 100%.',
            targetGpa: targetGpa,
            remainingUnits: remainingUnits,
            honorsStanding: honors,
          );
        } else if (rawRequired <= 0.0) {
          return WhatIfResult(
            requiredGrade: requiredGrade,
            feasibility: WhatIfFeasibility.alreadySecured,
            message: 'Target secured! Passing courses will achieve this goal.',
            targetGpa: targetGpa,
            remainingUnits: remainingUnits,
            honorsStanding: honors,
          );
        } else {
          return WhatIfResult(
            requiredGrade: requiredGrade,
            feasibility: WhatIfFeasibility.achievable,
            message:
                'Aim for ${requiredGrade.toStringAsFixed(1)}% across your next $remainingUnits units.',
            targetGpa: targetGpa,
            remainingUnits: remainingUnits,
            honorsStanding: honors,
          );
        }
    }
  }

  static String _evaluateHonors(double gpa, GpaScaleType scale) {
    if (gpa <= 0) return 'No grades yet';

    switch (scale) {
      case GpaScaleType.philippine5Point:
        if (gpa <= 1.25) return 'Summa Cum Laude Standing';
        if (gpa <= 1.50) return 'Magna Cum Laude Standing';
        if (gpa <= 1.75) return 'Cum Laude Standing';
        if (gpa <= 2.00) return 'Dean’s List Eligible';
        if (gpa <= 3.00) return 'In Good Standing';
        return 'Academic Warning';

      case GpaScaleType.us4Point:
        if (gpa >= 3.90) return 'Summa Cum Laude Standing';
        if (gpa >= 3.70) return 'Magna Cum Laude Standing';
        if (gpa >= 3.50) return 'Cum Laude Standing';
        if (gpa >= 3.00) return 'Dean’s List Eligible';
        if (gpa >= 2.00) return 'In Good Standing';
        return 'Academic Warning';

      case GpaScaleType.percentage:
        if (gpa >= 96) return 'Highest Honors';
        if (gpa >= 92) return 'High Honors';
        if (gpa >= 88) return 'With Honors';
        if (gpa >= 75) return 'Passing';
        return 'Needs Improvement';
    }
  }

  /// Computes chronologically ordered per-term and running cumulative GPA progression.
  static List<TermGpaPoint> computeProgressionTrend({
    required List<
      ({
        String term,
        double grade,
        double units,
        bool isPassed,
        DateTime createdAt,
      })
    >
    courses,
    GpaScaleType scaleType = GpaScaleType.philippine5Point,
  }) {
    if (courses.isEmpty) return [];

    // Group courses by term while preserving order
    final Map<
      String,
      List<
        ({
          String term,
          double grade,
          double units,
          bool isPassed,
          DateTime createdAt,
        })
      >
    >
    termGroups = {};
    for (final course in courses) {
      final termKey = course.term.trim().isEmpty
          ? 'General'
          : course.term.trim();
      termGroups.putIfAbsent(termKey, () => []).add(course);
    }

    final List<TermGpaPoint> trend = [];
    double runningWeightedSum = 0.0;
    double runningCumulativeUnits = 0.0;

    final orderedTerms = termGroups.entries.toList()
      ..sort((a, b) {
        DateTime dateFor(String term, Iterable<DateTime> dates) {
          final earliest = dates.reduce((a, b) => a.isBefore(b) ? a : b);
          final match = RegExp(
            r'\b((?:19|20)\d{2})(?:\s*[-/\u2013]\s*((?:19|20)\d{2}))?\b',
          ).firstMatch(term);
          if (match == null) return earliest;
          var year = int.parse(match.group(1)!);
          final lower = term.toLowerCase();
          var month = 1;
          if (lower.contains('fall') ||
              lower.contains('autumn') ||
              lower.contains('1st') ||
              lower.contains('first')) {
            month = 8;
          } else if (lower.contains('summer') ||
              lower.contains('3rd') ||
              lower.contains('third')) {
            month = 6;
            if (match.group(2) != null) year = int.parse(match.group(2)!);
          } else if (lower.contains('2nd') ||
              lower.contains('second') ||
              lower.contains('spring')) {
            if (match.group(2) != null) year = int.parse(match.group(2)!);
          }
          return DateTime(year, month);
        }

        final order = dateFor(
          a.key,
          a.value.map((c) => c.createdAt),
        ).compareTo(dateFor(b.key, b.value.map((c) => c.createdAt)));
        return order != 0 ? order : a.key.compareTo(b.key);
      });
    for (final entry in orderedTerms) {
      final termName = entry.key;
      final termCourses = entry.value;

      double termWeightedSum = 0.0;
      double termUnits = 0.0;
      DateTime? earliestDate;

      for (final c in termCourses) {
        final u = c.units <= 0 ? 1.0 : c.units;
        termUnits += u;
        termWeightedSum += (c.grade * u);
        if (earliestDate == null || c.createdAt.isBefore(earliestDate)) {
          earliestDate = c.createdAt;
        }
      }

      final termGpa = termUnits > 0 ? (termWeightedSum / termUnits) : 0.0;

      runningWeightedSum += termWeightedSum;
      runningCumulativeUnits += termUnits;
      final cumulativeGpa = runningCumulativeUnits > 0
          ? (runningWeightedSum / runningCumulativeUnits)
          : 0.0;

      trend.add(
        TermGpaPoint(
          termName: termName,
          termGpa: double.parse(termGpa.toStringAsFixed(2)),
          cumulativeGpa: double.parse(cumulativeGpa.toStringAsFixed(2)),
          termUnits: termUnits,
          cumulativeUnits: runningCumulativeUnits,
          subjectCount: termCourses.length,
          recordedDate: earliestDate,
        ),
      );
    }

    return trend;
  }
}

/// Represents GPA standing for a single semester along the progression curve.
class TermGpaPoint {
  final String termName;
  final double termGpa;
  final double cumulativeGpa;
  final double termUnits;
  final double cumulativeUnits;
  final int subjectCount;
  final DateTime? recordedDate;

  const TermGpaPoint({
    required this.termName,
    required this.termGpa,
    required this.cumulativeGpa,
    required this.termUnits,
    required this.cumulativeUnits,
    required this.subjectCount,
    this.recordedDate,
  });
}
