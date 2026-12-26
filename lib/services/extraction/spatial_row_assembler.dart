import 'package:isked/services/ocr/ocr_service.dart';
import 'package:isked/services/extraction/schedule_parser.dart';

/// Strategy 1: Universal Spatial Row Assembler.
/// Reconstructs multi-column tabular schedules (e.g. Assessment Forms, Certificate of Registration,
/// Study Load slips) by clustering OCR text into horizontal Y-bands and propagating continuation state.
class SpatialRowAssembler {
  // Regex patterns shared across extraction
  static final timeRangePattern = RegExp(
    r'(?<!\.\d)(?<!\d\.)\b(\d{1,2})(?:\s*[:\.]\s*(\d{2}))?\s*(am|pm|a\.m\.?(?!\w)|p\.m\.?(?!\w)|nn|noon)?\s*'
    r'(?:[\-–—−~/]|\bto\b)\s*'
    r'(\d{1,2})(?:\s*[:\.]\s*(\d{2}))?\s*(am|pm|a\.m\.?(?!\w)|p\.m\.?(?!\w)|nn|noon)?(?!\w)',
    caseSensitive: false,
  );

  static final militaryTimeRangePattern = RegExp(
    r'\b([0-2]?\d(?:[:\.]\d{2})|[0-2]\d{3})[hH]?\s*(?:[\-–—−~/]|\bto\b)\s*([0-2]?\d(?:[:\.]\d{2})|[0-2]\d{3})[hH]?\b',
    caseSensitive: false,
  );

  static final courseCodePattern = RegExp(
    r'\b([A-Z]{2,8})\s*[\-_]?\s*(\d{1,4}[A-Z]?)\b',
  );

  static final multiDayPattern = RegExp(
    r'\b(mwf|tths|tth|m-f|m-th|mth|m/w/f|t/th|mw|wf|thf|tf|fs|ms|ws|mtwtf|mtwthf|mtwth|m-w-f|t-th|th-f|t-f|f-s|m-s|s-s|sat-sun|sa/su|'
    r'(?:monday|tuesday|wednesday|thursday|friday|saturday|sunday|mon|tues?|wed|thu(?:r(?:s)?)?|fri|sat|sun)'
    r'(?:\s*[/,;&-]\s*(?:monday|tuesday|wednesday|thursday|friday|saturday|sunday|mon|tues?|wed|thu(?:r(?:s)?)?|fri|sat|sun))+)\b',
    caseSensitive: false,
  );

  static final dayTokenPattern = RegExp(
    r'(?<!\.)\b(monday|tuesday|wednesday|thursday|friday|saturday|sunday|'
    r'mon|tue|tues|wed|thu|thur|thurs|fri|sat|sun|'
    r'th|mo|tu|we|fr|sa|su|m|t|w|f|s)\b(?!\.)',
    caseSensitive: false,
  );

  static final locationPattern = RegExp(
    r'\b(?:IT\s+)?(?:ONLINE|ZOOM|MS\s+TEAMS|GOOGLE\s+MEET|CANVAS|BLACKBOARD|ASYNC|MODULAR|TBA|TBD|RM|LAB|ACCRED\s+RM|ROOM|HALL|BLDG|AVR|CL|GYM|AUDITORIUM)\s*(?:\d{1,4}[A-Z]?|ACCRED\s+RM)?\b',
    caseSensitive: false,
  );

  static final instructorPattern = RegExp(
    r'\b(?:Prof\.|Dr\.|Engr\.|Atty\.)?\s*([A-Z][a-z]+(?:\-[a-z]+)?\s+(?:[A-Z]\.\s+)?[A-Z][a-z]+)\b',
  );

