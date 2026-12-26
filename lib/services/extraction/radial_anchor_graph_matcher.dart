import 'dart:math' as math;
import 'package:isked/services/ocr/ocr_service.dart';
import 'package:isked/services/extraction/schedule_parser.dart';
import 'package:isked/services/extraction/spatial_row_assembler.dart';

/// Strategy 2: 2D Radial Anchor Graph Matcher.
/// Specifically built for Card-based UI layouts, mobile LMS screenshots (Canvas, Blackboard,
/// Google Classroom), and freeform 2D blocks where information is grouped in distinct bounding boxes.
class RadialAnchorGraphMatcher {
  List<ExtractedEvent> parse(OcrResult ocrResult, List<String> warnings) {
    final events = <ExtractedEvent>[];
    if (ocrResult.blocks.isEmpty) return events;

    // Collect all lines across blocks with bounding box metrics
    final allLines = <OcrLine>[];
    for (final block in ocrResult.blocks) {
      allLines.addAll(block.lines);
    }

    double getTop(OcrLine line) {
      if (line.boundingBox == null) return 0.0;
      try {
        return (line.boundingBox.top as num).toDouble();
      } catch (_) {
        try {
          return (line.boundingBox['top'] as num).toDouble();
        } catch (_) {
          return 0.0;
        }
      }
    }

    double getLeft(OcrLine line) {
      if (line.boundingBox == null) return 0.0;
      try {
        return (line.boundingBox.left as num).toDouble();
      } catch (_) {
        try {
          return (line.boundingBox['left'] as num).toDouble();
        } catch (_) {
          return 0.0;
        }
      }
    }

    // Pass A: Card / Block Containment Analysis
    for (final block in ocrResult.blocks) {
      final readableLines = block.lines
          .where((l) => l.text.trim().isNotEmpty)
          .toList();
      final blockLines = readableLines
          .map((l) => l.text.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      if (blockLines.isEmpty) continue;

      // Find all time matches in this block
      for (int i = 0; i < blockLines.length; i++) {
        final line = blockLines[i];
        final tm =
            SpatialRowAssembler.timeRangePattern.firstMatch(line) ??
            SpatialRowAssembler.militaryTimeRangePattern.firstMatch(line);

        if (tm != null) {
          final event = ExtractedEvent(
            sourceColor: readableLines[i].sourceColor,
          );
          SpatialRowAssembler.parseTimeRangeMatch(tm, event);

          // 1. Check for Day inside this block or on the time line
          final inlineDay = SpatialRowAssembler.findDayAfterTime(line, tm.end);
          if (inlineDay != null) {
            event.day = SpatialRowAssembler.normalizeDayName(
              inlineDay.group(0)!,
            );
          } else {
            for (final bl in blockLines) {
              final dayMatch =
                  SpatialRowAssembler.multiDayPattern.firstMatch(bl) ??
                  SpatialRowAssembler.dayTokenPattern.firstMatch(bl);
              if (dayMatch != null) {
                event.day = SpatialRowAssembler.normalizeDayName(
                  dayMatch.group(0)!,
                );
                break;
              }
            }
          }

          // 2. Check for Course Code & Title inside this block
          for (int j = 0; j < blockLines.length; j++) {
            final bl = blockLines[j];
            final codeMatch = SpatialRowAssembler.courseCodePattern.firstMatch(
              bl,
            );
            if (codeMatch != null && !_isNonCourseCode(codeMatch, bl)) {
              event.title = SpatialRowAssembler.extractSubjectDescription(
                bl,
                codeMatch,
              );
              break;
            }
          }

          // If no code match, check text before time on time line
          if (event.title == null) {
            final beforeTime = line.substring(0, tm.start).trim();
            final cleaned = SpatialRowAssembler.cleanTitle(beforeTime);
            if (cleaned.length >= 3 &&
                !_isLocationText(cleaned) &&
                !_isHeaderNoise(cleaned)) {
              event.title = SpatialRowAssembler.formatSubjectName(cleaned);
            }
          }

          // If still no title, look at top lines in the block
          if (event.title == null) {
            for (int j = 0; j < blockLines.length; j++) {
              if (j == i) continue;
              final bl = blockLines[j];
              final cleaned = SpatialRowAssembler.cleanTitle(bl);
              if (cleaned.length >= 3 &&
                  !_isLocationText(cleaned) &&
                  !_isHeaderNoise(cleaned)) {
                event.title = SpatialRowAssembler.formatSubjectName(cleaned);
                break;
              }
            }
          }

          // 3. Find Location in block
          for (final bl in blockLines) {
            final locMatch = SpatialRowAssembler.locationPattern.firstMatch(bl);
            if (locMatch != null) {
              event.location = locMatch.group(0)?.trim();
              break;
            }
          }

          // 4. Find Instructor in block
          for (final bl in blockLines) {
            final instrMatch = SpatialRowAssembler.instructorPattern.firstMatch(
              bl,
            );
            if (instrMatch != null &&
                (event.title == null ||
                    !event.title!.contains(instrMatch.group(0)!))) {
              event.instructor = instrMatch.group(0);
              break;
            }
          }

          event.title ??= 'Class';

          if (event.startTime != null) {
            events.add(event);
          }
        }
      }
    }

    // Pass B: 2D Radial Anchor Graph (For disjoint text lines not grouped in the same block)
    if (events.isEmpty && allLines.isNotEmpty) {
      for (int i = 0; i < allLines.length; i++) {
        final line = allLines[i];
        final text = line.text.trim();
        final tm =
            SpatialRowAssembler.timeRangePattern.firstMatch(text) ??
            SpatialRowAssembler.militaryTimeRangePattern.firstMatch(text);

        if (tm != null) {
          final event = ExtractedEvent(sourceColor: line.sourceColor);
          SpatialRowAssembler.parseTimeRangeMatch(tm, event);

          final anchorX = getLeft(line);
          final anchorY = getTop(line);

          // Find day on same line or nearest line
          final inlineDay = SpatialRowAssembler.findDayAfterTime(text, tm.end);
          if (inlineDay != null) {
            event.day = SpatialRowAssembler.normalizeDayName(
              inlineDay.group(0)!,
            );
          }

          // Search in nearest 2D proximity (within 200px radius)
          OcrLine? nearestTitleLine;
          double minTitleDist = double.infinity;

          for (final other in allLines) {
            if (other == line) continue;
            final otherText = other.text.trim();
            final ox = getLeft(other);
            final oy = getTop(other);

            final dist = math.sqrt(
              math.pow(ox - anchorX, 2) + math.pow(oy - anchorY, 2),
            );
            if (dist > 250.0) continue;

            // Day detection if not yet found
            if (event.day == null) {
              final dm =
                  SpatialRowAssembler.multiDayPattern.firstMatch(otherText) ??
                  SpatialRowAssembler.dayTokenPattern.firstMatch(otherText);
              if (dm != null && otherText.length <= 12) {
                event.day = SpatialRowAssembler.normalizeDayName(dm.group(0)!);
              }
            }

            // Location detection
            if (event.location == null) {
              final lm = SpatialRowAssembler.locationPattern.firstMatch(
                otherText,
              );
              if (lm != null) {
                event.location = lm.group(0)?.trim();
              }
            }

            // Title detection (prefer above or left of time anchor)
            final codeMatch = SpatialRowAssembler.courseCodePattern.firstMatch(
              otherText,
            );
            if (codeMatch != null && !_isNonCourseCode(codeMatch, otherText)) {
              if (dist < minTitleDist) {
                minTitleDist = dist;
                event.title = SpatialRowAssembler.extractSubjectDescription(
                  otherText,
                  codeMatch,
                );
              }
            } else if (event.title == null && oy <= anchorY + 10.0) {
              final cleaned = SpatialRowAssembler.cleanTitle(otherText);
              if (cleaned.length >= 3 &&
                  !_isLocationText(cleaned) &&
                  !_isHeaderNoise(cleaned)) {
                if (dist < minTitleDist) {
                  minTitleDist = dist;
                  nearestTitleLine = other;
                }
              }
            }
          }

          if (event.title == null && nearestTitleLine != null) {
            event.title = SpatialRowAssembler.formatSubjectName(
              SpatialRowAssembler.cleanTitle(nearestTitleLine.text),
            );
          }

          event.title ??= 'Class';

          if (event.startTime != null) {
            events.add(event);
          }
        }
      }
    }

    return events;
  }

  static bool _isNonCourseCode(RegExpMatch match, String line) {
    final prefix = match.group(1)?.toUpperCase() ?? '';
    const nonCoursePrefixes = {
      'AM',
      'PM',
      'NN',
      'NOON',
      'RM',
      'LAB',
      'ROOM',
      'BLDG',
      'HALL',
      'AVR',
      'CL',
      'GYM',
      'SEC',
      'MON',
      'TUE',
      'WED',
      'THU',
      'FRI',
      'SAT',
      'SUN',
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
      'PAGE',
      'VOL',
      'NO',
      'TEL',
      'FAX',
      'ID',
      'AY',
      'SY',
    };
    return nonCoursePrefixes.contains(prefix);
  }

  static bool _isLocationText(String text) {
    final clean = text.trim();
    return SpatialRowAssembler.locationPattern.hasMatch(clean) &&
        clean.length <= 15;
  }

  static bool _isHeaderNoise(String text) {
    final lower = text.toLowerCase();
    return lower.startsWith('student no') ||
        lower.startsWith('registration') ||
        lower.startsWith('study load') ||
        lower.startsWith('semester') ||
        lower.startsWith('school year') ||
        lower.startsWith('curriculum') ||
        lower.startsWith('sched') ||
        lower.startsWith('schedule');
  }
}
