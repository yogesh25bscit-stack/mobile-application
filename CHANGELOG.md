# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [v2.0.0] - 2026-12-21

Restructured the **Legal Awareness (Breachly)** app around the central **Case** workflow, local **UserProfile**, and unified **History** (all offline, no backend):

- **Phase 1 (`1f7255a`)**: Added `UserProfile`, `BreachCase`, `CaseAction`, `HistoryEvent`, `AppStrings` localization map, versioned storage (`v2`) with safe `v1 -> v2` migration, 3-step skippable onboarding + profile setup, and new 4-tab navigation (*Home / My Cases / Learn / Me*).
- **Phase 2 (`7ed528c`)**: Added `CaseActionGenerator` tailored by incident type, exposed data, and *"I don't know"* guidance, plus the 3-step `NewCaseScreen` wizard and generator unit tests.
- **Phase 3 (`76e9e9c`)**: Added `CasesScreen` (All / Open / Resolved filters, FAB), `CaseDetailScreen` (status, progress, editable exposed data, notes, evidence notes, timeline, resolve), and extended `PdfReportService` with single-case & all-data PDF export.
- **Phase 4 (`203c41a`)**: Rebuilt `DashboardScreen` around *"What do you need today?"* (3 big action cards, open cases, pending actions, daily tip, streak/badges, readiness gauge) and upgraded `MeScreen` with editable profile, `CustomPaint` readiness score trend chart, unified history timeline, text scaling, reminders toggle, export-all PDF, and clear data confirmation.
- **Phase 5 (`e58b189`)**: Enhanced `LearnScreen` with *"In simple words"* summaries, tappable **Glossary** chips, *"What to do if data is leaked"* mini-guides, and **India-specific** badges (*DPDP Act 2023* & *CERT-In 2022 Directions*); upgraded `ResultsScreen` with *"What does X% mean?"* bands and *"Create a follow-up case from missing actions"*.
- **Phase 6**: Added `kIsWeb`-safe `NotificationService`, storage migration & onboarding tests, and updated `README.md` & `CHANGELOG.md`.

---

## [e45b44c] - 2026-12-20 22:43:42 IST

- **Progression**: `36485e5` --> `f2800bd` --> `e45b44c`
- **Old Commit Hash**: `36485e5`
- **New Commit Hash**: `e45b44c`
- **Timestamp (IST)**: `2026-12-20 22:43:42 IST`
- **Commit Message**: `docs(readme): add beginner-friendly setup, usage, and run guide`

### Progression Summary
Rewrote the root `README.md` as a complete, beginner-friendly onboarding guide for anyone cloning the repository.
Documented prerequisites, `git clone` and `flutter pub get` setup, running in Chrome (`--release`) or on Android, `flutter analyze` / `flutter test`, and APK build commands.
Added practical troubleshooting tips for Windows `PATH`, Chrome debug websocket (`AppConnectionException`), Android SDK `cmdline-tools`, and IPv4 Gradle downloads.
Recorded `apk/app-release.apk` and `assets/screenshots/01-dashboard.png` already present in the index alongside `README.md`.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-20__20-45-48.log` (69 bytes) remains the latest log on disk (Windows Default Lock Screen timestamp `20:45:48`).
No newer keylogger session was active while updating `README.md`, which was requested and executed directly in chat.
Earlier session logs (`2026-12-20__18-44-31.log` and `2026-12-20__19-01-21.log`) remain preserved in `setup/keylogger/Windows/logs/`.

---

## [36485e5] - 2026-12-20 22:38:21 IST

- **Progression**: `9714cc5` --> `89123da` --> `36485e5`
- **Old Commit Hash**: `9714cc5`
- **New Commit Hash**: `36485e5`
- **Timestamp (IST)**: `2026-12-20 22:38:21 IST`
- **Commit Message**: `feat(app): move project to repo root and complete Legal Awareness optimization`

### Progression Summary
Moved the entire project (`Source-Code/`, `apk/`, `assets/`, `setup/`, `opencode.json`, `IMPLEMENTATION_PLAN.md`, `PROMPT.md`, `README.md`, `.gitignore`, `CHANGELOG.md`) from `Test_application/` to the repository root (`mobile apllication/`).
Added the custom `AppLogo` shield emblem, expanded `LearnScreen` into 7 categories with jurisdiction-specific badges, and built the dedicated 7-step `ResponseGuideScreen` timeline.
Upgraded the checklist assessment to 7 categories (`Completed`, `Not Completed`, `Not Applicable`), added `AssessmentReviewScreen`, explainable `High`/`Medium`/`Low` missing-action priorities, and `PdfReportService` PDF export (`pdf` + `printing`).
Verified `flutter analyze` (0 issues), `flutter test` (3/3 passed), and Chrome release run (`assets/screenshots/02-optimized-dashboard.png`, 87,236 bytes).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-20__20-45-48.log` (69 bytes) is the newest log and contains only the Windows Default Lock Screen timestamp (`20:45:48`).
No newer keylogger session was active during the optimization, Chrome launch, and root-folder migration steps, which were driven via the assistant.
Previous session logs (`2026-12-20__18-44-31.log` and `2026-12-20__19-01-21.log`) remain preserved in `setup/keylogger/Windows/logs/`.

