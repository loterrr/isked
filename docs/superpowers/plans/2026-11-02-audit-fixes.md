# Audit Fixes Implementation Plan

> **For agentic workers:** Use superpowers:executing-plans to implement this plan task by task with test-first verification.

**Goal:** Resolve all seven findings from the audit approved by the user.
**Architecture:** Keep Drift, Riverpod, and existing platform services. Persist active timers with the preloaded SharedPreferences instance; protect academic data at existing service boundaries.
**Tech Stack:** Flutter, Dart, Drift SQLite, Riverpod, SharedPreferences.
**Spec:** The seven numbered audit findings in this chat and the user's instruction to proceed.

## Global Constraints
- No new dependencies, credentials, live data inspection, pushes, or unrelated lint cleanup.
- No Git repository is present; worktree and commit operations are unavailable.
- Run only synthetic fixtures; preserve duplicate attendance records in a recovery table before consolidation.
- Proceed inline under existing implementation authorization; request a final independent review as required by executing-plans.

## Review Focus
- Migration from schema 4 with conflicting attendance rows preserves all original rows across canonical and recovery tables.
- Timer restart after its deadline saves once, including interrupted completion or failed database saves.
- Paused timers and stopwatches retain elapsed time across restart and resume.
- Backup restore rejects active, paused, or unsaved timers before any writes.
- Existing grades prevent scale reinterpretation, including immediately after notifier creation.

### Task 1: Attendance integrity
Files: lib/data/database/app_database.dart, lib/data/database/daos/attendance_dao.dart, test/attendance_dao_test.dart.
- [x] Write and run failing tests for concurrent toggles, database uniqueness, and schema-4 migration recovery.
- [x] Upgrade schema to 5, archive older logical duplicates, install a unique index, and transact toggles.
- [x] Run attendance and deletion tests; record results.

### Task 2: Grade scale and feasibility
Files: lib/providers/preferences_provider.dart, lib/domain/engine/gpa_calculator.dart, test/gpa_scale_test.dart, test/gpa_calculator_test.dart.
- [x] Write and run failing tests for rejected scale changes with grades, allowed empty/no-op changes, and raw limit comparisons.
- [x] Inject the database into GpaScaleNotifier and reject changes when grades exist; use rawRequired for feasibility.
- [x] Run focused GPA tests; record results.

### Task 3: Timer persistence and restore safety
Files: lib/providers/study_timer_provider.dart, lib/app.dart, lib/services/backup_restore_service.dart, test/study_timer_notifier_test.dart, test/backup_restore_service_test.dart.
Interfaces: StudyTimerNotifier receives preloaded SharedPreferences and optional clock; exposes synchronize() and canRestoreBackup.
- [x] Write and run failing notifier tests for restart, completion, pause/resume, save retry, and backup blocking.
- [x] Persist session identity and wall-clock anchors at transitions; restore on app launch and reconcile on resume; preserve idempotent session writes.
- [x] Reject restores while active or unsaved timer state exists; recheck immediately before replacing database contents.
- [x] Run focused tests and full suite; record results.

### Task 4: Remove dormant downloads
Files: lib/services/ai/local_model_manager.dart, lib/screens/settings/model_manager_screen.dart, test/local_model_manager_test.dart.
- [x] Replace download tests with a failing assertion that only the built-in scanner is offered and legacy selection resets safely.
- [x] Remove HTTP/download and inactive card actions; keep built-in scanner information and parser benchmark.
- [x] Run model tests, full tests, format checks and analyzer.

### Task 5: Review and record
- [x] Review implementation against all seven findings and regression cases; resolve material findings with tests.
- [x] Update docs/activity-log.md with decisions, verification, and remaining limits.
- [x] Report outcomes and unchecked device/release behavior.
