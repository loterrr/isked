import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/domain/engine/gpa_calculator.dart';
import 'package:isked/providers/preferences_provider.dart';
import 'database_provider.dart';

/// Stream of all recorded grades from SQLite.
final allGradesProvider = StreamProvider<List<Grade>>((ref) {
  return ref.watch(gradeDaoProvider).watchAll();
});

/// Stream of grades filtered by a specific schedule.
final gradesByScheduleProvider = StreamProvider.family<List<Grade>, String>((
  ref,
  scheduleId,
) {
  return ref.watch(gradeDaoProvider).watchBySchedule(scheduleId);
});

/// Selected academic term filter ('all' or specific term name).
final selectedTermFilterProvider = StateProvider<String>((ref) => 'all');

/// List of all unique academic terms present in recorded grades.
final termsListProvider = Provider<List<String>>((ref) {
  final grades = ref.watch(allGradesProvider).valueOrNull ?? [];
  final terms = <String>{};
  for (final g in grades) {
    if (g.term != null && g.term!.trim().isNotEmpty) {
      terms.add(g.term!.trim());
    }
  }
  return terms.toList()..sort();
});

/// Filtered grades based on currently active term filter.
final filteredGradesProvider = Provider<List<Grade>>((ref) {
  final grades = ref.watch(allGradesProvider).valueOrNull ?? [];
  final filter = ref.watch(selectedTermFilterProvider);
  if (filter == 'all') return grades;
  return grades.where((g) => g.term?.trim() == filter.trim()).toList();
});

/// Computes cumulative GPA statistics across all subjects.
final cumulativeGpaProvider = Provider<GpaSummary>((ref) {
  final gradesAsync = ref.watch(allGradesProvider);
  final scaleStr = ref.watch(gpaScaleTypeProvider);

  final GpaScaleType scaleType;
  switch (scaleStr) {
    case 'us':
      scaleType = GpaScaleType.us4Point;
      break;
    case 'percentage':
      scaleType = GpaScaleType.percentage;
      break;
    case 'philippine':
    default:
      scaleType = GpaScaleType.philippine5Point;
      break;
  }

  final grades = gradesAsync.valueOrNull ?? [];
  final courseTuples = grades
      .map((g) => (grade: g.grade, units: g.units, isPassed: g.isPassed))
      .toList();

  return GpaCalculator.calculate(courses: courseTuples, scaleType: scaleType);
});

/// Computes multi-term GPA progression curve for visualization.
final gpaProgressionProvider = Provider<List<TermGpaPoint>>((ref) {
  final grades = ref.watch(allGradesProvider).valueOrNull ?? [];
  final scaleStr = ref.watch(gpaScaleTypeProvider);

  final GpaScaleType scaleType;
  switch (scaleStr) {
    case 'us':
      scaleType = GpaScaleType.us4Point;
      break;
    case 'percentage':
      scaleType = GpaScaleType.percentage;
      break;
    case 'philippine':
    default:
      scaleType = GpaScaleType.philippine5Point;
      break;
  }

  final courses = grades
      .map(
        (g) => (
          term: g.term ?? 'General',
          grade: g.grade,
          units: g.units,
          isPassed: g.isPassed,
          createdAt: g.createdAt,
        ),
      )
      .toList();

  return GpaCalculator.computeProgressionTrend(
    courses: courses,
    scaleType: scaleType,
  );
});
