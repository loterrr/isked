# iSked application audit

This is the pre-fix baseline. See [ISKED_FIXES.md](ISKED_FIXES.md) for implementation status and current validation. Its graph is also a pre-fix snapshot.

Date: 5 October 2026, Asia/Manila. Overall: **FINDINGS**. Source review is complete for the represented application domains; native OCR quality and notification delivery accuracy remain unmeasured.

The highest-impact defects occur in the chain from scanned schedule to persisted class to scheduled notification. The parser silently invents or changes fields while reporting high confidence. Notifications then use the wrong timezone, fail to react to schedule edits, and retain obsolete alerts. Passing current tests does not establish scanning or delivery accuracy.

## Scope and method

Reviewed the Flutter/Riverpod application, Drift SQLite models and DAOs, four schedule extraction strategies, ML Kit wrapper, import/review screens, notification service and callers, schedule engine, assignments, attendance, grades, backup/restore, timer, settings, home widgets, Android manifest/build configuration, and iOS configuration. Reviewed source and existing tests; no production source was changed. No live services were probed, models downloaded, or device notifications sent.

Validation:

- `flutter test --no-pub`: **47 existing tests passed**. Widget tests log notification initialization failures because their platform plugin is not registered; their assertions do not verify notification delivery.
- `flutter analyze --no-pub`: **No issues found** after the audit harness warnings were corrected. Static analysis does not detect the behavioral defects below.
- `flutter test --no-pub work/notification_audit_test.dart`: **4 audit reproductions passed**, confirming the current defective behavior through actual NotificationService code and mocked Android method-channel calls. These are evidence tests, not assertions that the behavior is correct.
- Standalone Dart parser harness: reproduced missing weekdays, evening and military time errors, invalid minutes, missing days in multi-day tokens, title/room contamination, and an axis-only grid returning no entries. The copied extraction code differs only in package import paths; OCR data classes replace native recognition. See `work/scan_audit/README.md` and `results.txt`.
- Standalone GPA reproduction confirmed terms accumulate in subject order rather than chronological order.
- Graphify structural/document graph generated for source navigation. It is supplementary; findings were verified in source or runtime harnesses.

## Critical data flow

`camera/gallery image → native ML Kit OCR → ensemble parser → confidence/review flags → review editor → schedule/entry inserts → active-entry stream → notification synchronization → native alarm`

There are two distinct accuracy problems: extraction can produce the wrong event, and the scheduler can produce the wrong or stale alert for an otherwise correct event. Both must be fixed and measured separately.

## High-priority findings

### N1 — High: weekly reminders use UTC instead of device local time

Evidence: `lib/services/notification_service.dart:114` initializes timezone data but never sets the local location. `_nextInstanceOfDayAndTime` uses `tz.local` at line 418. The installed timezone 0.11.1 library explicitly resets its local location to UTC when initialized. A repository search found no `setLocalLocation` call.

Actual-service reproduction: an 08:00 Monday class with a 30-minute lead generates `timeZoneName: Etc/UTC` and `scheduledDateTime: 07:30`. In Manila, the notification fires at **15:30**, eight hours late. At-start reminders similarly turn 08:00 into 16:00. This applies to weekly wall-clock class reminders. Deadline conversion uses `TZDateTime.from(DateTime, tz.local)` and preserves the instant; the eight-hour claim does not apply indiscriminately to all notification types.

Recommendation: initialize the device's IANA timezone before scheduling and handle timezone changes. Verify local date, weekday, lead time, and DST transitions. Confidence: runtime-confirmed.

### N2 — High: intended reactive notification synchronization has no consumer

Evidence: `lib/providers/engine_providers.dart:102` declares `nativeSyncProvider`, but `rg nativeSyncProvider lib` finds only its declaration and its own log message. Riverpod providers run when read/listened to; this provider is never activated. Schedule creation, editing, activation, and deletion update the database without calling `syncNotifications`.

Startup synchronization at `lib/services/initialization_coordinator.dart:39–53` reads `allActiveEntriesProvider.valueOrNull` once, immediately, and skips work when loading or empty. Live-class UI updates do not schedule weekly reminders. The remaining explicit scheduling path is dashboard refresh.

Impact: newly imported/edited classes can have no reminder; old alarms can retain the old time or class after edits/deletion. Cold-start scheduling can be skipped while data loads.

