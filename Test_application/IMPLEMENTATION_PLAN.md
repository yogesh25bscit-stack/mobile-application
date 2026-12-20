# Legal Awareness — Implementation Plan

## Goal
Build **Legal Awareness** (Breachly domain), a beginner-friendly, offline-first Flutter mobile application that helps people understand data breach legal concepts (definitions, rights, responsibilities, and response guidance), complete a structured data breach response checklist assessment, identify missing or incomplete actions, view clear assessment results, and save and track prioritized follow-up checklists.

> *Disclaimer:* All legal content inside the app is educational awareness material, not formal legal advice.

## Screens & Navigation
Bottom navigation (`NavigationBar`, 4 tabs):
1. **Home** — Readiness snapshot, quick-start actions, 5-step breach response overview, daily tip, and theme toggle.
2. **Learn** — Searchable awareness library with tabs for *Definitions*, *Rights*, *Responsibilities*, and *Response Guidance*.
3. **Checklist** — Interactive 16-item data breach response assessment grouped across 5 phases (`Detect`, `Contain`, `Assess`, `Notify`, `Recover`) with `Complete` / `Partial` / `Missing` ratings.
4. **Saved** — Saved prioritized follow-up checklists with completion progress, timestamps, and delete controls.

Secondary screens (pushed via navigation):
- **Assessment Results** — Readiness score ring, status breakdown, phase readiness bars, prioritized missing/incomplete actions list, and **Save Prioritized Follow-Up Checklist** action.
- **Saved Checklist Detail** — Interactive tracker for a saved follow-up checklist (`All` / `Pending` / `Done` filters, checkboxes, expandable action steps, and per-item notes saved offline).

## Data Model & Offline-First Persistence
- `LegalConcept` — Awareness entries (`id`, `category`, `title`, `summary`, `details`, `example`, `whyItMatters`).
- `ChecklistItem` — Assessment template item (`id`, `phase`, `title`, `description`, `rationale`, `priority`, `dueWindow`, `actionSteps`).
- `SavedChecklist` & `SavedFollowUpItem` — Snapshot of missing/partial actions sorted by priority (`Critical` → `High` → `Medium`) with completion state and optional personal notes.
- **Persistence:** `shared_preferences` storing JSON-encoded assessment progress, saved follow-up checklists, and selected `ThemeMode` (light / dark / system). Works 100% offline with no login or backend required.

## Theme & `lib/` Structure
- **Theme:** Material 3 light & dark themes built from a trustworthy deep teal/slate seed color (`#0F4C5C`) with clear semantic colors for priorities (`Critical`, `High`, `Medium`) and statuses (`Complete`, `Partial`, `Missing`).
- **Folder layout under `Source-Code/lib/`:**
  - `main.dart` — App entry point, persistence bootstrap, `ThemeMode` wiring
  - `theme/app_theme.dart` — Material 3 light/dark themes and semantic color helpers
  - `models/` — `legal_concept.dart`, `checklist_item.dart`, `saved_checklist.dart`
  - `data/` — `legal_content.dart`, `checklist_data.dart`
  - `services/storage_service.dart` — Offline JSON persistence via `shared_preferences`
  - `state/app_controller.dart` — `ChangeNotifier` state, scoring, prioritization, CRUD
  - `widgets/` — `status_badge.dart`, `readiness_gauge.dart`, `legal_disclaimer_banner.dart`, `surface_card.dart`
  - `screens/` — `home_shell.dart`, `dashboard_screen.dart`, `learn_screen.dart`, `checklist_screen.dart`, `results_screen.dart`, `saved_checklists_screen.dart`, `saved_detail_screen.dart`

## Verification Status
- **Environment check:** Flutter SDK and Dart SDK are currently **not installed / not on `PATH`** on this machine.
- Once Flutter is installed:
  1. Run `flutter create . --project-name legal_awareness --org com.breachly --platforms=android,web` inside `Test_application/Source-Code/` (do not overwrite existing `lib/`, `pubspec.yaml`, or `README.md`).
  2. Run `flutter pub get`, `flutter analyze`, and `flutter test`.
  3. Preview with `flutter run -d chrome --web-port=8080` and capture real screenshots to `Test_application/assets/screenshots/`.
