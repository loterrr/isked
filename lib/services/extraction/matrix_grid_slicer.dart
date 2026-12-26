import 'dart:math' as math;

import 'package:isked/services/ocr/ocr_service.dart';
import 'package:isked/services/extraction/schedule_parser.dart';
import 'package:isked/services/extraction/spatial_row_assembler.dart';
import 'package:isked/services/extraction/spatial_text.dart';
import 'package:isked/domain/engine/schedule_validation.dart';

/// Extract weekday columns using word geometry rather than OCR reading order.
/// Explicit time ranges own their nearby text, so an empty card cannot borrow
/// the subject of the preceding card. Axis-only calendars keep uncertain times.
class MatrixGridSlicer {
  List<ExtractedEvent> parse(OcrResult result, List<String> warnings) {
    final lines = SpatialText.lines(result);
    final headers = SpatialText.dayColumns(lines);
    if (headers.length < 2) return [];
    final height = SpatialText.median(
      lines.map((l) => SpatialText.bounds(l.boundingBox)?.height ?? 0),
    );
    final spacing = SpatialText.median([
      for (var i = 1; i < headers.length; i++)
        headers[i].box.center.dx - headers[i - 1].box.center.dx,
    ]);
    final columns = <String, List<OcrLine>>{
      for (final header in headers) header.day: [],
    };
    final axisLines = <OcrLine>[];
    final headerBottom = headers.map((h) => h.box.bottom).reduce(math.max);
    for (final line in lines) {
      final box = SpatialText.bounds(line.boundingBox);
      if (box == null || box.center.dy <= headerBottom) continue;
      final x = box.center.dx;
      if (x <= headers.first.box.center.dx - spacing * 0.45) {
        axisLines.add(line);
        continue;
      }
      if (x > headers.last.box.center.dx + spacing * 0.5) continue;
      for (var i = 0; i < headers.length; i++) {
        final edges = SpatialText.columnEdges(headers, spacing, i);
        final left = edges.left;
        final right = edges.right;
        if (x >= left && x < right) {
          // Reject an unsplit line spanning multiple columns. Word boxes in
          // normal ML Kit output are split before reaching this point.
          if (box.width <= (right - left) * 1.25) {
            columns[headers[i].day]!.add(line);
          }
          break;
        }
        if (i + 1 < headers.length) {
          final nextLeft = SpatialText.columnEdges(
            headers,
            spacing,
            i + 1,
          ).left;
          if (x >= right && x < nextLeft && box.width <= spacing * 1.25) {
            columns.putIfAbsent('_gap_$i', () => []).add(line);
            break;
          }
        }
      }
    }
    if (columns.keys.any((key) => key.startsWith('_gap_'))) {
      warnings.add(
        'A weekday header could not be read. Choose the day for those entries.',
      );
    }

    final events = <ExtractedEvent>[];
    final allGaps = <double>[];
    for (final column in columns.values) {
      column.sort(
        (a, b) => SpatialText.bounds(
          a.boundingBox,
        )!.top.compareTo(SpatialText.bounds(b.boundingBox)!.top),
      );
      final anchors = _anchors(column);
      for (var i = 1; i < anchors.length; i++) {
        allGaps.add(
          SpatialText.bounds(anchors[i].boundingBox)!.center.dy -
              SpatialText.bounds(anchors[i - 1].boundingBox)!.center.dy,
        );
      }
    }
    final rowStep = SpatialText.median(allGaps, fallback: height * 7);
    for (final column in columns.entries) {
      final anchors = _anchors(column.value);
      if (anchors.isEmpty) continue;
      final owned = <OcrLine, List<OcrLine>>{for (final a in anchors) a: []};
      for (final line in column.value) {
        if (_timeMatch(line.text) != null) continue;
        final box = SpatialText.bounds(line.boundingBox)!;
        OcrLine? closest;
        var bestDistance = double.infinity;
        for (final anchor in anchors) {
          final anchorBox = SpatialText.bounds(anchor.boundingBox)!;
          final edgeDistance = box.top >= anchorBox.bottom
              ? box.top - anchorBox.bottom
              : anchorBox.top >= box.bottom
              ? anchorBox.top - box.bottom
              : 0.0;
          // Scales with image and cell size; independent of absolute pixels.
          final centerDistance = (box.center.dy - anchorBox.center.dy).abs();
          if (centerDistance > rowStep * 0.55 || edgeDistance > height * 4)
            continue;
          if (edgeDistance < bestDistance) {
            bestDistance = edgeDistance;
            closest = anchor;
          }
        }
        if (closest != null) owned[closest]!.add(line);
      }
      for (final anchor in anchors) {
        final match = _timeMatch(anchor.text)!;
        final event = ExtractedEvent(
          day: column.key.startsWith('_gap_') ? null : column.key,
          sourceColor: anchor.sourceColor,
          fieldConfidence: {'layout': 1.0},
        );
        SpatialRowAssembler.parseTimeRangeMatch(match, event);
        final titleParts = <String>[];
        final inline =
            '${anchor.text.substring(0, match.start)} '
            '${anchor.text.substring(match.end)}';
        _readText(inline, event, titleParts);
        final nearby = owned[anchor]!
          ..sort(
            (a, b) => SpatialText.bounds(
              a.boundingBox,
            )!.top.compareTo(SpatialText.bounds(b.boundingBox)!.top),
          );
        for (final line in nearby) {
          _readText(line.text, event, titleParts);
          event.sourceColor ??= line.sourceColor;
        }
        if (titleParts.isNotEmpty) {
          event.title = SpatialRowAssembler.formatSubjectName(
            titleParts.join(' '),
          );
        }
        // Unnamed occupied blocks survive in review, with no invented subject.
        if (event.title == null) {
          warnings.add(
            '${column.key} ${event.startTime ?? ''}: A time block has no readable subject.',
          );
        }
        events.add(event);
      }
    }

    final axis = <({double y, String time})>[];
    for (final line in axisLines) {
      final match = RegExp(
        r'^(\d{1,2})[:.](\d{2})\s*(AM|PM|a\.m\.?|p\.m\.?)?$',
        caseSensitive: false,
      ).firstMatch(line.text.trim());
      if (match == null) continue;
      var hour = int.parse(match.group(1)!);
      final suffix = match.group(3)?.toLowerCase().replaceAll('.', '');
      if (suffix != null) {
        if (hour < 1 || hour > 12) continue;
        hour = hour % 12 + (suffix == 'pm' ? 12 : 0);
      }
      final time = '${hour.toString().padLeft(2, '0')}:${match.group(2)}';
      if (ScheduleValidation.timeMinutes(time) == null) continue;
      axis.add((y: SpatialText.bounds(line.boundingBox)!.top, time: time));
    }
    axis.sort((a, b) => a.y.compareTo(b.y));
    if (axis.length >= 2) {
      for (final column in columns.entries) {
        final grouped = <int, List<String>>{};
        for (final line in column.value) {
          if (_timeMatch(line.text) != null) continue;
          final y = SpatialText.bounds(line.boundingBox)!.top;
          var tickIndex = -1;
          for (var i = 0; i < axis.length; i++) {
            if (axis[i].y <= y + height * 0.25) tickIndex = i;
          }
          if (tickIndex < 0) continue;
          final titleParts = <String>[];
          _readText(line.text, ExtractedEvent(), titleParts);
          if (titleParts.isEmpty) continue;
          final start = ScheduleValidation.timeMinutes(axis[tickIndex].time)!;
          final end = tickIndex + 1 < axis.length
              ? ScheduleValidation.timeMinutes(axis[tickIndex + 1].time)!
              : 1440;
          if (events.any((e) {
            final minute = ScheduleValidation.timeMinutes(e.startTime);
            return e.day == column.key &&
                minute != null &&
                minute >= start &&
                minute < end;
          }))
            continue;
          grouped.putIfAbsent(tickIndex, () => []).addAll(titleParts);
        }
        for (final group in grouped.entries) {
          events.add(
            ExtractedEvent(
              title: SpatialRowAssembler.formatSubjectName(
                group.value.join(' '),
              ),
              day: column.key.startsWith('_gap_') ? null : column.key,
              startTime: axis[group.key].time,
              fieldConfidence: {'inferred': 0.0, 'layout': 1.0},
            ),
          );
        }
      }
      if (events.any((e) => e.endTime == null)) {
        warnings.add(
          'Axis-based times need confirmation. Text positions do not prove class duration.',
        );
      }
    }
    return events;
  }

