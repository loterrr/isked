import 'package:isked/core/errors/app_errors.dart';
import 'package:isked/services/ocr/ocr_service.dart';
import 'package:isked/services/extraction/spatial_row_assembler.dart';
import 'package:isked/services/extraction/radial_anchor_graph_matcher.dart';
import 'package:isked/services/extraction/matrix_grid_slicer.dart';
import 'package:isked/services/extraction/linear_stream_parser.dart';
import 'package:isked/domain/engine/schedule_validation.dart';
import 'package:isked/services/extraction/subject_matcher.dart';

/// Result of schedule extraction with Local AI telemetry.
class ExtractionResult {
  final List<ExtractedEvent> events;
  final String? sourceImagePath;
  final double overallConfidence;
  final List<String> warnings;
  final String rawText;
  final String modelName;
  final int processingTimeMs;
  final bool isLocalAi;

  const ExtractionResult({
    required this.events,
    this.sourceImagePath,
    required this.overallConfidence,
    required this.warnings,
    required this.rawText,
    this.modelName =
        'Google ML Kit Neural Vision + SchedAI Spatial Ensemble Engine',
    this.processingTimeMs = 0,
    this.isLocalAi = true,
  });
}

/// A single extracted event with confidence scores.
class ExtractedEvent {
  String? title;
  String? day;
  String? startTime; // "HH:mm" format
  String? endTime; // "HH:mm" format
  String? location;
  String? instructor;
  String? category;
  int? color;
  int? sourceColor;
  String? originalTitle;
  double confidence;
  bool needsReview;
  Map<String, double> fieldConfidence;

  ExtractedEvent({
    this.title,
    this.day,
    this.startTime,
    this.endTime,
    this.location,
    this.instructor,
    this.category,
    this.color,
    this.sourceColor,
    this.originalTitle,
    this.confidence = 0.5,
    this.needsReview = true,
    Map<String, double>? fieldConfidence,
  }) : fieldConfidence = fieldConfidence ?? {};

  /// Convert day string to ISO weekday (1=Mon..7=Sun).
  int? get dayOfWeek {
    if (day == null) return null;
    return dayNameToNumber(day!);
  }

  static int? dayNameToNumber(String dayStr) {
    final normalized = dayStr.trim().toLowerCase();
    const dayMap = {
      'monday': 1,
      'mon': 1,
      'm': 1,
      'mo': 1,
      'tuesday': 2,
      'tue': 2,
      't': 2,
      'tu': 2,
      'tues': 2,
      'wednesday': 3,
      'wed': 3,
      'w': 3,
      'we': 3,
      'thursday': 4,
      'thu': 4,
      'th': 4,
      'thurs': 4,
      'thur': 4,
      'h': 4,
      'friday': 5,
      'fri': 5,
      'f': 5,
      'fr': 5,
      'saturday': 6,
      'sat': 6,
      'sa': 6,
      's': 6,
      'sunday': 7,
      'sun': 7,
      'su': 7,
    };
    return dayMap[normalized];
  }
}

/// Universal Multi-Strategy Layout-Agnostic Schedule Extraction Engine.
/// Combines 4 specialized spatial and semantic strategies concurrently with ensemble fusion:
///  1. SpatialRowAssembler (Multi-column tabular study loads & assessment forms)
///  2. RadialAnchorGraphMatcher (Card-based UI screenshots & 2D proximity graphs)
///  3. MatrixGridSlicer (Weekly timetable calendar matrix grids)
///  4. LinearStreamParser (Freeform linear syllabi, lists & emails)
class ScheduleParser {
  final SpatialRowAssembler _spatialAssembler = SpatialRowAssembler();
  final RadialAnchorGraphMatcher _radialMatcher = RadialAnchorGraphMatcher();
  final MatrixGridSlicer _matrixSlicer = MatrixGridSlicer();
  final LinearStreamParser _linearParser = LinearStreamParser();