---

## [9714cc5] - 2026-12-20 21:29:51 IST

- **Progression**: `3290372` --> `a9fe46e` --> `9714cc5`
- **Old Commit Hash**: `3290372`
- **New Commit Hash**: `9714cc5`
- **Timestamp (IST)**: `2026-12-20 21:29:51 IST`
- **Commit Message**: `feat(ui): apply legal-tech design system and redesign home dashboard`

### Progression Summary
Added Android and Web platform runners (`android/`, `web/`, `.metadata`, `pubspec.lock`) and fixed `analysis_options.yaml` (`package:flutter_lints/flutter.yaml`).
Established a modern legal-tech design system in `app_theme.dart` (Deep Navy, Royal Blue, Off-White, White cards, Soft Green/Amber/Red, light/dark themes, and typography scale).
Refined reusable components (`SurfaceCard`, `PillBadge`, `ReadinessGauge`, `LegalDisclaimerBanner`) and added `SectionHeader` and `PhaseProgressList`, applying them across all 7 screens.
Redesigned `DashboardScreen` with welcome hero, prominent Start Assessment CTA, Learn/Response Guide cards, dynamic readiness summary, and recent saved follow-up plans (`flutter analyze`: 0 issues; `flutter test`: 3/3 passed; screenshot not captured).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-20__20-45-48.log` (69 bytes) is the newest log and records only the Windows Lock Screen timestamp (`20:45:48`).
The preceding log, `2026-12-20__19-01-21.log` (3.6 KB), captures Firefox research on the Legal Awareness problem statement and VS Code activity on `IMPLEMENTATION_PLAN.md`.
App design-system refactoring, dashboard redesign, and verification (`flutter analyze`, `flutter test`) were executed via the assistant, followed by user approval (`yes`).

---

## [3290372] - 2026-12-20 19:01:11 IST

- **Progression**: `79da3d7` --> `3290372`
- **Old Commit Hash**: `79da3d7`
- **New Commit Hash**: `3290372`
- **Timestamp (IST)**: `2026-12-20 19:01:11 IST`
- **Commit Message**: `feat(app): build Legal Awareness Flutter app and offline checklist tracker`

### Progression Summary
Added `IMPLEMENTATION_PLAN.md`, `pubspec.yaml`, `analysis_options.yaml`, and the complete `Legal Awareness` Flutter source tree (24 new files, 4,387 insertions) inside `Test_application/Source-Code/`.
Implemented Material 3 light/dark themes, 4-tab bottom navigation (`Home`, `Learn`, `Checklist`, `Saved`), searchable legal content (10 definitions, 6 rights, 6 responsibilities, 5 response steps), and a 16-item breach response checklist assessment.
Added assessment results scoring, prioritized missing/incomplete action lists, offline `shared_preferences` persistence for saved follow-up plans and notes, plus unit and widget tests in `test/widget_test.dart`.
Screenshot status: screenshot not captured (Flutter SDK and Dart SDK are not installed on this machine, so `flutter run -d chrome --web-port=8080`, `flutter analyze`, and `flutter test` could not be run yet).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-20__18-44-31.log` (1.7 KB, actively written by the running keylogger) covers this session.
It starts at `18:44:31` in Firefox preparing the Legal Awareness problem statement and application outcome list.
It then records switching through PowerShell and VS Code (`mobile apllication`) to verify OpenCode (`opencode`, `opencode --version`).
It ends at `18:57:12` reviewing `IMPLEMENTATION_PLAN.md` in VS Code and typing `yes` to approve this commit checkpoint; app source files were generated by the assistant.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
