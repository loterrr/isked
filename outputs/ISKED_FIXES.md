# iSked scanning and notification fixes

Date: 5 October 2026. This implements the priority remediation from [the baseline audit](ISKED_AUDIT.md). It does not claim that every application finding has been repaired or that mobile delivery accuracy has been measured.

## Result

Scanned schedules no longer silently default missing weekdays or times. Import requires a real subject, recognized weekday, valid time bounds, and a positive same-day interval. Ambiguous meridiem must be confirmed through both time pickers. Schedule and entries save in one database transaction.

Class reminders use the device IANA timezone and the displayed reminder lead (default 15 minutes). One application-lifetime reactive listener observes loaded schedule data, reminder preferences, and assignments. Scheduling is awaited and serialized per service. Persistent SQLite ID reservations and native pending-alarm reconciliation remove obsolete class and deadline alarms after changes and restarts. Turning class reminders off preserves deadline, digest, and timer alerts.

## Baseline finding status

| Finding | Status | Implemented behavior |
|---|---|---|
| N1 local timezone | Implemented; native validation pending | Android/iOS channels return device timezone; cached zone supports background actions; unknown zones fail explicitly instead of silently scheduling in UTC. Resume refreshes timezone. |
| N2 reactive sync | Fixed and integration-tested | App watches nativeSyncProvider. Loaded database changes and preferences trigger scheduling without manual refresh. |
| N3 settings mismatch | Fixed | SharedPreferences reminder enable/lead settings govern scheduling; supported leads 5/10/15/30/60. Cancellation is selective. |
| N4 restart cleanup / ID collisions | Fixed under tested conditions | SQLite persistent unique IDs replace hashes and memory-only ownership; reconciliation checks native pending alarms. Restart/delete and 300 distinct classes tested. Separate-engine SQLite lock contention remains untested. |
| N5 completed/deleted deadlines | Fixed | Due and advance alarms are reconciled; moving a deadline inside the advance window removes the prior advance alarm. |
| N6 background actions | Implemented and mocked-platform tested | Background Flutter/plugin setup, idempotent attendance, real 10-minute snooze, iOS callback registration, and cold-launch routing. Attendance uses device-local calendar dates; actions more than one day from a class occurrence are rejected. Native action dispatch still needs device testing. |
| N7 midnight lead | Fixed | Calculate next class occurrence before subtracting lead; calendar arithmetic also handles past advance times. |
| N8 digest | Fixed | Seven weekday alarms use each day's class count and react to schedule changes. |
| N9 refresh | Fixed | Await refreshed entries and scheduling before showing success. |
| N10 stale live card | Partially fixed | Android timeout expires the card at class end; resume updates state. iOS expiry was not implemented or tested. |
| S1 missing weekday | Fixed | Unknown day stays unknown. Dotted a.m./p.m. cannot supply a false Monday. Adjacent unrelated rows do not provide a day. |
| S2 evening ranges | Fixed | Trailing PM applies to evening start; crossing-noon cases covered. |
| S3 malformed intervals | Fixed at reviewed boundaries | Extraction flags malformed bounds/order; import blocks them; scheduler skips invalid persisted entries. Database schema itself still accepts unrestricted time strings. |
| S4 24-hour times | Fixed | Zero-padded times keep their hour; ambiguous unmarked 12-hour times require confirmation. Typographic separators work for military ranges. |
| S5 row metadata | Fixed for regression fixtures | New subject boundaries reset room/instructor; weekday continuation rows retain the current subject. Other complex layouts remain unmeasured. |
| S6 multiple weekdays | Fixed | TThS preserves Saturday; Mon/Thu preserves both days. |
| S7 axis grids | Partial support added | Subject-code cells are recovered from axis positions, including mixed explicit/axis grids. End times are left unknown for manual confirmation; merged-cell duration and freeform subject-only cells remain unsupported. |
| S8 model/accuracy claims | Partially fixed | Results identify the actual OCR/parser. Scanner settings show the built-in scanner only and explain downloaded models are not connected. Fabricated delay/token-rate/confidence benchmark replaced with a real text-parser fixture timing; no accuracy claim. Ineffective preset chips were removed. Download manager internals remain unused by scanning. |
| S9 atomic import | Fixed | Required fields validated and saved transactionally; no invented 08:00–09:00 defaults. |
| A1 mute promise | Fixed | UI/logging now describes transition vibration; device sound settings stay unchanged. |
| A2 attendance deletion | Implemented; manual validation pending | DAO transactions remove linked attendance and detach retained study records; full schedule deletion also detaches imports, assignments, and grades. |
| A3 GPA chronology | Implemented; manual validation pending | Common semester/season labels are sorted by academic year/term before computing running GPA; unrecognized labels fall back to earliest record date. |
| A4 backup settings | Implemented; manual validation pending | Schema 5 includes operational preferences and tour completion; older backups retain destination settings that were not exported. Settings failure rolls back the database transaction and attempts settings compensation. |
| P2 release signing | Configured; credentials required | Optional android/key.properties supplies release signing; debug signing is no longer reused for release. |
| A5 timer mode reset | Fixed | Mode/custom-duration changes also cancel the ongoing timer card. |
| P1 iOS configuration | Implemented; unbuilt | Camera/photo privacy descriptions, deployment target 15.5, background notification plugin registration, and timezone channel. Windows cannot validate an iOS build. |

