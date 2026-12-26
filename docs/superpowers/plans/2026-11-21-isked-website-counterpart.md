# iSked Website Counterpart Implementation Plan

> **For agentic workers:** Follow `superpowers:executing-plans` or `superpowers:subagent-driven-development` task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a full-featured, 100% offline React + Vite + TypeScript website counterpart of the iSked Flutter app in `website/`, visually faithful to iSked's Playful Neo-Brutalist and Memphis design system, adapted for desktop and mobile browsers, and byte-compatible with mobile `.isked` AES-256 encrypted backups.

**Architecture:** Standalone client-side PWA in `website/` leaving the existing Flutter codebase and `web/` folder untouched. IndexedDB (`dexie` + `dexie-react-hooks`) mirrors Drift schema v5 plus a `shiftPatterns` store for rotating N-day schedules; native Web Crypto API handles `.isked` v1–v6 PBKDF2 + AES-256-CBC + HMAC-SHA256 backups; pure TypeScript domain engines mirror Dart calculations (`ScheduleEngine`, `GpaCalculator`, `ScheduleParser`, `ShiftPatternEngine`); lazy-loaded `tesseract.js` Web Worker runs offline OCR; direct HTML5 Canvas 2D renders high-DPI weekly and multi-month shift schedule PNG posters.

**Tech Stack:** React 19, TypeScript 5, Vite 6, React Router (`BrowserRouter`), Tailwind CSS v4 (`@tailwindcss/vite`), `@fontsource/fredoka`, `@fontsource/plus-jakarta-sans`, `lucide-react`, `dexie`, `dexie-react-hooks`, `tesseract.js` (lazy chunk), `vite-plugin-pwa`, Vitest, `@testing-library/react`, `jsdom`, `fake-indexeddb`.

---

## Global Constraints

1. **Zero modification to Flutter files:** Do not modify `lib/`, `web/`, `android/`, `ios/`, `pubspec.yaml`, or `test/`. Copy static icons only (`web/favicon.png`, `web/icons/*`).
2. **Design token fidelity:** Use exact tokens from `lib/core/theme/app_colors.dart`, `app_typography.dart`, and `app_shadows.dart`:
   - Light surfaces: `#FAF6EE` (warm cream), `#FFFDF9` (card surface), `#1E293B` (outline/shadow/text), `#64748B` (muted).
   - Dark surfaces: `#131F33` (deep navy), `#1B2A42` (card surface), `#FAF6EE` (text/light outline), `#94A3B8` (muted).
   - Accents and event palette: `#FF5A36` (Coral), `#FFC800` (Yellow), `#00C9A7` (Teal), `#F46090` (Pink), `#5C88DA` (Blue), `#A855F7` (Purple), `#E05252` (Red).
   - Fonts: `Fredoka` (headings/badges/logo/tabs) and `Plus Jakarta Sans` (body/controls), bundled via `@fontsource/*` for offline use.
3. **Modern Web Platform Standards:**
   - **Dark Mode:** `<meta name="color-scheme" content="light dark">` + synchronous inline FOUC script reading `localStorage`, `:root` `color-scheme: light dark` with `:has(> head > meta[name="color-scheme"][content="dark|light"])`, `light-dark()` tokens, tri-state Settings selector (`System (Currently light/dark)`, `Light`, `Dark`), cross-tab `storage` sync.
   - **Modals:** Native `<dialog>` via `.showModal()`, no redundant `role="dialog"` or `aria-modal`, no `body { overflow: hidden }`, CSS `dialog:modal { overscroll-behavior: contain }` and `dialog::backdrop { overflow: hidden; overscroll-behavior: contain }`, `autofocus` on safe Cancel buttons in destructive dialogs, `cancel` handler for dirty forms, pointer-rect click-outside fallback when `closedBy` is unsupported.
   - **Accessibility:** Semantic landmarks (`<header>`, `<nav aria-label="Primary">`, `<main>`, `<aside>`), skip link to `<h1 id="main-content" tabindex="-1">`, per-route `document.title`, `:focus-visible` outline, min `44x44px` coarse-pointer targets, `<figure>`/`<figcaption>` and semantic `<table>` fallback for GPA Progression Chart, centralized polite/assertive live announcer.
   - **Forms:** HTML5 constraints + `:user-invalid` error styling + visible error text + dynamic `aria-describedby` linked only while invalid + hints placed above inputs.