  static final categoryPattern = RegExp(
    r'\b(internship|intern|ojt|practicum|work|duty|shift|training|'
    r'lecture|lec|laboratory|lab|tutorial|tut|seminar|sem|'
    r'workshop|clinic|recitation|discussion)\b',
    caseSensitive: false,
  );

  /// Main AI Parse Entry Point.
  ExtractionResult parse(OcrResult ocrResult) {
    final sanitizedOcr = _sanitizeOcrResult(ocrResult);
    final rawText = sanitizedOcr.fullText;
    final warnings = List<String>.from(sanitizedOcr.warnings);

    if (rawText.trim().isEmpty && sanitizedOcr.blocks.isEmpty) {
      return ExtractionResult(
        events: [],
        overallConfidence: 0,
        warnings: ['No text detected in the image'],
        rawText: '',
      );
    }

    // ── Multi-Strategy Ensemble Execution ──────────────────────────────
    final strategyCandidates = <List<ExtractedEvent>>[];

    List<ExtractedEvent> attempt(
      String layout,
      List<ExtractedEvent> Function() parse,
    ) {
      try {
        return parse();
      } catch (error, stack) {
        AppErrors.log('Parse $layout', error, stack);
        warnings.add(
          'Could not fully read the $layout layout. Check extracted entries.',
        );
        return [];
      }
    }

    // Strategy 1: Weekly Calendar Matrix Grid (Highest precision for multi-column day calendars)
    final matrixEvents = attempt(
      'weekday grid',
      () => _matrixSlicer.parse(sanitizedOcr, warnings),
    );
    if (matrixEvents.isNotEmpty) {
      strategyCandidates.add(matrixEvents);
    }

    // Strategy 2: Multi-Column Tabular Spatial Row Assembler
    final spatialEvents = attempt(
      'table',
      () => _spatialAssembler.parse(sanitizedOcr, warnings),
    );
    if (spatialEvents.isNotEmpty) {
      strategyCandidates.add(spatialEvents);
    }

    // Strategy 3: 2D Radial Anchor Graph & Card Matcher
    final radialEvents = attempt(
      'cards',
      () => _radialMatcher.parse(sanitizedOcr, warnings),
    );
    if (radialEvents.isNotEmpty) {
      strategyCandidates.add(radialEvents);
    }

    // Strategy 4: Linear Unstructured Stream Scanner
    final linearEvents = attempt(
      'text list',
      () => _linearParser.parse(sanitizedOcr, warnings),
    );
    if (linearEvents.isNotEmpty) {
      strategyCandidates.add(linearEvents);
    }

    // ── Ensemble Candidate Fusion ──────────────────────────────────────
    var events = _synthesizeEnsemble(strategyCandidates);

    // Fallback if ensemble synthesis produced nothing
    if (events.isEmpty && strategyCandidates.isNotEmpty) {
      events = strategyCandidates.first;
    }

    // Expand multi-day entries (e.g. MWF -> Mon, Wed, Fri)
    events = expandMultiDayEvents(events);

    SubjectMatcher.match(events, warnings);

    // Deduplicate identical events (same day, start, end, title)
    events = deduplicateEvents(events);

    // Normalize and calculate confidence per event
    final finalEvents = <ExtractedEvent>[];
    for (final event in events) {
      normalizeEventData(event);
      calculateConfidence(event);
      if (event.needsReview) {
        final issue = ScheduleValidation.eventError(
          title: event.title,
          weekday: event.dayOfWeek,
          start: event.startTime,
          end: event.endTime,
        );
        if (issue != null) {
          warnings.add('${event.title ?? 'Class'}: $issue');
        } else if (event.fieldConfidence['inferred'] == 0.0 ||
            event.fieldConfidence['invalidMeridiem'] == 0.0) {
          warnings.add(
            '${event.title ?? 'Class'}: Confirm the start and end times.',
          );
        }
      }

      if (event.title != null || event.startTime != null) {
        finalEvents.add(event);
      }
    }

    if (finalEvents.isEmpty) {
      warnings.add(
        'Could not automatically parse schedule entries. Try taking a clearer photo or manually edit the table.',
      );
    }

    double totalConfidence = 0;
    for (final event in finalEvents) {
      totalConfidence += event.confidence;
    }
    final overallConfidence = finalEvents.isEmpty
        ? 0.0
        : totalConfidence / finalEvents.length;

    return ExtractionResult(
      events: finalEvents,
      overallConfidence: overallConfidence,
      warnings: warnings,
      rawText: rawText,
      modelName:
          'Google ML Kit Neural Vision + SchedAI Spatial Ensemble Engine',
    );
  }