  static RegExpMatch? _timeMatch(String text) =>
      SpatialRowAssembler.timeRangePattern.firstMatch(text) ??
      SpatialRowAssembler.militaryTimeRangePattern.firstMatch(text);

  static List<OcrLine> _anchors(List<OcrLine> lines) {
    final unique = <({OcrLine line, String? start, String? end})>[];
    for (final line in lines) {
      final match = _timeMatch(line.text);
      if (match == null) continue;
      final event = ExtractedEvent();
      SpatialRowAssembler.parseTimeRangeMatch(match, event);
      final box = SpatialText.bounds(line.boundingBox)!;
      if (unique.any((other) {
        final otherBox = SpatialText.bounds(other.line.boundingBox)!;
        return other.start == event.startTime &&
            other.end == event.endTime &&
            otherBox.overlaps(box) &&
            (otherBox.center.dy - box.center.dy).abs() <
                math.max(otherBox.height, box.height);
      }))
        continue;
      unique.add((line: line, start: event.startTime, end: event.endTime));
    }
    return unique.map((a) => a.line).toList();
  }

  static void _readText(
    String text,
    ExtractedEvent event,
    List<String> titles,
  ) {
    var clean = SpatialRowAssembler.cleanTitle(text);
    if (clean.isEmpty || !RegExp(r'[A-Za-z]').hasMatch(clean)) return;
    if (SpatialRowAssembler.standaloneDayMatch(clean) != null) return;
    final lower = clean.toLowerCase();
    if (RegExp(
      r'^(?:schedule|time|day|subject|course|student|semester|school year|registration|study load|curriculum)\b',
    ).hasMatch(lower))
      return;
    if (RegExp(
      r'^(?:prof\.|dr\.|engr\.|atty\.|instructor\s*:)',
      caseSensitive: false,
    ).hasMatch(clean)) {
      event.instructor ??= clean;
      return;
    }
    final location = SpatialRowAssembler.locationPattern.firstMatch(clean);
    if (location != null &&
        location.start == 0 &&
        location.end == clean.length) {
      event.location ??= location.group(0);
      return;
    }
    // Do not misclassify ordinary two-word subjects as instructor names, or
    // strip names such as Software Engineering 2 as if 'Engineering 2' is a code.
    clean = clean.replaceAll(RegExp(r'\s+'), ' ');
    if (!titles.any((t) => t.toLowerCase() == clean.toLowerCase()))
      titles.add(clean);
  }
}