Recommendation: activate an application-lifetime listener for loaded entries and preferences, await initial data, and reconcile alarms after every mutation. Confidence: source-confirmed; device manifestation not measured.

### N3 — High: notification settings do not control the scheduler

Evidence: Settings UI reads `classRemindersEnabledProvider` and `reminderLeadMinutesProvider` (`lib/screens/settings/settings_screen.dart:196–210`). These persist to SharedPreferences (`lib/providers/preferences_provider.dart:37–59,126–148`). `syncNotifications` instead reads Drift flags (`lib/services/notification_service.dart:286–303`). Defaults are **30 and 10 minutes**, while the UI initially displays **15 minutes** (`lib/data/database/app_database.dart:76–85`). There is no synchronization between these settings stores.

Turning class reminders off invokes `cancelAll()` at preferences line 58, which cancels deadline, timer, digest, and class alerts together. The weekly scheduler never checks the enabled toggle; a later explicit synchronization can schedule class alarms again while the UI remains off. Turning it on does not reschedule them. Changing lead minutes changes only the label/persisted UI setting.

Recommendation: use one persisted notification policy, observe it, and cancel only alarms belonging to the affected feature. Confidence: source-confirmed.

### N4 — High: class alarm cancellation registry is lost after process restart

Evidence: `_scheduledClassReminderIds` is an in-memory set (`lib/services/notification_service.dart:262`). `_cancelClassReminders` only cancels members of that set. Native recurring alarms survive process exits, but this set does not.

Actual-service reproduction: schedule a class, construct a fresh NotificationService, then synchronize an empty schedule. **No cancellation call occurs** for the previously scheduled class.

Impact: deleted/deactivated classes retain recurring alerts across sessions. Updating the same retained ID may replace an alarm, but removing an event cannot cancel its old alarm through the current registry.

Recommendation: persist feature-owned alarm IDs or reconcile against pending native requests and the desired schedule. Confidence: runtime-confirmed with mocked native storage boundary.

### N5 — High: completing or deleting assignments leaves pending alerts

Evidence: `lib/services/notification_service.dart:438–507` filters the desired pending assignments and schedules them; it never cancels deadlines that leave the list. The assignment notifier calls this method after both completion and deletion (`lib/providers/assignment_provider.dart:113–114,139–146`).

Actual-service reproduction: scheduling an assignment creates due-time and two-hour advance alarms. Synchronizing an empty list sends **zero cancellation calls**.

Impact: users receive reminders for work already completed or deleted. If a due date is changed to less than two hours away through another data path, an existing advance alarm is also not reconciled.

Recommendation: reconcile both deadline alarm IDs for every assignment removal/completion/update, including app restarts. Confidence: runtime-confirmed.

### N6 — High: background notification actions do nothing

Evidence: `notificationTapBackground` is empty (`lib/services/notification_service.dart:21–23`) and registered at line 153. Android actions use `showsUserInterface: false` (lines 343–355 and 73–79). The installed plugin documents that actions which do not show UI use the background-isolate callback. Attendance and snooze logic exists only in `_handleAction`, registered as the foreground callback.

Impact: Android “Mark Attended” and “Snooze 10m” background actions can dismiss the notification without recording attendance or scheduling a snooze. Deadline “View Deadline” also has no payload or handled navigation branch.

Recommendation: implement a background-safe action handler with independent database initialization and idempotent attendance upsert. Handle foreground/cold launch navigation separately. Confidence: source-confirmed against installed plugin behavior; no physical-device action test.

### S1 — High: missing weekday silently becomes a confident Monday class

Evidence: `spatial_row_assembler.dart:122`, `linear_stream_parser.dart:87`, and `schedule_parser.dart:470`, under `lib/services/extraction/`.

Reproduction: `CS 101 Algebra 9:00-10:00 AM` produces Monday, 09:00–10:00, confidence **0.90**, `needsReview=false`, and no warning. The confidence pass overwrites the review flag despite the inferred weekday. Review save also defaults a missing day to Monday (`lib/screens/import/review_screen.dart:128–130`).

Impact: an absent day becomes a real weekly class and alert.

Recommendation: preserve unknown weekday, retain field provenance and warnings, and require an explicit day before import. Confidence: runtime-confirmed.

### S2 — High: evening time ranges can start twelve hours early

Evidence: `lib/services/extraction/spatial_row_assembler.dart:395–402`. Suffix inference applies PM to the start only when its hour is below 7.