## Validation

- Before the final app-wide edits, **72 tests passed**. Later backup/deletion/GPA changes were not fully retested; automated checks were stopped at the user's request.
- Final local-time attendance adjustment: **13 notification tests passed** afterward.
- Static analysis was clean before final app-wide edits. A later missing-braces lint was corrected directly; final validation is left to manual testing.
- Android debug APK: **Initial native build passed**. The final rebuild was stopped at the user's request; later edits await manual validation.
- Source-review follow-up checked scanning/import and notification/native changes. It found two further parser cases, both now covered by passing tests.

The notification suite uses a mocked Android method channel and real in-memory Drift databases. It verifies requested alarm timestamps, IDs, payloads, cancellation, settings behavior, background action business logic, and reactive database updates. It does not measure OS dispatch timing, real background-isolate lifetime, permissions, reboot, battery restrictions, or physical OCR recognition quality. The new tests use future timestamps because the notification plugin independently rejects dates before the host's actual clock.

Parser review scores are heuristic completeness/validation scores, not calibrated accuracy percentages. No labeled image dataset was available. Overnight intervals are intentionally blocked rather than guessed.

## Remaining work

The auto-mute promise now correctly describes transition vibration. Entry/schedule deletion cleans attendance transactionally and detaches retained records. GPA progression sorts common labeled terms chronologically, falling back to earliest recorded date. Backup schema 5 restores reminder, digest, vibration, GPA scale, and tour settings, with compensation for settings write failure. Release signing reads android/key.properties when configured and no longer uses debug keys; absent release credentials produce an unsigned release. These final app-wide changes await manual validation. Native iOS pending-alarm limits, exact-alarm permission denial/fallback, killed-app actions, timezone changes while the app remains closed, and competing SQLite connection reservations require device/operational validation. Android inexact fallback explicitly warns in notification wording that delivery may be delayed; it is not an exact-time guarantee.

Run device acceptance checks before release: import/edit/delete/restart and compare native pending alarms; record intended versus actual timestamps at every supported lead; test permission denial, reboot, app termination, midnight boundaries, and timezone changes. Measure scan field exact match and missed/extra events using labeled representative photos.

## Artifacts and change scope

[The baseline audit](ISKED_AUDIT.md) and [architecture graph](ISKED_GRAPH.html) remain historical pre-fix evidence. The graph has not been regenerated after edits. Scratch baseline reproductions in work/ intentionally demonstrate the old defects and are excluded from standard analysis; maintained regressions live in test/.

Dart formatting also normalized existing files across lib/ and test/; automatic brace lint fixes affected several unrelated UI files. These are style-only changes. No Git metadata was available to produce a reliable change diff or commit. Production behavioral changes are concentrated in extraction/review, notification scheduling/actions, reactive callers, timer cleanup, and native configuration.

Final validation was stopped on request so the user can test manually. No final build or fully passing final suite is claimed.

## Follow-up code fixes

