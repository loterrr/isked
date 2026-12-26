import 'package:isked/core/errors/app_errors.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as drift;
import 'package:isked/data/database/app_database.dart';
import 'package:isked/data/database/daos/assignment_dao.dart';
import 'package:isked/data/models/assignment_model.dart';
import 'package:isked/providers/database_provider.dart';
import 'package:isked/services/widget_service.dart';
import 'package:isked/services/notification_service.dart';
import 'package:isked/providers/preferences_provider.dart';

/// Stream of all assignments from Drift SQLite.
final allAssignmentsDbProvider = StreamProvider<List<Assignment>>((ref) {
  return ref.watch(assignmentDaoProvider).watchAll();
});

/// Reactive assignment list provider that exposes [AssignmentItem] for UI compatibility
/// while persisting all records inside SQLite through [AssignmentDao].
final assignmentsProvider =
    StateNotifierProvider<AssignmentNotifier, List<AssignmentItem>>((ref) {
      final assignmentDao = ref.watch(assignmentDaoProvider);
      final widgetService = ref.watch(widgetServiceProvider);
      final notificationService = ref.watch(notificationServiceProvider);
      final use24h = ref.watch(use24hProvider);

      return AssignmentNotifier(
        assignmentDao,
        widgetService,
        notificationService,
        use24h,
      );
    });

class AssignmentNotifier extends StateNotifier<List<AssignmentItem>> {
  static const _legacyKey = 'user_assignments_list';
  final AssignmentDao _dao;
  final WidgetService _widgetService;
  final bool _use24h;

  StreamSubscription? _subscription;
  bool hasLoaded = false;
  String? loadError;

  AssignmentNotifier(
    this._dao,
    this._widgetService,
    NotificationService notificationService,
    this._use24h,
  ) : super([]) {
    AppErrors.background(_initAndMigrate(), 'load tasks', notify: true);
  }

  @override
  void dispose() {
    final subscription = _subscription;
    if (subscription != null)
      AppErrors.background(subscription.cancel(), 'close assignment listener');
    super.dispose();
  }

  Future<void> _initAndMigrate() async {
    // 1. Check if we need to migrate from legacy SharedPreferences JSON
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_legacyKey);

      if (jsonStr != null && jsonStr.isNotEmpty) {
        try {
          final List list = jsonDecode(jsonStr);
          final legacyItems = list
              .map((e) => AssignmentItem.fromJson(e))
              .toList();

          await _dao.attachedDatabase.transaction(() async {
            for (final item in legacyItems) {
              await _dao
                  .into(_dao.assignments)
                  .insert(
                    AssignmentsCompanion(
                      id: drift.Value(item.id),
                      title: drift.Value(item.title),
                      subjectTitle: drift.Value(item.subjectTitle),
                      dueDate: drift.Value(item.dueDate),
                      type: drift.Value(item.type.name),
                      isCompleted: drift.Value(item.isCompleted),
                      createdAt: drift.Value(DateTime.now()),
                      updatedAt: drift.Value(DateTime.now()),
                    ),
                    mode: drift.InsertMode.insertOrIgnore,
                  );
            }
          });
          // Remove legacy key after successful migration
          await prefs.remove(_legacyKey);
          debugPrint(
            'Successfully migrated ${legacyItems.length} legacy assignments to Drift SQLite',
          );
        } catch (e) {
          debugPrint('AssignmentNotifier migration error: $e');
        }
      }
    } catch (error, stack) {
      AppErrors.log('Load legacy assignments', error, stack);
    }

    if (!mounted) return;
    // 2. Load from SQLite and listen to changes
    await _subscription?.cancel();
    if (!mounted) return;
    _subscription = _dao.watchAll().listen(
      (dbItems) {
        if (!mounted) return;
        final items = dbItems.map((dbItem) {
          return AssignmentItem(
            id: dbItem.id,
            title: dbItem.title,
            subjectTitle: dbItem.subjectTitle,
            dueDate: dbItem.dueDate,
            type: AssignmentType.values.firstWhere(
              (t) => t.name == dbItem.type,
              orElse: () => AssignmentType.assignment,
            ),
            isCompleted: dbItem.isCompleted,
          );
        }).toList();

        hasLoaded = true;
        loadError = null;
        state = items;
        unawaited(
          _widgetService.syncDeadlinesWidget(items, use24h: _use24h).catchError(
            (Object error) {
              debugPrint('Deadline widget synchronization failed: $error');
            },
          ),
        );
      },
      onError: (Object error, StackTrace stack) {
        if (!mounted) return;
        hasLoaded = false;
        loadError = 'Could not load tasks. Pull down to retry.';
        state = List.of(state);
        AppErrors.log('Load assignments', error, stack);
        AppErrors.messengerKey.currentState?.showSnackBar(
          const SnackBar(
            content: Text('Could not load tasks. Refresh to try again.'),
          ),
        );
      },
    );
  }

  Future<void> addAssignment(AssignmentItem item) async {
    await _dao.insertAssignment(
      AssignmentsCompanion(
        id: drift.Value(item.id.isEmpty ? const Uuid().v4() : item.id),
        title: drift.Value(item.title),
        subjectTitle: drift.Value(item.subjectTitle),
        dueDate: drift.Value(item.dueDate),
        type: drift.Value(item.type.name),
        isCompleted: drift.Value(item.isCompleted),
        createdAt: drift.Value(DateTime.now()),
        updatedAt: drift.Value(DateTime.now()),
      ),
    );
  }

  Future<void> toggleComplete(String id) async {
    if (!hasLoaded)
      throw const AppFailure('Tasks are still loading. Try again.');
    final matches = state.where((i) => i.id == id);
    if (matches.isEmpty)
      throw const AppFailure(
        'This task no longer exists. Refresh the task list.',
      );
    final current = matches.first;
    await _dao.toggleCompleted(id, !current.isCompleted);
  }

  Future<void> deleteAssignment(String id) async {
    await _dao.deleteAssignment(id);
  }

  /// Restores a previously deleted assignment (Undo action).
  Future<void> restoreAssignment(AssignmentItem item) async {
    await addAssignment(item);
  }
}
