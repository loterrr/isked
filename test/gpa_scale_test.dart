import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isked/data/database/app_database.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/providers/preferences_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late ProviderContainer container;
  setUp(() {
    SharedPreferences.setMockInitialValues({'gpa_scale_type': 'percentage'});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test(
    'scale change with grades is rejected even before settings finish loading',
    () async {
      await db
          .into(db.grades)
          .insert(
            GradesCompanion.insert(
              id: 'grade',
              subjectTitle: 'Synthetic class',
              grade: 95,
            ),
          );
      final notifier = container.read(gpaScaleTypeProvider.notifier);
      await expectLater(notifier.setScale('us'), throwsA(anything));
      expect(container.read(gpaScaleTypeProvider), 'percentage');
      expect(
        (await SharedPreferences.getInstance()).getString('gpa_scale_type'),
        'percentage',
      );
      await notifier.setScale('percentage');
    },
  );

  test('empty grade book permits scale change', () async {
    await container.read(gpaScaleTypeProvider.notifier).setScale('us');
    expect(container.read(gpaScaleTypeProvider), 'us');
    expect(
      (await SharedPreferences.getInstance()).getString('gpa_scale_type'),
      'us',
    );
  });
}
