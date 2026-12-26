import 'dart:convert';
import 'package:drift/drift.dart';
import '../app_database.dart';

part 'shift_pattern_dao.g.dart';

/// Data access for [ShiftPatterns] table.
@DriftAccessor(tables: [ShiftPatterns])
class ShiftPatternDao extends DatabaseAccessor<AppDatabase>
    with _$ShiftPatternDaoMixin {
  ShiftPatternDao(super.db);

  Stream<List<ShiftPattern>> watchAll() {
    return (select(shiftPatterns)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Stream<List<ShiftPattern>> watchActive() {
    return (select(shiftPatterns)
          ..where((t) => t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<ShiftPattern?> getById(String id) {
    return (select(shiftPatterns)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> upsertPattern(ShiftPatternsCompanion pattern) {
    return into(shiftPatterns).insertOnConflictUpdate(pattern);
  }

  Future<void> setActive(String id, bool isActive) {
    return (update(shiftPatterns)..where((t) => t.id.equals(id))).write(
      ShiftPatternsCompanion(
        isActive: Value(isActive),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> setDayOverride(
    String patternId,
    String ymd,
    String? shiftCode,
  ) {
    return transaction(() async {
      final existing = await getById(patternId);
      if (existing == null) return;
      final decoded = jsonDecode(existing.overridesJson);
      final next = decoded is Map<String, dynamic>
          ? Map<String, String>.fromEntries(
              decoded.entries
                  .where((e) => e.value is String)
                  .map((e) => MapEntry(e.key, e.value as String)),
            )
          : <String, String>{};
      if (shiftCode == null) {
        next.remove(ymd);
      } else {
        next[ymd] = shiftCode;
      }
      await (update(shiftPatterns)..where((t) => t.id.equals(patternId))).write(
        ShiftPatternsCompanion(
          overridesJson: Value(jsonEncode(next)),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  Future<void> logAttendance(
    String patternId,
    String ymd,
    String? status,
  ) {
    return transaction(() async {
      final existing = await getById(patternId);
      if (existing == null) return;
      final decoded = jsonDecode(existing.attendanceLogsJson);
      final next = decoded is Map<String, dynamic>
          ? Map<String, String>.fromEntries(
              decoded.entries
                  .where((e) => e.value is String)
                  .map((e) => MapEntry(e.key, e.value as String)),
            )
          : <String, String>{};
      if (status == null) {
        next.remove(ymd);
      } else {
        next[ymd] = status;
      }
      await (update(shiftPatterns)..where((t) => t.id.equals(patternId))).write(
        ShiftPatternsCompanion(
          attendanceLogsJson: Value(jsonEncode(next)),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  Future<int> deletePattern(String id) {
    return (delete(shiftPatterns)..where((t) => t.id.equals(id))).go();
  }
}