Reproduction: `CS 101 Algebra 7-9 PM Tuesday` produces **07:00–21:00**, confidence **0.90**, no review warning. Expected: 19:00–21:00.

Recommendation: propagate a trailing meridiem consistently to both endpoints and flag ambiguous noon/midnight transitions. Confidence: runtime-confirmed.

### S3 — High: invalid times pass extraction and import validation

Evidence: `spatial_row_assembler.dart:374–415`, `schedule_parser.dart:443–470`, and `lib/screens/import/review_screen.dart:103–141`. Database time fields are unrestricted text (`lib/data/database/app_database.dart:35–36`).

Reproduction: `CS 101 Algebra 09:99-10:99 Tuesday` returns **09:99–10:99**, confidence **0.90**, no review warning. Save does not validate hour/minute bounds or interval ordering. Review editing constructs a TimeOfDay directly from those values at line 818.

Impact: malformed schedules reach the engine and scheduler, normalize to unintended times, or fail during editing.

Recommendation: validate times at extraction, review save, and persistence boundaries; reject invalid intervals before creating a schedule. Confidence: parser runtime-confirmed; persistence path source-confirmed.

## Other confirmed findings

| ID | Severity | Evidence and consequence | Recommended action |
|---|---|---|---|
| N7 | Medium | `notification_service.dart:312–323,418–432`: Monday 00:10 minus 30 minutes schedules **Monday 23:40**, rather than Sunday 23:40. Actual-service reproduction confirms weekday is matched after negative-hour normalization. | Compute the next class occurrence first, then subtract lead duration. |
| N8 | Medium | `notification_service.dart:522–548`: daily digest captures today's class count once and repeats the same text every day. Enabling after 07:30 schedules tomorrow using today's count. Schedule changes never refresh it. | Schedule per-day summaries from that day's entries and refresh after changes. |
| N9 | Medium | `dashboard_screen.dart:54–66`: refresh invalidates the entries provider and immediately reads loading as `[]`; it can clear current class reminders/widgets while showing a success snackbar. | Await refreshed entry data and completed native sync before reporting success. |
| N10 | Medium | `engine_providers.dart:51–59` updates the ongoing live-class card from Dart UI ticks; `notification_service.dart:51–77` has no expiration timeout or native end callback. If the process stops mid-class, the displayed live card has no supplied end-of-class removal mechanism. | Give live cards a native expiry and refresh them from authoritative state on resume. |
| S4 | Medium | `spatial_row_assembler.dart:73–81,407–411`: `01:00-03:00 Tuesday` becomes **13:00–15:00** with 0.90 confidence. The 12-hour expression wins over the overlapping military match. | Recognize explicit 24-hour ranges; ask for meridiem when ambiguous. |
| S5 | Medium | `linear_stream_parser.dart:57,73` and `spatial_row_assembler.dart:90,106`: a coded Algebra row followed by a freeform Physics row gives both the Algebra title. Room state also leaks: English inherits preceding Algebra's RM 101 (`spatial_row_assembler.dart:68,130–142`; `linear_stream_parser.dart:36,95–108`). Reproduced. | Define subject/row boundaries and reset metadata when a new subject starts. |
| S6 | Medium | `schedule_parser.dart:373–374`: `TThS` yields Tuesday/Thursday and drops Saturday. `Mon/Thu` yields Monday only. Reproduced. | Tokenize multi-day formats explicitly and preserve all recognized days. |
| S7 | Medium | `matrix_grid_slicer.dart:127–130` requires a range inside the class cell. A normal grid with separate 08:00/09:00 axis labels and subject-only cells produces **zero events**. Reproduced synthetic OCR coordinates. | Infer intervals from time-axis positions and cell spans; flag uncertain boundaries. |
| S8 | Medium | `local_ai_scanner_service.dart:60,79–95`: selected downloaded GGUF never runs; extraction always uses the same OCR/parser and only the reported model name changes. Preset chips do not reach the scanner (`scan_screen.dart:21,376,460–489`). `local_model_manager.dart:456–470` benchmark uses a fixed delay and hard-coded token rates. | Remove unsupported accuracy/performance claims or implement and measure real inference/preset behavior. |
| S9 | Medium | `review_screen.dart:113,141`: schedule insertion and entry insertion are separate operations, with no enclosing transaction. Entry failure can leave an active empty schedule. Unknown times additionally default to 08:00–09:00 at lines 128–130. | Require valid complete fields and save the import in one transaction. |
| A1 | Medium | `auto_mute_service.dart:23–41` only calls haptic feedback and logs DND activation. Settings promises “Mute alerts when a class is live”; there is no native mute operation. | Implement platform support and permission/status reporting, or remove the promise. |
| A2 | Medium | `event_detail_screen.dart:441` deletes the entry without attendance cleanup. Another delete UI explicitly removes attendance. No cascade/foreign-key enabling hook is supplied. Aggregate attendance and backups can retain logs for deleted entries. | Centralize transactional deletion and define linked-data retention. |
| A3 | Medium | `grade_dao.dart:14` sorts subjects alphabetically; `gpa_calculator.dart:301` retains first-seen term order. Reproduction: Spring 2025 appears before Fall 2024 and gets the wrong cumulative historical value. | Store/order an explicit term chronology before cumulative calculations. |
| A4 | Medium | `backup_restore_service.dart:104,146` exports DB preferences but omits SharedPreferences reminder enable/lead, digest, auto-mute, and GPA scale. The exported tour flag is not restored. | Include and restore operational settings with a versioned schema. |
| A5 | Medium | `study_timer_provider.dart:177` and `setCustomMinutes` stop/reset the timer without cancelling the ongoing countdown notification, unlike pause/reset. | Use one stop path that cancels completion and ongoing alarms. |
| P1 | High for iOS support | `ios/Runner/Info.plist` has no camera/photo usage descriptions although `scan_screen.dart:275,299` invokes camera/gallery. Xcode deployment target is **13.0** (`project.pbxproj:353,479,530`); installed OCR 0.14.0 README requires **15.5.0**. | Complete iOS privacy/build configuration and validate a native build and scan on device. Runtime/build failure was not directly tested on this Windows host. |
| P2 | Info | `android/app/build.gradle:37` signs release builds with the debug configuration. No CI/release validation workflow was found. | Supply release signing and native smoke checks before distribution. |