  /// Synthesizes the best candidates across all strategy results.
  List<ExtractedEvent> _synthesizeEnsemble(
    List<List<ExtractedEvent>> candidateSets,
  ) {
    if (candidateSets.isEmpty) return [];

    List<ExtractedEvent> bestSet = candidateSets.first;
    double bestScore = -1.0;

    // A detected weekday matrix has bounded column ownership. Other strategies
    // reconstruct rows across columns and must not replace this layout merely
    // because their merged or duplicated candidates inflate the count.
    final matrixSet = candidateSets
        .where(
          (set) =>
              set.isNotEmpty &&
              set.every((e) => e.fieldConfidence['layout'] == 1.0),
        )
        .firstOrNull;

    for (final set in candidateSets) {
      if (set.isEmpty) continue;
      int richCount = 0;
      final distinctDays = <String>{};
      double titleQuality = 0;

      for (final e in set) {
        if (e.day != null) distinctDays.add(e.day!);
        if (e.title != null &&
            e.title != 'Class' &&
            e.title != 'Subject' &&
            e.title != 'Unknown Title') {
          richCount++;
          final wordCount = e.title!
              .split(' ')
              .where((w) => w.isNotEmpty)
              .length;
          final courseCodesInTitle = SpatialRowAssembler.courseCodePattern
              .allMatches(e.title!)
              .length;

          // Severe penalty if a single event title contains multiple course codes (e.g. CS 101 and ENG 202 merged across columns)
          if (courseCodesInTitle > 1) {
            titleQuality -= 5.0;
          } else if (wordCount > 7) {
            titleQuality += 0.3;
          } else {
            titleQuality += 1.5;
          }
        }
      }

      final score =
          (richCount * 2.0) + (distinctDays.length * 2.0) + titleQuality;
      if (score > bestScore) {
        bestScore = score;
        bestSet = set;
      }
    }

    if (matrixSet != null) bestSet = matrixSet;

    // Cross-fuse missing metadata (rooms, instructors) from other candidate sets
    final fusedEvents = <ExtractedEvent>[];
    for (final event in bestSet) {
      final clone = ExtractedEvent(
        title: event.title,
        day: event.day,
        startTime: event.startTime,
        endTime: event.endTime,
        location: event.location,
        instructor: event.instructor,
        category: event.category,
        color: event.color,
        sourceColor: event.sourceColor,
        originalTitle: event.originalTitle,
        needsReview: event.needsReview,
        fieldConfidence: Map.from(event.fieldConfidence),
      );

      // Search if another strategy found location or instructor for same day/time
      for (final set in candidateSets) {
        if (set == bestSet) continue;
        for (final other in set) {
          if (other.day == clone.day &&
              other.startTime == clone.startTime &&
              other.endTime == clone.endTime &&
              other.title?.trim().toLowerCase() ==
                  clone.title?.trim().toLowerCase()) {
            if (clone.location == null && other.location != null) {
              clone.location = other.location;
            }
            if (clone.instructor == null && other.instructor != null) {
              clone.instructor = other.instructor;
            }
            if ((clone.title == null || clone.title == 'Class') &&
                other.title != null &&
                other.title != 'Class') {
              clone.title = other.title;
            }
          }
        }
      }

      fusedEvents.add(clone);
    }

    return fusedEvents;
  }