4. **Minimal dependencies:** Zero external crypto libraries (`crypto.subtle`), zero chart libraries (custom SVG), zero DOM-screenshot libraries (Canvas 2D poster renderers).
5. **Local deployment only:** Standard `BrowserRouter` URLs with `pnpm dev`, `pnpm build`, and `pnpm preview`.

## Review Focus (High-Risk Edge Cases Pinned by Tests)

1. Cross-platform `.isked` backup crypto parity (PBKDF2 10,000 iters + AES-256-CBC + HMAC-SHA256 over `salt || iv || ciphertextBytes`, constant-time verification, v1–v6 schema support, 64 MB limit, atomic restore + rollback).
2. Attendance uniqueness and legacy duplicate consolidation (`attendanceLogDuplicates`).
3. GPA scale-change guard when grades exist, raw unrounded `requiredGrade` feasibility checks, and chronological term sorting.
4. Study timer wall-clock recovery across reload/midnight, paused time exclusion, interrupted breaks never logging study minutes, idempotent session insert, and active-timer lock during backup restore.
5. Rotating shift pattern DST-safe UTC day arithmetic (Sep 13, 2026 to Feb 25, 2027), overnight carry-over shift detection (`22:00-06:00` at `02:00`), and isolated single-day overrides.

---

## Task Checklist

- [ ] **Task 1:** Scaffold `website/`, PWA config, design tokens, theme & toast contexts, Neo-Brutalist UI primitives, responsive `AppShell`, and unit tests (`ThemeContext.test.tsx`, `NeoModal.test.tsx`).
- [ ] **Task 2:** Implement pure TypeScript domain engines (`models.ts`, `colorUtils.ts`, `timeUtils.ts`, `scheduleValidation.ts`, `scheduleEngine.ts`, `gpaCalculator.ts`, `shiftPatternEngine.ts`) and unit tests.
- [ ] **Task 3:** Implement Dexie IndexedDB layer (`db.ts`), repositories (`repositories.ts`), `operationalSettings.ts`, `sampleSchedule.ts`, and repository tests.
- [ ] **Task 4:** Implement Web Crypto `.isked` v1–v6 backup/restore service (`backupRestoreService.ts`) and parity/rollback tests.
- [ ] **Task 5:** Port 4-strategy spatial schedule parser, CSV/text importer, and lazy `tesseract.js` OCR worker (`services/extraction/*`) with parser unit tests.
- [ ] **Task 6:** Build Dashboard (`/`) with live countdown, active rotating shift banner, conflict banner, today's timeline, assignments/deadlines, quick-start empty state, and component tests.
- [ ] **Task 7:** Build Weekly/Daily Schedule (`/schedule`), Manage Schedules (`/schedules/manage`, `/schedules/:id`), Event Form & Detail (`/event/*`), Attendance components, and 2x Canvas 2D weekly PNG poster (`schedulePosterCanvas.ts`) with tests.
- [ ] **Task 8:** Build Rotating Shift Pattern Builder (`/schedule/patterns`), multi-month calendar sheet, clickable per-day overrides, and 2x Canvas 2D multi-month PNG poster (`shiftPosterCanvas.ts`) with tests.
- [ ] **Task 9:** Build Scan/Import (`/import`) and Zoomable Side-by-Side Review (`/import/review`) with interactive cropper, 1x–4x zoom/pan comparison, inline validation, and tests.
- [ ] **Task 10:** Build Tools Hub (`/tools`), Grades & What-If Honors Planner + SVG Chart (`/grades`), and Study Timer + Zen Focus (`/study-timer`, `/study-timer/focus`) with Web Audio chime and recovery tests.
- [ ] **Task 11:** Build Settings (`/settings`), in-tab Browser Reminders (`browserReminderService.ts`), Export/Restore `.isked` dialogs, and run full verification (`pnpm test`, `pnpm typecheck`, `pnpm build`, live browser inspection at desktop and mobile viewports in light and dark modes).
