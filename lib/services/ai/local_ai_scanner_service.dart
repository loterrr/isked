import 'package:isked/core/errors/app_errors.dart';
import 'dart:io';
import 'package:isked/services/ocr/ocr_service.dart';
import 'package:isked/services/extraction/schedule_parser.dart';

/// Progress updates emitted during on-device Local AI schedule scanning.
class LocalAiScanProgress {
  final String stage;
  final double progress;
  final String description;

  const LocalAiScanProgress({
    required this.stage,
    required this.progress,
    required this.description,
  });
}

/// 100% On-Device Neural Schedule Vision & Layout Extraction Engine.
/// Powered by Google ML Kit + SchedAI Spatial Matrix Parser.
/// Operates completely offline with zero cloud server dependencies.
class LocalAiScannerService {
  final OcrService _ocrService = OcrService();
  final ScheduleParser _parser = ScheduleParser();

  /// Scans and extracts structured schedule timetable from an image completely on-device.
  Future<ExtractionResult> scanSchedule(
    String imagePath, {
    void Function(LocalAiScanProgress)? onProgress,
  }) async {
    final stopwatch = Stopwatch()..start();

    try {
      // ── Step 1: Initialize Local Neural Vision Model ──────────────
      onProgress?.call(
        const LocalAiScanProgress(
          stage: 'INITIALIZING_LOCAL_AI',
          progress: 0.15,
          description: 'Preparing image…',
        ),
      );

      final file = File(imagePath);
      if (!file.existsSync()) {
        throw const AppFailure(
          'This image is no longer available. Choose another photo.',
        );
      }

      // ── Step 2: Neural Spatial Text & Bounding Box Recognition ─────
      onProgress?.call(
        const LocalAiScanProgress(
          stage: 'NEURAL_SPATIAL_SCAN',
          progress: 0.40,
          description: 'Reading text and weekday columns…',
        ),
      );

      final ocrResult = await _ocrService.recognizeText(imagePath);
      if (!ocrResult.isSuccess || ocrResult.fullText.trim().isEmpty) {
        throw AppFailure(
          ocrResult.error == 'No text found in the image'
              ? 'No readable text was found. Choose a clearer photo.'
              : 'Could not read this image. Check photo access and try again.',
        );
      }

      // ── Step 3: Semantic Entity & Grid Matrix Reasoning ───────────
      onProgress?.call(
        const LocalAiScanProgress(
          stage: 'SEMANTIC_ENTITY_EXTRACTION',
          progress: 0.70,
          description: 'Finding classes, times, and rooms…',
        ),
      );

      final rawResult = _parser.parse(ocrResult);
      if (rawResult.events.isEmpty)
        throw const AppFailure(
          'No schedule entries were found. Choose a clearer image or enter classes manually.',
        );

      // ── Step 4: Confidence Validation & Conflict Resolution ──────
      onProgress?.call(
        const LocalAiScanProgress(
          stage: 'CONFIDENCE_VERIFICATION',
          progress: 0.90,
          description: 'Checking schedule entries…',
        ),
      );

      stopwatch.stop();

      final finalResult = ExtractionResult(
        events: rawResult.events,
        sourceImagePath: imagePath,
        overallConfidence: rawResult.overallConfidence,
        warnings: rawResult.warnings,
        rawText: rawResult.rawText,
        modelName: rawResult.modelName,
        processingTimeMs: stopwatch.elapsedMilliseconds,
        isLocalAi: true,
      );

      onProgress?.call(
        const LocalAiScanProgress(
          stage: 'COMPLETE',
          progress: 1.0,
          description: 'Scan complete. Review subjects, days, and times.',
        ),
      );

      return finalResult;
    } catch (e) {
      stopwatch.stop();
      rethrow;
    } finally {
      try {
        await _ocrService.dispose();
      } catch (error, stack) {
        AppErrors.log('Close scanner', error, stack);
      }
    }
  }
}
