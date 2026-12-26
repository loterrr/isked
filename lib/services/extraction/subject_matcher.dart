import 'dart:math' as math;

import 'package:isked/services/extraction/schedule_parser.dart';

/// Reconcile repeated subjects without merging sessions or inventing missing
/// labels. Color supports close spelling matches only when it identifies a
/// subject, rather than a weekday or other decorative grouping.
class SubjectMatcher {
  static String labelKey(String title) {
    final tokens = title
        .toLowerCase()
        .replaceAll('&', ' and ')
        .replaceAll(RegExp(r'[\s._,:;/\\(){}\[\]–—-]+'), ' ')
        .trim()
        .split(RegExp(r'\s+'));
    const abbreviations = {
      'prog': 'programming',
      'dev': 'development',
      'app': 'application',
      'apps': 'application',
      'engg': 'engineering',
      'intro': 'introduction',
    };
    const numerals = {
      'i': '1',
      'ii': '2',
      'iii': '3',
      'iv': '4',
      'v': '5',
      'vi': '6',
      'vii': '7',
      'viii': '8',
      'ix': '9',
      'x': '10',
    };
    for (var i = 0; i < tokens.length; i++) {
      tokens[i] = abbreviations[tokens[i]] ?? tokens[i];
    }
    if (tokens.length > 1)
      tokens[tokens.length - 1] = numerals[tokens.last] ?? tokens.last;
    return tokens.join(' ');
  }

  static bool _hasLabel(String? title) =>
      title != null &&
      title.trim().isNotEmpty &&
      !{
        'class',
        'subject',
        'unknown title',
        'untitled',
      }.contains(title.trim().toLowerCase());

  static String _numbers(String key) =>
      RegExp(r'\d+').allMatches(key).map((m) => m.group(0)).join(',');

  static String? _courseCode(String key) => RegExp(
    r'^([a-z]{2,8})\s*(\d{1,4}[a-z]?)\b',
  ).firstMatch(key)?.group(0)?.replaceAll(' ', '');

  static String _sessionType(String key) {
    const names = {
      'lab': 'lab',
      'laboratory': 'lab',
      'lec': 'lecture',
      'lecture': 'lecture',
      'tut': 'tutorial',
      'tutorial': 'tutorial',
    };
    return key
        .split(' ')
        .where(names.containsKey)
        .map((t) => names[t]!)
        .toSet()
        .toList()
        .join(',');
  }

  static double _similarity(String a, String b) {
    if (a == b) return 1;
    if (a.isEmpty ||
        b.isEmpty ||
        _numbers(a) != _numbers(b) ||
        _courseCode(a) != _courseCode(b) ||
        _sessionType(a) != _sessionType(b))
      return 0;
    // Prefix matching alone would merge Engineering with Engineering 2 or Lab.
    final left = a.replaceAll(' ', ''), right = b.replaceAll(' ', '');
    if (left.length > 160 || right.length > 160) return 0;
    if (left.length < 10 || right.length < 10) return 0;
    if ((left.length - right.length).abs() >
        math.max(left.length, right.length) * 0.15)
      return 0;
    var previous = List<int>.generate(right.length + 1, (i) => i);
    for (var i = 1; i <= left.length; i++) {
      final current = List<int>.filled(right.length + 1, 0)..[0] = i;
      for (var j = 1; j <= right.length; j++) {
        current[j] = math.min(
          math.min(current[j - 1] + 1, previous[j] + 1),
          previous[j - 1] + (left[i - 1] == right[j - 1] ? 0 : 1),
        );
      }
      previous = current;
    }
    return 1 - previous.last / math.max(left.length, right.length);
  }

  static bool similarColor(int? a, int? b) {
    if (a == null || b == null) return false;
    var distance = 0;
    for (final shift in [16, 8, 0]) {
      final difference = ((a >> shift) & 255) - ((b >> shift) & 255);
      distance += difference * difference;
    }
    return distance <= 30 * 30;
  }

  static bool _informativeColor(
    ExtractedEvent event,
    List<ExtractedEvent> events,
  ) {
    if (event.sourceColor == null || !_hasLabel(event.title)) return false;
    final key = labelKey(event.title!);
    return !events.any(
      (other) =>
          _hasLabel(other.title) &&
          similarColor(event.sourceColor, other.sourceColor) &&
          _similarity(key, labelKey(other.title!)) < 0.8,
    );
  }

  static void match(List<ExtractedEvent> events, List<String> warnings) {
    final labeled = events.where((e) => _hasLabel(e.title)).toList();
    final informative = {
      for (final e in labeled) e: _informativeColor(e, labeled),
    };
    final exact = <String, List<ExtractedEvent>>{};
    for (final event in labeled) {
      exact.putIfAbsent(labelKey(event.title!), () => []).add(event);
    }
    final groups = <List<ExtractedEvent>>[];
    for (final bucket in exact.values) {
      final matches = groups
          .where(
            (group) => bucket.every(
              (event) => group.every((other) {
                final similarity = _similarity(
                  labelKey(event.title!),
                  labelKey(other.title!),
                );
                final colorSupports =
                    informative[event] == true &&
                    informative[other] == true &&
                    similarColor(event.sourceColor, other.sourceColor);
                return similarity >= (colorSupports ? 0.86 : 0.94);
              }),
            ),
          )
          .toList();
      // Ambiguous matches stay separate; do not join unrelated groups through
      // a chain of progressively different OCR spellings.
      if (matches.length == 1) {
        matches.single.addAll(bucket);
      } else {
        groups.add(List.of(bucket));
      }
    }
    for (final group in groups) {
      final counts = <String, int>{};
      for (final e in group)
        counts.update(e.title!, (n) => n + 1, ifAbsent: () => 1);
      final labels = counts.keys.toList()
        ..sort((a, b) {
          final frequency = counts[b]!.compareTo(counts[a]!);
          return frequency != 0 ? frequency : b.length.compareTo(a.length);
        });
      final canonical = labels.first;
      final canonicalKey = labelKey(canonical);
      final reliableColors = group
          .where((e) => informative[e] == true && e.sourceColor != null)
          .toList();
      final displayColor = reliableColors.isEmpty
          ? null
          : reliableColors.first.sourceColor;
      for (final event in group) {
        final original = event.title!;
        if (labelKey(original) != canonicalKey) {
          event.originalTitle ??= original;
          event.fieldConfidence['matchedLabel'] = 0.0;
          warnings.add(
            'Matched "$original" to "$canonical". Check the subject label.',
          );
        }
        event.title = canonical;
        event.color ??= displayColor;
      }
    }
  }
}