- Alarm ID reservation now uses one atomic INSERT/SELECT instead of a read-then-write transaction, with SQLite busy timeout for competing engines.
- Startup no longer reconciles deadline alarms against an unloaded assignment list. Superseded sync jobs stop before publishing subsequent stale work.
- Deadline widget failures are caught instead of becoming unhandled asynchronous errors.
- Root widget subscriptions are cancelled on disposal; deferred callbacks check that the app is still mounted.
- Ambiguous scan times now produce an explicit correction warning, and duplicated/revalidated rows retain review requirements.

These follow-up edits were made without running tests or builds, as requested.

### Further cleanup

- Full-schedule delete screens now call the transactional DAO directly instead of deleting children beforehand.
- Grid-derived start estimates retain the inference flag until both time pickers are confirmed.
- Inactive schedules reject stale notification actions.
- Timer scheduling, countdown-card updates, and cancellation are serialized. Timer alerts reuse the exact/inexact scheduling fallback; countdown cards expire natively, and extending a timer updates the card's end time.
- Live-class cards refresh immediately when the event changes and stop stale callbacks after provider disposal. Home-widget errors no longer report a false reminder-permission failure.

No automated verification was run for these edits; manual validation remains with the user.

## Browser SQLite compilation fix

The pasted JS-interop compilation errors came from importing drift/native.dart into the shared database. The database now conditionally chooses native SQLite or browser WebAssembly. Official Drift 2.28.2 and sqlite3 2.9.4 browser runtime files are bundled in web/. Native database file location is preserved. Browser startup skips unsupported notification/home-widget channels. Memory-only browser storage is rejected to prevent silent data loss. No tests or app builds were run for this change.


## Scanner format and OCR improvements (2026-10-05)

The supplied decorative weekday timetable contains 14 named classes and two
unnamed occupied time blocks. This count comes from reading the supplied image,
not from running the revised mobile scanner.

- OCR combines the original image with a grayscale/contrast pass and separate
  recognition of aligned weekday columns. Crop coordinates map back to the
  original image; refinement failures preserve successful earlier readings.
- Image selection retains up to 3072 pixels and maximum JPEG quality.
- Shared geometry splits merged OCR rows at large word gaps, uses header centers
  and relative spacing, and collapses overlapping duplicate readings.
- Matrix extraction associates each nearby text line with one time range rather
  than taking the previous class's title. Wrapped subject names remain together;
  subject numerals are preserved and ordinary subject names are not treated as
  instructor names. Unnamed time blocks remain incomplete review entries.
- Missing interior weekday headers leave the day unresolved rather than assigning
  the neighboring weekday. Detected matrix layouts take precedence over row
  reconstruction; unrelated strategies cannot overwrite their subjects.
- Freeform lists recognize day headings and subjects after time ranges. Shared
  time parsing accepts spaced colons, Unicode minus signs and the word "to".
- Times lacking AM/PM and axis-based durations still require confirmation before
  import. No promise of perfect OCR or all possible document formats is made.

Only source inspection and Dart formatting were performed. No tests, analyzer,
app builds, or device OCR runs were performed, per the user's manual-testing request.


## Subject labels and source colors

- The scanner now samples dominant colored backgrounds from the original image,
  retaining source colors separately from the application's subject colors.
- Repeated labels match after case, punctuation, known abbreviation, and trailing
  Roman-numeral normalization. Conservative spelling similarity can reconcile
  OCR variants; the original label is displayed in review and confidence remains
  reduced until the user edits the label.
- Matching background colors support close spelling matches only when that
  color does not also identify unrelated subjects. Weekday column palettes,
  such as the supplied image's colors, cannot merge classes by color alone.
- Different subject numbers, course codes, and lab/lecture/tutorial labels remain
  separate. Missing subject names are not inferred from a neighboring color.
- Matched subjects retain consistent application colors across separate sessions.
  Source colors are preserved when they reliably identify a subject; otherwise
  the review screen assigns its existing subject palette.

Source inspection and formatting only; device testing remains with the user.


## Error handling pass (2026-10-06)

Added a shared error boundary for user actions, safe messages, diagnostic stack
logging, and explicitly observed background futures. Flutter and uncaught async
errors are recorded; this does not claim recovery from fatal native crashes.

- Startup preference failure shows a retry screen. Preference writes check the
  storage result before publishing state; failed loading and disposed notifiers
  no longer produce unhandled initialization errors.
