import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isked/services/extraction/schedule_parser.dart';
import 'package:isked/services/ocr/ocr_service.dart';

class LocalModelInfo {
  final String id;
  final String name;
  final String description;
  final String parameterSize;
  final double diskSizeMb;
  final double ramUsageMb;
  final String format; // "GGUF Q4_K_M", "ONNX INT8", "TFLite INT4"
  final String recommendedFor;
  final bool isBuiltIn;
  final String downloadUrl;

  const LocalModelInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.parameterSize,
    required this.diskSizeMb,
    required this.ramUsageMb,
    required this.format,
    required this.recommendedFor,
    required this.downloadUrl,
    this.isBuiltIn = false,
  });
}

enum ModelDownloadStatus { active }

class LocalModelState {
  final LocalModelInfo modelInfo;
  final ModelDownloadStatus status;
  const LocalModelState({required this.modelInfo, required this.status});
}

class LocalModelCatalog {
  static const List<LocalModelInfo> availableModels = [
    LocalModelInfo(
      id: 'schedai-nano-v2',
      name: 'Built-in schedule scanner',
      description:
          'Instant scanning for standard study loads, CORs, and class schedules.',
      parameterSize: 'N/A',
      diskSizeMb: 48.0,
      ramUsageMb: 85.0,
      format: 'ML Kit OCR + rules',
      recommendedFor: 'Fastest · Recommended for all phones',
      downloadUrl: '',
      isBuiltIn: true,
    ),
  ];
}

class LocalModelManagerNotifier
    extends StateNotifier<Map<String, LocalModelState>> {
  LocalModelManagerNotifier()
    : super({
        for (final model in LocalModelCatalog.availableModels)
          model.id: LocalModelState(
            modelInfo: model,
            status: ModelDownloadStatus.active,
          ),
      });

  String get activeModelId => LocalModelCatalog.availableModels.first.id;

  /// Measures the actual text parser, excluding camera/OCR and model inference.
  Future<({double latencyMs, int tokensPerSecond, String outputSummary})>
  runBenchmark(String modelId) async {
    final stopwatch = Stopwatch()..start();
    final result = ScheduleParser().parse(
      const OcrResult(
        fullText:
            'CS 101 Algebra 8-9 AM Monday\nENG 202 English 9-10 AM Tuesday',
        blocks: [],
        isSuccess: true,
      ),
    );
    stopwatch.stop();
    return (
      latencyMs: stopwatch.elapsedMicroseconds / 1000,
      tokensPerSecond: 0,
      outputSummary:
          '${result.events.length} fixture classes parsed; text parser only. OCR and accuracy not measured.',
    );
  }
}

final localModelManagerProvider =
    StateNotifierProvider<
      LocalModelManagerNotifier,
      Map<String, LocalModelState>
    >((ref) => LocalModelManagerNotifier());
