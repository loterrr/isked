import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isked/services/ai/local_model_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalModelCatalog & LocalModelManager Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Catalog offers only the built-in scanner and no downloads', () {
      final models = LocalModelCatalog.availableModels;
      expect(models.isNotEmpty, true);

      final builtIn = models.firstWhere((m) => m.isBuiltIn);
      expect(builtIn.id, 'schedai-nano-v2');
      expect(builtIn.diskSizeMb <= 50.0, true);
      expect(builtIn.ramUsageMb <= 100.0, true);

      expect(models, hasLength(1));
      expect(builtIn.downloadUrl, isEmpty);
    });

    test(
      'LocalModelManagerNotifier initializes with default active model',
      () async {
        final notifier = LocalModelManagerNotifier();
        await Future.delayed(const Duration(milliseconds: 50));

        expect(notifier.activeModelId, 'schedai-nano-v2');
        expect(notifier.state.containsKey('schedai-nano-v2'), true);
        expect(
          notifier.state['schedai-nano-v2']?.status,
          ModelDownloadStatus.active,
        );
      },
    );

    test(
      'Legacy downloaded model selection falls back to built-in scanner',
      () async {
        SharedPreferences.setMockInitialValues({
          'active_local_model_id': 'gemma-mini-0.5b',
        });
        final notifier = LocalModelManagerNotifier();
        await Future.delayed(const Duration(milliseconds: 50));

        expect(notifier.activeModelId, 'schedai-nano-v2');
        expect(
          notifier.state['schedai-nano-v2']?.status,
          ModelDownloadStatus.active,
        );
      },
    );

    test('Runs on-device benchmark test successfully', () async {
      final notifier = LocalModelManagerNotifier();
      await Future.delayed(const Duration(milliseconds: 50));

      final benchmark = await notifier.runBenchmark('schedai-nano-v2');
      expect(benchmark.tokensPerSecond, 0);
      expect(benchmark.latencyMs > 0, true);
      expect(benchmark.outputSummary, contains('2 fixture classes'));
      expect(benchmark.outputSummary, contains('accuracy not measured'));
    });
  });
}
