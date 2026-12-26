import 'package:drift/drift.dart';
import '../app_database.dart';

part 'import_dao.g.dart';

/// Data access for [Imports] table.
@DriftAccessor(tables: [Imports])
class ImportDao extends DatabaseAccessor<AppDatabase> with _$ImportDaoMixin {
  ImportDao(super.db);

  /// Watch all imports.
  Stream<List<Import>> watchAll() {
    return (select(
      imports,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
  }

  /// Get an import by ID.
  Future<Import?> getById(String id) {
    return (select(imports)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Insert a new import record.
  Future<void> insertImport(ImportsCompanion record) {
    return into(imports).insert(record);
  }

  /// Update import status.
  Future<void> updateStatus(String id, String status, {double? confidence}) {
    return (update(imports)..where((t) => t.id.equals(id))).write(
      ImportsCompanion(
        processingStatus: Value(status),
        confidence: Value(confidence),
      ),
    );
  }

  /// Link import to a schedule.
  Future<void> linkToSchedule(String importId, String scheduleId) {
    return (update(imports)..where((t) => t.id.equals(importId))).write(
      ImportsCompanion(scheduleId: Value(scheduleId)),
    );
  }

  /// Delete an import.
  Future<int> deleteImport(String id) {
    return (delete(imports)..where((t) => t.id.equals(id))).go();
  }
}
