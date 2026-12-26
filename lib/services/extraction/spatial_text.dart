import 'dart:math' as math;
import 'dart:ui';

import 'package:isked/services/ocr/ocr_service.dart';

/// Geometry shared by layout detection and OCR refinement. Missing geometry
/// remains missing rather than becoming a fictitious point at the origin.
class SpatialText {
  static ({double left, double right}) columnEdges(
    List<({String day, Rect box})> headers,
    double spacing,
    int index,
  ) {
    final center = headers[index].box.center.dx;
    // A missing header must not make its neighbors absorb an entire weekday.
    final left = index == 0
        ? center - spacing * 0.5
        : math.max(
            center - spacing * 0.55,
            (headers[index - 1].box.center.dx + center) / 2,
          );
    final right = index == headers.length - 1
        ? center + spacing * 0.5
        : math.min(
            center + spacing * 0.55,
            (center + headers[index + 1].box.center.dx) / 2,
          );
    return (left: left, right: right);
  }

  static Rect? bounds(dynamic box) {
    if (box == null) return null;
    if (box is Rect) return box;
    try {
      if (box is Map) {
        final left = ((box['left'] ?? 0.0) as num).toDouble();
        final top = ((box['top'] ?? 0.0) as num).toDouble();
        final right = box['right'] as num?;
        final bottom = box['bottom'] as num?;
        final width = right != null
            ? right.toDouble() - left
            : ((box['width'] ?? 50.0) as num).toDouble();
        final height = bottom != null
            ? bottom.toDouble() - top
            : ((box['height'] ?? 20.0) as num).toDouble();
        return Rect.fromLTWH(left, top, width, height);
      }
      return Rect.fromLTRB(
        (box.left as num).toDouble(),
        (box.top as num).toDouble(),
        (box.right as num).toDouble(),
        (box.bottom as num).toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  static double median(Iterable<double> values, {double fallback = 20}) {
    final sorted = values.where((v) => v.isFinite && v > 0).toList()..sort();
    if (sorted.isEmpty) return fallback;
    final middle = sorted.length ~/ 2;
    return sorted.length.isOdd
        ? sorted[middle]
        : (sorted[middle - 1] + sorted[middle]) / 2;
  }

  /// ML Kit can combine a whole timetable row into one line. Large gaps between
  /// its word boxes separate columns without splitting ordinary subject names.
  static List<OcrLine> lines(OcrResult result) {
    final output = <OcrLine>[];
    for (final block in result.blocks) {
      for (final line in block.lines) {
        final elements =
            line.elements.where((e) => bounds(e.boundingBox) != null).toList()
              ..sort(
                (a, b) => bounds(
                  a.boundingBox,
                )!.left.compareTo(bounds(b.boundingBox)!.left),
              );
        if (elements.length < 2) {
          output.add(line);
          continue;
        }
        final height = median(
          elements.map((e) => bounds(e.boundingBox)!.height),
        );
        final groups = <List<OcrElement>>[
          [elements.first],
        ];
        for (final element in elements.skip(1)) {
          final previous = bounds(groups.last.last.boundingBox)!;
          final current = bounds(element.boundingBox)!;
          if (current.left - previous.right > height * 1.8) {
            groups.add([]);
          }
          groups.last.add(element);
        }
        if (groups.length == 1) {
          output.add(line);
          continue;
        }
        for (final group in groups) {
          var rectangle = bounds(group.first.boundingBox)!;
          for (final element in group.skip(1)) {
            rectangle = rectangle.expandToInclude(bounds(element.boundingBox)!);
          }
          output.add(
            OcrLine(
              text: group.map((e) => e.text).join(' '),
              boundingBox: rectangle,
              elements: group,
              sourceColor: line.sourceColor,
            ),
          );
        }
      }
    }
    // Different OCR passes may return slightly different bounds for the same
    // words. Collapse only overlapping text, never repeated classes elsewhere.
    final unique = <OcrLine>[];
    for (final line in output) {
      final box = bounds(line.boundingBox);
      final key = line.text.toLowerCase().replaceAll(RegExp(r'\s+'), '');
      final duplicate =
          box != null &&
          unique.any((other) {
            final otherBox = bounds(other.boundingBox);
            return otherBox != null &&
                otherBox.overlaps(box) &&
                other.text.toLowerCase().replaceAll(RegExp(r'\s+'), '') ==
                    key &&
                (otherBox.center.dy - box.center.dy).abs() <
                    math.max(otherBox.height, box.height) * 0.75;
          });
      if (!duplicate) unique.add(line);
    }
    return unique;
  }

  /// Select the strongest aligned weekday band, regardless of image resolution.
  static List<({String day, Rect box})> dayColumns(List<OcrLine> lines) {
    const names = {
      'mon': 'Monday',
      'monday': 'Monday',
      'mo': 'Monday',
      'tue': 'Tuesday',
      'tues': 'Tuesday',
      'tuesday': 'Tuesday',
      'tu': 'Tuesday',
      'wed': 'Wednesday',
      'wednesday': 'Wednesday',
      'we': 'Wednesday',
      'thu': 'Thursday',
      'thur': 'Thursday',
      'thurs': 'Thursday',
      'thursday': 'Thursday',
      'th': 'Thursday',
      'fri': 'Friday',
      'friday': 'Friday',
      'fr': 'Friday',
      'sat': 'Saturday',
      'saturday': 'Saturday',
      'sa': 'Saturday',
      'sun': 'Sunday',
      'sunday': 'Sunday',
      'su': 'Sunday',
    };
    final headers = <({String day, Rect box})>[];
    for (final line in lines) {
      final day =
          names[line.text.trim().toLowerCase().replaceAll(
            RegExp(r'[.:]$'),
            '',
          )];
      final box = bounds(line.boundingBox);
      if (day != null && box != null && box.width > 0 && box.height > 0) {
        headers.add((day: day, box: box));
      }
    }
    var best = <({String day, Rect box})>[];
    for (final header in headers) {
      final band = <String, ({String day, Rect box})>{};
      for (final other in headers) {
        if ((other.box.center.dy - header.box.center.dy).abs() <=
            math.max(other.box.height, header.box.height) * 1.5) {
          band.putIfAbsent(other.day, () => other);
        }
      }
      final candidate = band.values.toList()
        ..sort((a, b) => a.box.center.dx.compareTo(b.box.center.dx));
      if (candidate.length < 2) continue;
      final spacing = median([
        for (var i = 1; i < candidate.length; i++)
          candidate[i].box.center.dx - candidate[i - 1].box.center.dx,
      ]);
      if (spacing < median(candidate.map((h) => h.box.height)) * 2) continue;
      if (candidate.length > best.length ||
          (candidate.length == best.length &&
              candidate.first.box.top < best.first.box.top)) {
        best = candidate;
      }
    }
    return best;
  }
}