  /// Sanitizes OCR result applying typo and OCR character repairs across all lines and blocks.
  OcrResult _sanitizeOcrResult(OcrResult input) {
    final cleanFullText = preprocessOcrText(input.fullText);
    final cleanBlocks = input.blocks.map((b) {
      final cleanLines = b.lines.map((l) {
        return OcrLine(
          text: preprocessOcrText(l.text),
          boundingBox: l.boundingBox,
          sourceColor: l.sourceColor,
          elements: l.elements
              .map(
                (e) => OcrElement(
                  text: preprocessOcrText(e.text),
                  boundingBox: e.boundingBox,
                ),
              )
              .toList(),
        );
      }).toList();
      return OcrBlock(
        text: preprocessOcrText(b.text),
        lines: cleanLines,
        boundingBox: b.boundingBox,
      );
    }).toList();
    return OcrResult(
      fullText: cleanFullText,
      blocks: cleanBlocks,
      isSuccess: input.isSuccess,
      error: input.error,
      warnings: input.warnings,
    );
  }

  /// Clean common OCR misread characters before pattern parsing.
  String preprocessOcrText(String text) {
    return text
        .replaceAll('O0:', '00:')
        .replaceAll('o0:', '00:')
        .replaceAll(':O0', ':00')
        .replaceAll(':o0', ':00')
        .replaceAll(RegExp(r'\bO0\b'), '00')
        .replaceAll(RegExp(r'\bl2:'), '12:')
        .replaceAll(RegExp(r'\bl0:'), '10:')
        .replaceAll(RegExp(r'\bll:'), '11:')
        .replaceAll(RegExp(r'\bl:'), '1:')
        .replaceAll(RegExp(r'\bl2\b'), '12')
        .replaceAll(RegExp(r'\bl0\b'), '10')
        .replaceAll(RegExp(r'\bll\b'), '11');
  }

  /// Expand multi-day events into individual discrete classes.
  List<ExtractedEvent> expandMultiDayEvents(List<ExtractedEvent> events) {
    final expanded = <ExtractedEvent>[];

    for (final event in events) {
      final day = event.day?.trim().toUpperCase();

      if (day != null && (day.length > 1 || day.contains('/'))) {
        final days = resolveMultiDayTag(day);
        for (final resolvedDay in days) {
          final clone = ExtractedEvent(
            title: event.title,
            day: resolvedDay,
            startTime: event.startTime,
            endTime: event.endTime,
            location: event.location,
            instructor: event.instructor,
            category: event.category,
            color: event.color,
            sourceColor: event.sourceColor,
            originalTitle: event.originalTitle,
            confidence: event.confidence,
            needsReview: event.needsReview,
            fieldConfidence: Map.from(event.fieldConfidence),
          );
          expanded.add(clone);
        }
      } else {
        expanded.add(event);
      }
    }

    return expanded;
  }

  List<String> resolveMultiDayTag(String tag) {
    final clean = tag
        .replaceAll('/', '')
        .replaceAll('-', '')
        .replaceAll(' ', '')
        .toUpperCase();
    switch (clean) {
      case 'MWF':
        return ['Monday', 'Wednesday', 'Friday'];
      case 'TTH':
        return ['Tuesday', 'Thursday'];
      case 'TTHS':
        return ['Tuesday', 'Thursday', 'Saturday'];
      case 'MW':
        return ['Monday', 'Wednesday'];
      case 'WF':
        return ['Wednesday', 'Friday'];
      case 'THF':
      case 'THFR':
        return ['Thursday', 'Friday'];
      case 'TF':
        return ['Tuesday', 'Friday'];
      case 'FS':
        return ['Friday', 'Saturday'];
      case 'MS':
        return ['Monday', 'Saturday'];
      case 'WS':
        return ['Wednesday', 'Saturday'];
      case 'SS':
      case 'SATSUN':
      case 'SASU':
        return ['Saturday', 'Sunday'];
      case 'MF':
      case 'MTWTF':
      case 'MTWTHF':
        return ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
      case 'MTH':
        return ['Monday', 'Thursday'];
      case 'MTWTH':
        return ['Monday', 'Tuesday', 'Wednesday', 'Thursday'];
      default:
        final tokens = tag.split(RegExp(r'\s*[/,;&-]\s*'));
        if (tokens.length > 1 &&
            tokens.every((t) => ExtractedEvent.dayNameToNumber(t) != null)) {
          return tokens
              .map(SpatialRowAssembler.normalizeDayName)
              .toSet()
              .toList();
        }
        return [SpatialRowAssembler.normalizeDayName(tag)];
    }
  }