Paths in the table are repository-relative. Notification paths are under `lib/services/`; extraction paths are under `lib/services/extraction/`; other abbreviated filenames are in their corresponding source directories.

## Additional risks and verification gaps

- Notification IDs use `hashCode % 50000`. Different logical alarms can collide and replace each other. No collision fixture was run; quantify and replace this mapping before claiming complete alarm coverage.
- Weekly scheduling calls at `notification_service.dart:299–303` are not awaited. Multiple independent synchronization callers have no serialization/revision guard, allowing overlapping cancellation/scheduling. The race was not exercised with controlled delayed native responses.
- Exact scheduling failures for deadlines, digest, and timer are logged and swallowed without a delivery-status UI. Class fallback uses inexact mode while retaining precise “Starts in N minutes” wording. Permission denial, reboot behavior, battery restrictions, and alarm eligibility require device testing.
- `initialize()` marks `_initialized=true` even after an exception (`notification_service.dart:156–158`), preventing a clean retry. Existing widget tests demonstrate swallowed initialization errors, but no mobile transient-initialization failure was induced.
- Foreground attendance action inserts instead of upserting the entry/date record. Schema has no unique entry/date constraint; repeated action processing can duplicate attendance. Actual notification-action repetition was not exercised.
- Parser “confidence” principally scores populated fields. It is not calibrated against OCR error, field validity, source provenance, or measured correctness. Several reproduced wrong outputs score 0.90. No empirical overall scan accuracy percentage can be reported.
- Native ML Kit image quality, skew/crop behavior, camera permissions, iOS pending-notification limits, real notification timestamps, notification cold launch, long-running timers, accessibility, and device-specific widget updates were not validated on a mobile device.

## Coverage