  /// Assembles and parses events from spatial bounding box rows.
  List<ExtractedEvent> parse(OcrResult ocrResult, List<String> warnings) {
    final rows = reconstructSpatialRows(ocrResult);
    if (rows.isEmpty) return [];

    final events = <ExtractedEvent>[];
    String? currentSubjectTitle;
    String? currentLocation;
    String? currentInstructor;

    for (int i = 0; i < rows.length; i++) {
      final line = rows[i];

      // 1. Identify valid course code (e.g. CS 411, MATH 101, IT-204)
      RegExpMatch? validCourseMatch;
      for (final match in courseCodePattern.allMatches(line)) {
        if (!_isNonCourseCode(match, line)) {
          validCourseMatch = match;
          break;
        }
      }

      String? lineSubjectTitle;
      if (validCourseMatch != null) {
        currentSubjectTitle = extractSubjectDescription(line, validCourseMatch);
        lineSubjectTitle = currentSubjectTitle;
        currentLocation = null;
        currentInstructor = null;
      }

      // 2. Identify time range matches (avoiding overlapping 12h and military matches)
      final timeMatches = timeRangePattern.allMatches(line).toList();
      final militaryMatches = militaryTimeRangePattern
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

          // If no course code on line, extract text before time or check adjacent row
          if (lineSubjectTitle == null) {
            final beforeTime = line.substring(0, match.start).trim();
            final cleanedBefore = cleanSubjectPrefix(beforeTime);
            if (cleanedBefore.length >= 3 && !_isHeaderNoise(cleanedBefore)) {
              lineSubjectTitle = formatSubjectName(cleanedBefore);
              if (lineSubjectTitle != currentSubjectTitle) {
                currentLocation = null;
                currentInstructor = null;
              }
              currentSubjectTitle = lineSubjectTitle;
            } else if (currentSubjectTitle == null && i > 0) {
              final prevLine = rows[i - 1].trim();
              if (!timeRangePattern.hasMatch(prevLine) &&
                  prevLine.length >= 3) {
                final cleanedPrev = cleanTitle(prevLine);
                if (cleanedPrev.length >= 3 && !_isHeaderNoise(cleanedPrev)) {
                  lineSubjectTitle = formatSubjectName(cleanedPrev);
                }
              }
            }
          }

          event.title = lineSubjectTitle ?? currentSubjectTitle ?? 'Class';

          // Parse start and end time
          parseTimeRangeMatch(match, event);

          // Extract Day strictly right after time range or within line
          final dayAfterMatch = findDayAfterTime(line, match.end);
          final lineDayMatch =
              dayAfterMatch ??
              multiDayPattern.firstMatch(line) ??
              dayTokenPattern.firstMatch(line) ??
              (i + 1 < rows.length ? standaloneDayMatch(rows[i + 1]) : null) ??
              (i > 0 ? standaloneDayMatch(rows[i - 1]) : null);

          if (lineDayMatch != null) {
            event.day = normalizeDayName(lineDayMatch.group(0)!);
          } else {
            event.needsReview = true;
          }

          // Extract Location
          final locMatch = locationPattern.firstMatch(line);
          if (locMatch != null) {
            event.location = locMatch.group(0)?.trim();
            currentLocation = event.location;
          } else if (currentLocation != null) {
            event.location = currentLocation;
          }

          // Extract Instructor
          final instrMatch = instructorPattern.firstMatch(line);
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

  /// Reconstruct horizontal table rows from OCR line bounding boxes (Y-level grouping).
  List<String> reconstructSpatialRows(OcrResult ocrResult) {
    final allLines = <OcrLine>[];
    for (final block in ocrResult.blocks) {
      allLines.addAll(block.lines);
    }

    if (allLines.isEmpty) {
      return ocrResult.fullText
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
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

    // Sort lines vertically by Y position (top)
    allLines.sort((a, b) => getTop(a).compareTo(getTop(b)));

    // Group lines on roughly the same vertical Y band (within 18px)
    final rowBands = <List<OcrLine>>[];
    for (final line in allLines) {
      final top = getTop(line);
      bool added = false;

      for (final band in rowBands) {
        final bandTop = getTop(band.first);
        if ((top - bandTop).abs() < 18.0) {
          band.add(line);
          added = true;
          break;
        }
      }

      if (!added) {
        rowBands.add([line]);
      }
    }

    // Sort lines horizontally left-to-right within each row band
    final reconstructed = <String>[];
    for (final band in rowBands) {
      band.sort((a, b) => getLeft(a).compareTo(getLeft(b)));
      final joined = band
          .map((l) => l.text.trim())
          .where((t) => t.isNotEmpty)
          .join(' ');
      if (joined.isNotEmpty) {
        reconstructed.add(joined);
      }
    }

    return reconstructed;
  }

  /// Extracts Subject Description / Name from a row and includes course code.
  static String extractSubjectDescription(
    String line,
    RegExpMatch courseMatch,
  ) {
    final courseCode = courseMatch.group(0)!.trim();
    String afterCourse = line.substring(courseMatch.end).trim();

    // Cut off at units (e.g. 3.0, 1.0), time range (3-6 pm), room (IT RM, IT LAB), or section (BSCS)
    final cutoffMatch = RegExp(
      r'\b(?:\d\.\d|\d{1,2}[:\-]\d{2}|\d{1,2}\s*[\-–—~to/]+\s*\d{1,2}|IT\s+RM|IT\s+LAB|IT\s+ACCRED|BSCS|RM|LAB|ROOM|AVR)\b',
      caseSensitive: false,
    ).firstMatch(afterCourse);

    if (cutoffMatch != null && cutoffMatch.start > 0) {
      afterCourse = afterCourse.substring(0, cutoffMatch.start).trim();
    }

    final cleaned = cleanTitle(afterCourse);
    if (cleaned.isNotEmpty && cleaned.length >= 3) {
      final formattedCleaned = formatSubjectName(cleaned);
      if (formattedCleaned.toUpperCase().startsWith(courseCode.toUpperCase())) {
        return formattedCleaned;
      }
      return '$courseCode $formattedCleaned';
    }

    if (courseCode.isNotEmpty) {
      return courseCode;
    }

    return "Subject";
  }

  static String formatSubjectName(String name) {
    return name
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) {
          if (RegExp(r'^\d+$').hasMatch(w)) return w;
          if (w.length <= 4 &&
              w == w.toUpperCase() &&
              !w.contains(RegExp(r'[a-z]'))) {
            return w;
          }
          if (w.toLowerCase() == 'and') return 'and';
          if (w.toLowerCase() == 'of') return 'of';
          if (w.toLowerCase() == 'in') return 'in';
          if (w.toLowerCase() == 'to') return 'to';
          return w[0].toUpperCase() + w.substring(1).toLowerCase();
        })
        .join(' ');
  }

  static String cleanTitle(String text) {
    return text
        .replaceAll(RegExp(r'^[|\-_:;,.\s]+'), '')
        .replaceAll(RegExp(r'[|\-_:;,.\s]+$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static RegExpMatch? standaloneDayMatch(String text) {
    final clean = text.trim();
    final match =
        multiDayPattern.firstMatch(clean) ?? dayTokenPattern.firstMatch(clean);
    return match != null && match.start == 0 && match.end == clean.length
        ? match
        : null;
  }

  static String cleanSubjectPrefix(String text) {
    var clean = cleanTitle(text);
    final day =
        multiDayPattern.firstMatch(clean) ?? dayTokenPattern.firstMatch(clean);
    if (day != null && day.start == 0) {
      clean = cleanTitle(clean.substring(day.end));
    }
    if (locationPattern.hasMatch(clean) && clean.length <= 18) return '';
    return clean;
  }

  static RegExpMatch? findDayAfterTime(String line, int timeEndIndex) {
    if (timeEndIndex >= line.length) return null;
    final snippet = line.substring(timeEndIndex).trimLeft();

    final multiMatch = multiDayPattern.firstMatch(snippet);
    if (multiMatch != null && multiMatch.start <= 5) {
      return multiMatch;
    }

    final tokenMatch = dayTokenPattern.firstMatch(snippet);
    if (tokenMatch != null && tokenMatch.start <= 5) {
      return tokenMatch;
    }

    return null;
  }

  static bool _isNonCourseCode(RegExpMatch match, String line) {
    final codeStr = match.group(0)!.toUpperCase().replaceAll(' ', '');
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

    if (nonCoursePrefixes.contains(prefix)) {
      return true;
    }

    if (codeStr.startsWith('BSCS') ||
        codeStr.startsWith('BSIT') ||
        codeStr.startsWith('BSIS') ||
        codeStr.startsWith('ACT') ||
        codeStr.startsWith('BLIS') ||
        codeStr.startsWith('SEC')) {
      return true;
    }

    return false;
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

  static String normalizeDayName(String day) {
    final lower = day.toLowerCase().trim();
    const map = {
      'mon': 'Monday',
      'monday': 'Monday',
      'm': 'Monday',
      'mo': 'Monday',
      'tue': 'Tuesday',
      'tuesday': 'Tuesday',
      'tu': 'Tuesday',
      't': 'Tuesday',
      'tues': 'Tuesday',
      'wed': 'Wednesday',
      'wednesday': 'Wednesday',
      'w': 'Wednesday',
      'we': 'Wednesday',
      'thu': 'Thursday',
      'thursday': 'Thursday',
      'th': 'Thursday',
      'thurs': 'Thursday',
      'thur': 'Thursday',
      'h': 'Thursday',
      'fri': 'Friday',
      'friday': 'Friday',
      'f': 'Friday',
      'fr': 'Friday',
      'sat': 'Saturday',
      'saturday': 'Saturday',
      'sa': 'Saturday',
      's': 'Saturday',
      'sun': 'Sunday',
      'sunday': 'Sunday',
      'su': 'Sunday',
    };
    return map[lower] ?? day;
  }

  static void parseTimeRangeMatch(RegExpMatch match, ExtractedEvent event) {
    try {
      int startHour;
      int startMinute;
      int endHour;
      int endMinute;
      if (match.groupCount >= 6) {
        final rawStart = match.group(1)!;
        final rawEnd = match.group(4)!;
        startHour = int.parse(rawStart);
        endHour = int.parse(rawEnd);
        startMinute = int.parse(match.group(2) ?? '0');
        endMinute = int.parse(match.group(5) ?? '0');
        final startSuffix = match.group(3)?.toLowerCase().replaceAll('.', '');
        final endSuffix = match.group(6)?.toLowerCase().replaceAll('.', '');
        if ((startSuffix != null && (startHour < 1 || startHour > 12)) ||
            (endSuffix != null && (endHour < 1 || endHour > 12))) {
          event.fieldConfidence['invalidMeridiem'] = 0.0;
        }

        bool isPm(String suffix) => suffix != 'am';
        int convert(int hour, String suffix) =>
            hour % 12 + (isPm(suffix) ? 12 : 0);
        if (startSuffix != null && startHour >= 1 && startHour <= 12) {
          startHour = convert(startHour, startSuffix);
        }
        if (endSuffix != null && endHour >= 1 && endHour <= 12) {
          endHour = convert(endHour, endSuffix);
        }
        if (startSuffix == null &&
            endSuffix != null &&
            startHour >= 1 &&
            startHour <= 12) {
          final samePeriod = convert(startHour, endSuffix);
          // Prefer the stated period, except for a range crossing noon (10-1 PM).
          startHour = samePeriod <= endHour ? samePeriod : startHour % 12;
        } else if (endSuffix == null &&
            startSuffix != null &&
            endHour >= 1 &&
            endHour <= 12) {
          endHour = convert(endHour, startSuffix);
          if (endHour < startHour && endHour < 12) endHour += 12;
        } else if (startSuffix == null && endSuffix == null) {
          final explicit24Hour =
              startHour > 12 ||
              endHour > 12 ||
              (rawStart.length == 2 && rawStart.startsWith('0')) ||
              (rawEnd.length == 2 && rawEnd.startsWith('0'));
          if (!explicit24Hour) {
            // Retain legacy daytime interpretation, but require user confirmation.
            if (startHour >= 1 && startHour <= 6) startHour += 12;
            if (endHour >= 1 && endHour <= 6) endHour += 12;
            if (endHour < startHour && endHour < 12) endHour += 12;
            event.fieldConfidence['inferred'] = 0.0;
          }
        }
      } else {
        final from = match.group(1)!.replaceAll(RegExp(r'[:.]'), '');
        final to = match.group(2)!.replaceAll(RegExp(r'[:.]'), '');
        if (from.length != 4 || to.length != 4) return;
        startHour = int.parse(from.substring(0, 2));
        startMinute = int.parse(from.substring(2));
        endHour = int.parse(to.substring(0, 2));
        endMinute = int.parse(to.substring(2));
      }
      event.startTime =
          '${startHour.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')}';
      event.endTime =
          '${endHour.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}';
    } catch (_) {
      event.fieldConfidence['inferred'] = 0.0;
    }
  }
}