- Task and grade forms await persistence, prevent duplicate submissions, retain
  inputs after failures, and close only after successful saves. Task migration is
  transactional and duplicate-safe; task stream errors and stale IDs are handled.
- Attendance, schedule mutations, delete/undo callbacks, grading-scale changes,
  and model actions now observe asynchronous failures. Grade and focus-history
  rows remain in place when storage rejects their deletion. Schedule create and
  rename dialogs remain open on failures.
- Invalid route extras and missing edit records have clear fallback/retry pages.
  Grade, schedule, task, and timer-history loading failures are visible. Dashboard
  retry invalidates its source stream and does not clear deadline alarms against
  an unloaded task list.
- Crop/scanner image and codec resources are released. A failed crop no longer
  silently scans the uncropped source. OCR refinement and per-layout parser
  failures retain successful results and explain partial extraction. Empty scan
  results show recovery actions rather than an empty import.
- Backup archive fields and encoding lengths are checked before decryption.
  Export/share failures remain visible; backup dialogs guard late completion and
  selection callbacks after disposal. Exported image resources are released and
  cancelling a schedule share is not reported as a generation failure.
- Timer notification failures reach their callers and visible background error
  handling. Failed session writes keep the timer paused for another save; retry
  uses the same log ID to avoid duplicate sessions. Completed session metadata is
  captured before audio awaits. Deferred notification initialization can retry.
- Widget/background subscriptions and database closure are observed. Failed live
  widget/notification refreshes retain retry eligibility. Optional haptic and
  widget-cache failures are logged rather than becoming unhandled futures.

Validation was limited to source inspection and Dart formatting. No tests,
analyzer, app builds, or device runs were performed, as requested by the user.
Remaining platform/device behavior must be validated manually.
# UI/UX improvements — 2026-10-06

- Scan review now groups entries by weekday/start time, marks invalid fields, inferred AM/PM, label matches, and per-class overlaps. Fuzzy matches require Accept match or Keep separate before importing. Separate labels retain independent colors. Inferred times can be confirmed directly after reading the displayed AM/PM values.
- Scan/review wording is shorter; removed numeric confidence badges and misleading SLM/model-management claims from the scanning flow. Scan notes remain expandable. Processing scrolls on small screens and has an explicit exit.
- Settings show actual notification permission and Android exact-alarm status with Allow/Recheck actions and refresh after returning from system settings. Permissions ready describes permission state, not guaranteed delivery. Scheduling failures remain visible.
- Settings show saving progress and block repeated writes. Scan review blocks changes while saving, retains stable entry identity during reorder, and leaves forms available after failure. Shared NeoButtons ignore taps during loading and small buttons have 44px touch targets.
- Tools and attendance distinguish loading/failure from empty data, with retry controls. Reduced shared card padding/radius and screen padding; simplified tool cards and removed repeated tip copy. Review actions use a compact menu; time buttons wrap and the save button respects the bottom safe area.
- Validation: edited source inspected and Dart-formatted. No analyzer, tests, builds, or device checks were run, per the user's manual-testing instruction. Device permission prompts, responsive rendering, and scanning/alarm delivery still require manual verification.

## Widget fixes — 2026-10-06

- Reviewed Android next-class, weekly-calendar and deadline providers, their XML layouts, Dart widget publishing, launch routing and the in-app widget components. Used the existing historical graph for file relationships and inspected current source for behavior.
- HomeWidgetPreferences is now authoritative; explicit empty strings/zero/false no longer revive older caches. Serialized single-key, versioned JSON snapshots keep schedule data, time format, lead time and deadline data internally consistent. Write/refresh failures propagate, and one failed widget refresh does not block other providers.
- Native widgets validate day/time intervals. The next-class widget opens its actual class, uses clearer countdown text, and shows a load/error state rather than fabricated live data. Weekly cards advance to live/upcoming classes, include counts for hidden entries, retain subject color accents, and include a weekend summary. Deadlines compute local dates and overdue labels from epoch timestamps, including midnight/timezone changes.
- Weekly-only and deadline-only installations now participate in refresh scheduling. Reboot, package replacement and clock/timezone changes refresh all providers. Refreshes use class/due/midnight boundaries and stop when the last widget is removed. Removed the alarm-clock fallback and minute-by-minute sleeping-device wakeups; Android may defer widget redraws while asleep or without exact-alarm permission. Notification alarms retain their separate scheduling.
- Widget failures are independent of notification errors, retry on native resync, and expose a Retry message in Settings. Widget sync no longer calls unsupported platforms; this project has no iOS WidgetKit extension.
- In-app weekday selector now covers Monday–Sunday with accessible day targets and narrow-screen scrolling; Sunday no longer silently selects Monday. Next-class cards support future-day classes, readable dark-mode text and wrapping content; deadline summaries include due times and overdue labels. Native headers reserve logo space and weekly content uses remaining layout height.
- Validation: current source reviewed and Dart files formatted. No analyzer, tests, builds or device checks run per user instruction. Launcher sizing, Kotlin compilation, click behavior, redraw timing and restored widget state remain manually unverified.