  void normalizeEventData(ExtractedEvent event) {
    if (event.category == null) {
      final text = "${event.title ?? ''} ${event.location ?? ''}".toLowerCase();
      final catMatch = categoryPattern.firstMatch(text);
      if (catMatch != null) {
        event.category = normalizeCategory(catMatch.group(0)!);
      } else {
        event.category = 'class';
      }
    }
  }

  String normalizeCategory(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('intern') ||
        lower.contains('ojt') ||
        lower.contains('practicum') ||
        lower.contains('work') ||
        lower.contains('duty')) {
      return 'internship';
    }
    if (lower.contains('lab')) return 'lab';
    if (lower.contains('lec')) return 'lecture';
    if (lower.contains('sem')) return 'seminar';
    if (lower.contains('tut')) return 'tutorial';
    if (lower.contains('work')) return 'workshop';
    return 'class';
  }

  void calculateConfidence(ExtractedEvent event) {
    double conf = 0.0;

    // Title confidence
    if (event.title != null &&
        event.title!.isNotEmpty &&
        event.title != 'Subject' &&
        event.title != 'Class' &&
        event.title != 'Unknown Title') {
      conf += 0.35;
      event.fieldConfidence['title'] = 0.9;
    } else {
      event.fieldConfidence['title'] = 0.3;
    }

    // Time confidence
    if (ScheduleValidation.validInterval(event.startTime, event.endTime)) {
      conf += 0.35;
      event.fieldConfidence['time'] = 0.95;
    } else {
      event.fieldConfidence['time'] = 0.2;
    }

    // Day confidence
    if (event.dayOfWeek != null) {
      conf += 0.20;
      event.fieldConfidence['day'] = 0.9;
    } else {
      event.fieldConfidence['day'] = 0.2;
    }

    // Location / Instructor bonus
    if (event.location != null && event.location!.isNotEmpty) {
      conf += 0.05;
      event.fieldConfidence['location'] = 0.85;
    }
    if (event.instructor != null && event.instructor!.isNotEmpty) {
      conf += 0.05;
      event.fieldConfidence['instructor'] = 0.85;
    }

    event.confidence = conf.clamp(
      0.1,
      (event.fieldConfidence['inferred'] == 0.0 ||
              event.fieldConfidence['matchedLabel'] == 0.0 ||
              event.fieldConfidence['invalidMeridiem'] == 0.0)
          ? 0.65
          : 1.0,
    );
    event.needsReview =
        event.fieldConfidence['inferred'] == 0.0 ||
        event.fieldConfidence['matchedLabel'] == 0.0 ||
        event.fieldConfidence['invalidMeridiem'] == 0.0 ||
        event.confidence < 0.70 ||
        ScheduleValidation.eventError(
              title: event.title,
              weekday: event.dayOfWeek,
              start: event.startTime,
              end: event.endTime,
            ) !=
            null;
  }

  /// Deduplicates events with identical Day + StartTime + EndTime + Title
  List<ExtractedEvent> deduplicateEvents(List<ExtractedEvent> events) {
    final unique = <String, ExtractedEvent>{};
    for (final e in events) {
      final key =
          '${e.day}_${e.startTime}_${e.endTime}_${e.title?.toLowerCase()}';
      if (!unique.containsKey(key)) {
        unique[key] = e;
      }
    }
    return unique.values.toList();
  }
}
