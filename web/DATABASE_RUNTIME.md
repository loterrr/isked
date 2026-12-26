# Browser database runtime

The shared database conditionally imports native SQLite for mobile/desktop and Drift WebAssembly for browsers. Browser data is stored separately from the native isked.sqlite file.

Bundled official assets match pubspec.lock at the time of this change:

- Drift 2.28.2: https://github.com/simolus3/drift/releases/download/drift-2.28.2/drift_worker.js
- sqlite3 2.9.4: https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-2.9.4/sqlite3.wasm

When upgrading Drift or sqlite3, update the corresponding browser runtime assets. Serve sqlite3.wasm as application/wasm. Browser development through Flutter serves this MIME type automatically. COOP/COEP headers can improve the storage backend; Drift also supports fallback browser storage without them. Memory-only storage is rejected to avoid silently losing schedules on reload.

Native device reminders and home widgets are disabled on browser startup. Their native platform channels are not web notification APIs. Mobile OCR scanning still requires Android/iOS.

This change was not tested or built, per user instruction.