- Widget resizing now triggers immediate redraw. Narrow next-class widgets hide secondary countdown/logo content; short deadline widgets show one task and an accurate remaining-task count. Deadline due labels share available row width rather than overflowing the type badge.

## App-flow simplification — 2026-10-06

User choices from grill-me rounds: prioritize scanning and schedule management; retain all five tabs; direct camera/gallery/manual actions; open the imported schedule after saving; retain three welcome pages; activate the new import and pause older schedules; scan the full image by default with optional cropping.

- The Scan tab now directly launches camera or gallery. Optional Crop before scanning is off by default. Removed duplicate import choices, the unused image-preview branch, and the continuously animated decorative viewfinder. Picker requests have a busy latch and native-platform availability messaging.
- Removed 800ms of artificial waits from scan processing. Optional crop remains in the history; processing is replaced by review, so Back does not rerun OCR. Cancel/recovery returns to Scan consistently.
- Import review includes an editable schedule name. Pausing previous active schedules, creating the new schedule, and writing its classes happen in one database transaction; failures roll back all changes. Saved imports open a nested Schedule-detail route, preserving the five tabs and a proper Back path to the weekly schedule. Existing paused data remains available.
- Five tabs use StatefulShellRoute.indexedStack and a compact standard NavigationBar, retaining visited-tab state with built-in accessibility. Three welcome pages remain, with shorter factual copy and guarded asynchronous completion.
- Manual entry keeps core fields visible and places optional instructor/category/color/notes under More details. When multiple schedules are active, a selector exposes the destination instead of silently selecting the first. Existing custom/imported colors are preserved until the user selects another color.
- System Back and editing are blocked during class save/import/crop operations. Direct-link save/delete actions fall back to Schedule when there is no page to pop. Paused/Activate terminology is consistent in schedule management.
- Validation: current source reviewed, installed go_router API signatures inspected, and edited Dart files formatted. No analyzer, tests, builds, or device checks run, per the user's manual-testing instruction. Scan history, tab-state preservation, activation/reminder reconciliation, and permission behavior need manual verification. Notification permission policy was retained with the three-page onboarding choice.

## Compact scan review — 2026-10-06

User confirmed compact class summaries, small subject-color dots with colors in the editor, and one inline editor at a time.

- Full wrapping class names, readable day and AM/PM times, optional location, and visible validation/overlap warnings replace repeated weekday/time controls in every row. Removed subject strip and redundant Recheck action; shortened app bar and Save schedule action.
- Schedule name, summary, scan notes, day headings, and classes share one scroll area. Editor fields stack vertically; weekday/category/color choices wrap. Expanded editor is revealed after adding, duplicating, or attempting to save an invalid entry.
- Expanded class tracked by event identity, preserving selection through day/time sorting and delete/Undo. Editor subtree is keyed by event to avoid carrying room/instructor field state between classes. Undo cannot mutate entries during saving.
- Label match decisions, explicit AM/PM confirmation, color synchronization and separate-label colors, duplicate metadata, delete Undo, save guards, activation transaction, and saved-schedule navigation retained.
- Validation: source review and Dart formatting only. No tests, analyzer, builds, or device verification, following the user’s manual-testing preference.

## Export schedule UI — 2026-10-06

User confirmed keeping only the existing Cream design and fit-first preview with pinch zoom and full-screen viewing.