| Domain | Status | Evidence or limit |
|---|---|---|
| Architecture and feature behavior | Reviewed; findings | Source inventory, critical flow, schedule/timer/grade/assignment behavior. |
| Scanning/import | Reviewed; findings | All four extraction strategies and import screens; parser runtime fixtures. Native OCR quality unmeasured. |
| Notifications/background behavior | Reviewed; findings | Service, callers, settings, manifests, actual-service mocked platform tests. Device delivery unmeasured. |
| Data model/persistence | Reviewed; findings | Drift tables, DAOs, import transaction gap, deletion/attendance, backup settings. |
| Application security/privacy | Partial source review | Local storage and encrypted backup paths inspected; model downloads and platform config reviewed. No independent adversarial security audit or dependency advisory scan. |
| HTTP API/authentication | Not applicable to represented app | No app-owned server API or multi-user authentication layer found. Model HTTP downloads remain an external integration. |
| Functional tests | Reviewed; gaps | 47 existing tests pass; negative parser and notification lifecycle tests absent from existing suite. |
| UX/accessibility | Partial review; findings | Misleading settings/confidence/benchmark/success feedback confirmed. Device accessibility/responsiveness not assessed. |
| Performance | Partial source review | Model benchmark is simulated; no native profiling or battery/memory measurement. |
| Privacy/legal/trust | Partial review | Unsupported behavior claims found. Jurisdiction, store disclosures, and legal compliance not assessed. |
| Web SEO | Not applicable | Native Android/iOS Flutter app; no public website in scope. |
| Delivery/operations | Reviewed configuration; gaps | Android release debug signing, iOS configuration mismatch. Native builds/store approval/recovery not tested. |

## Fix order and acceptance evidence

1. **Prevent incorrect imports:** fix day/meridiem/time validity, retain uncertainty, reset row metadata, require explicit corrections, and use an import transaction. Regression tests must cover every reproduced case above.
2. **Make scheduling authoritative:** one notification settings store, an active reactive listener, device timezone initialization, date-based lead subtraction, persistent IDs, and reconciliation of removed/completed items. Serialize synchronization and expose failure state.
3. **Repair actions and summaries:** background attendance/snooze, cold-launch routing, per-day digest content, native card expiry, and timer cleanup.
4. **Validate on devices:** compare desired and native pending alarms after import/edit/delete/restart; record intended versus actual timestamps at every supported lead. Exercise permission denial, reboot, app termination, timezone changes, and battery restrictions. Test iOS separately.
5. **Measure accuracy honestly:** create labeled representative photos and screenshots, including blur/skew, evening classes, 24-hour schedules, merged cells, missing fields, and multiple languages actually supported. Report field exact match, missed/extra events, weekday expansion correctness, and confidence calibration. Measure notification correctness separately from delivery lateness and missed/duplicate counts.
6. **Address remaining app defects:** real auto-mute support or corrected messaging, consistent deletion, chronological GPA, full settings backup, real model behavior/benchmarks, and release configuration.

Product decisions needed before remediation: supported schedule layouts/languages/platforms; whether incomplete scans must be blocked or retained as unscheduled drafts; expected reminder policy and acceptable delivery lateness. Recommended default: never schedule an inferred missing day/time without user correction, and apply the displayed lead time consistently.

## Graph artifacts and limitations

`graphify-out/graph.json`, `graph.html`, and `GRAPH_REPORT.md` contain the supplementary architecture graph: **2,046 nodes, 3,116 edges, 109 communities**. Detection: 167 supported files, about 100,650 words, including 132 code files, 6 documents, and 29 branding images. Branding images were excluded from semantic extraction; 65 unclassified assets/config files are not represented in the graph. Three Gradle files produced structural parser errors and were reviewed directly. Source generation and unresolved symbols affect centrality and should not be treated as behavioral evidence.

Graph health warning: **28 dangling-endpoint edges, 1 missing-endpoint edge, 8 self-loops, and 1,595 same-endpoint edge collapses** in the undirected build. Raw extraction is retained to preserve evidence. Graph traversal is a navigation aid, not proof of complete call relationships. Installed Graphify is 0.9.71 while its skill is 0.9.75; no upgrade was performed. AST extraction uses no model tokens; semantic token usage is unavailable and must not be interpreted as zero.

Graph report hubs include SettingsScreen, AppDatabase, scheduleEntryDaoProvider, use24hProvider, and DashboardScreen. Cross-document connections link scanner/store claims to ML Kit and deadline claims to the notification plugin. A useful graph question is how ScheduleEntry connects persistence, schedule management, and UI; the actual audit traced that path into notification synchronization.

## Artifacts

- `work/notification_audit_test.dart`: runnable actual-service notification reproductions with a mocked Android plugin.
- `work/scan_audit/`: runnable standalone parser fixtures, copied extraction source, instructions, and observed results.
- `work/build_audit_graph.py`: graph assembly and diagnostics script.
- `graphify-out/`: source-navigation graph, extraction evidence, and integrity diagnostics.

Production `lib/` and existing `test/` files were not edited. This report is a baseline review; none of the defects is marked fixed.
