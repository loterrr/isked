import 'package:isked/services/ocr/ocr_service.dart';
import 'package:isked/services/extraction/schedule_parser.dart';
import 'package:isked/services/extraction/spatial_row_assembler.dart';

/// Strategy 4: Linear Unstructured Stream Parser.
/// Scans freeform text streams, syllabus outlines, bullet points, emails, and notes.
class LinearStreamParser {
  List<ExtractedEvent> parse(OcrResult ocrResult, List<String> warnings) {
    final rawLines = ocrResult.fullText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (rawLines.isEmpty) return [];

    final events = <ExtractedEvent>[];
    String? currentSubjectTitle;
    String? currentLocation;
    String? currentInstructor;
    String? currentDay;

    for (int i = 0; i < rawLines.length; i++) {
      final line = rawLines[i];
      final dayHeading = SpatialRowAssembler.standaloneDayMatch(line);
      if (dayHeading != null) {
        currentDay = SpatialRowAssembler.normalizeDayName(dayHeading.group(0)!);
        currentSubjectTitle = null;
        currentLocation = null;
        currentInstructor = null;
        continue;
      }

      // Check for Course Code on line
      RegExpMatch? courseMatch;
      for (final m in SpatialRowAssembler.courseCodePattern.allMatches(line)) {
        if (!_isNonCourseCode(m, line)) {
          courseMatch = m;
          break;
        }
      }

      String? lineSubjectTitle;
      if (courseMatch != null) {
        currentSubjectTitle = SpatialRowAssembler.extractSubjectDescription(
          line,
          courseMatch,
        );
        lineSubjectTitle = currentSubjectTitle;
        currentLocation = null;
        currentInstructor = null;
      }

      // Check for Time range matches (avoiding overlapping 12h and military matches)
      final timeMatches = SpatialRowAssembler.timeRangePattern
          .allMatches(line)
          .toList();
      final militaryMatches = SpatialRowAssembler.militaryTimeRangePattern
          .allMatches(line)
          .toList();
      final allMatches = <RegExpMatch>[...timeMatches];
      for (final mm in militaryMatches) {
        final overlaps = allMatches.any(
          (m) =>
              (mm.start >= m.start && mm.start < m.end) ||
              (mm.end > m.start && mm.end <= m.end),
        );
        if (!overlaps) {
          allMatches.add(mm);
        }
      }

      if (allMatches.isNotEmpty) {
        for (final match in allMatches) {
          final event = ExtractedEvent();

          if (lineSubjectTitle == null) {
            final beforeTime = line.substring(0, match.start).trim();
            final cleanedBefore = SpatialRowAssembler.cleanSubjectPrefix(
              beforeTime,
            );
            if (_isSubjectText(cleanedBefore)) {
              lineSubjectTitle = SpatialRowAssembler.formatSubjectName(
                cleanedBefore,
              );
              if (lineSubjectTitle != currentSubjectTitle) {
                currentLocation = null;
                currentInstructor = null;
              }
              currentSubjectTitle = lineSubjectTitle;
            } else {
              // Lists and card text often put the subject AFTER the time.
              // Restrict to one range so a neighboring class is not consumed.
              final afterTime = allMatches.length == 1
                  ? SpatialRowAssembler.cleanSubjectPrefix(
                      line.substring(match.end),
                    )
                  : '';
              if (_isSubjectText(afterTime)) {
                lineSubjectTitle = SpatialRowAssembler.formatSubjectName(
                  afterTime,
                );
                currentSubjectTitle = lineSubjectTitle;
                currentLocation = null;
                currentInstructor = null;
              }
            }
            if (lineSubjectTitle == null &&
                currentSubjectTitle == null &&
                i + 1 < rawLines.length &&
                _isSubjectText(rawLines[i + 1])) {
              lineSubjectTitle = SpatialRowAssembler.formatSubjectName(
                rawLines[i + 1],
              );
            } else if (lineSubjectTitle == null &&
                currentSubjectTitle == null &&
                i > 0) {
              final prevLine = rawLines[i - 1].trim();
              if (!SpatialRowAssembler.timeRangePattern.hasMatch(prevLine) &&
                  prevLine.length >= 3) {
                final cleanedPrev = SpatialRowAssembler.cleanTitle(prevLine);
                if (_isSubjectText(cleanedPrev)) {
                  lineSubjectTitle = SpatialRowAssembler.formatSubjectName(
                    cleanedPrev,
                  );
                }
              }
            }
          }

          event.title = lineSubjectTitle ?? currentSubjectTitle ?? 'Class';
          SpatialRowAssembler.parseTimeRangeMatch(match, event);

          // Extract Day
          final dayAfterMatch = SpatialRowAssembler.findDayAfterTime(
            line,
            match.end,
          );
          final lineDayMatch =
              dayAfterMatch ??
              SpatialRowAssembler.multiDayPattern.firstMatch(line) ??
              SpatialRowAssembler.dayTokenPattern.firstMatch(line) ??
              (currentDay == null && i + 1 < rawLines.length
                  ? SpatialRowAssembler.standaloneDayMatch(rawLines[i + 1])
                  : null) ??
              (i > 0
                  ? SpatialRowAssembler.standaloneDayMatch(rawLines[i - 1])
                  : null);

          if (lineDayMatch != null) {
            event.day = SpatialRowAssembler.normalizeDayName(
              lineDayMatch.group(0)!,
            );
          } else if (currentDay != null) {
            event.day = currentDay;
          } else {
            event.needsReview = true;
          }

          // Extract Location
          final locMatch = SpatialRowAssembler.locationPattern.firstMatch(line);
          if (locMatch != null) {
            event.location = locMatch.group(0)?.trim();
            currentLocation = event.location;
          } else if (currentLocation != null) {
            event.location = currentLocation;
          }

          // Extract Instructor
          final instrMatch = SpatialRowAssembler.instructorPattern.firstMatch(
            line,
          );
          if (instrMatch != null &&
              !(event.title ?? '').contains(instrMatch.group(0)!)) {
            event.instructor = instrMatch.group(0);
            currentInstructor = event.instructor;
          } else if (currentInstructor != null) {
            event.instructor = currentInstructor;
          }

          events.add(event);
        }
      }
    }

    return events;
  }

  static bool _isSubjectText(String text) {
    final clean = SpatialRowAssembler.cleanTitle(text);
    return clean.length >= 3 &&
        RegExp(r'[A-Za-z]').hasMatch(clean) &&
        !_isHeaderNoise(clean) &&
        SpatialRowAssembler.standaloneDayMatch(clean) == null &&
        !SpatialRowAssembler.timeRangePattern.hasMatch(clean) &&
        !SpatialRowAssembler.militaryTimeRangePattern.hasMatch(clean) &&
        !(SpatialRowAssembler.locationPattern.hasMatch(clean) &&
            clean.length <= 18);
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