- Removed Midnight/Memphis theme definitions and selector. Compact Export schedule header and wrapping Save PNG/Share actions leave more preview space.
- Preview fits the entire poster initially, supports zoom/pan, and offers Fit reset plus full-screen view using the same poster layout. Transformations sit outside RepaintBoundary, so PNG capture is independent of zoom and pan. Fixed poster typography uses explicit text scaling; readers can zoom.
- Weekend classes now appear in a seven-column poster when present; weekday-only schedules retain five columns. The single active schedule's actual title replaces My Schedule when available. Thursday abbreviation corrected; removed unverified website footer.
- PNG generation waits for a completed frame, disposes native images, and bounds image allocation. Sharing includes a tablet anchor. Save uses file_picker's native destination chooser with PNG bytes instead of direct Android Downloads writes; cancellation is silent and errors surface in the modal. Save/export lock closing and repeated actions while busy.
- Validation: source reviewed and Dart formatted; installed file_picker 11.0.3 API inspected. No tests, analyzer, builds, or device checks, following the user's manual-testing preference. Fit/zoom/full-screen and native save/share need manual verification.

## Capture, adjustment and Student Tools — 2026-10-06

User confirmed always opening image adjustment after capture/selection, with the full image selected, and a dedicated live camera screen.

- Added a full-screen root-navigator camera with live preview, framing guide, flash toggle, capture, permission/retry messaging, and audio disabled. Initialization, flash/capture and disposal are serialized, with lifecycle revision guards against stale operations. camera 0.12.0+2 is compatible with Dart 3.11.3; 0.12.1 requires Dart 3.12. Dependency resolution completed using command-local desktop feature overrides to avoid Windows symlink requirements; global Flutter settings unchanged.
- Scan selection now always opens Adjust image. Removed the pre-selection Crop switch. Default, Rotate and Reset preserve all image edges; simplified to crop handles/Rotate/Reset/Scan, removing misleading aspect presets and enhancement that did not match preview. Crop handles have 44px targets with viewport clearance. Large crops scale proportionally instead of truncating their output.
- Installed go_router 14.8.1 replacement behavior confirmed: pushReplacement creates a new completer and leaves the original push future unresolved. Scan and Crop no longer await downstream route lifetime, fixing retained disabled/spinner states after exiting Review. Processing cancellation guards late progress/results, preventing unexpected navigation after Cancel or Back.
- Removed Scan notes from Review; per-entry validation, overlap, label-match and AM/PM issues remain visible.
- Student Tools fixes: completed timers restart with a fresh duration and log ID; running/paused sessions cannot silently change mode/subject. Nullable subject links can be cleared. Custom duration consistently validates 1–180 with inline feedback. Save progress/failure state prevents reset/resume races and preserves retry; early save cancels ongoing notifications. Automatic completion logs independently of alarm failure, exposes save failure/retry, and guards duplicate dialogs. Focus controls cannot alter completed/pending-save sessions; exit navigation has Tools fallback. Timer action layout is compact and wraps secondary controls.
- Grade entry rejects non-finite grades/units and grades outside the chosen scale. Targets initialize for the selected grading scale; target/status labels wrap. Tools summaries use GWA/GPA according to scale and retain fractional units.
- Validation: read-only source reviews and Dart formatting; dependencies resolved. No tests, analyzer, builds, or device checks, as requested. Camera permissions/lifecycle/flash, gallery cancellation, crop/scan Back, timer save retry and grading-scale behavior require manual verification.

## Main-tab title typography — 2026-10-06

Added shared AppTypography.tabTitle (Fredoka, 24 logical pixels, weight 700) and applied it to Home's primary date heading, Schedule, Scan, Student Tools, and Settings. This replaces Schedule's default body-font heading and removes per-tab size differences. Source usages checked and Dart formatted; no tests, analyzer, or build run.

## Launcher icon background — 2026-10-06

Changed Android adaptive launcher background from warm cream to transparent, retaining the calendar artwork. Added transparent vector launcher resources for pre-adaptive Android versions so bundled legacy PNG backgrounds are not used. Splash backgrounds and in-app logo unchanged. XML resources parsed; no APK build/device check run. Launcher-specific masking/backdrops may still vary.
