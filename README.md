# Legal Awareness (Breachly)

**Legal Awareness** is a beginner-friendly, offline-first Flutter application built for the **Breachly** domain. It helps individuals and teams understand data breach concepts, follow a structured 7-step response guide, complete a readiness checklist assessment, identify missing actions with explainable priorities, and save or export PDF follow-up plans.

> **Educational Notice:** All content, completion percentages, and priority levels in this app are for general data breach awareness only. They are not formal legal advice or a legal compliance determination. Consult qualified legal counsel for jurisdiction-specific reporting obligations.

---

## Key Features (v2.0 — Case-Centered Flow)

- **First-Launch Onboarding & Profile:** 3 short skippable screens (*Learn → Check → Fix*) followed by optional local profile setup (name, user type, region defaulting to India, and language structure ready for Tamil & Hindi).
- **Home ("What do you need today?"):** Three clear starting paths — **I think I've been breached**, **Check my readiness**, and **I want to learn** — plus open cases with progress, top pending actions, daily awareness tip, streak/badges, and readiness gauge.
- **Guided Case Tracker (My Cases):**
  - Start a case in under 2 minutes: *What happened?* → *What data may be exposed?* (with **"I don't know"** helper) → *Personalized action plan* tailored from the 7 response steps.
  - Track status (*Open → In progress → Resolved*), check off actions with plain-language *"I don't understand this"* explanations, add notes & evidence notes, view the timestamped timeline, update exposed data later, and **export a Case Summary PDF**.
- **Learn Hub (7 Categories + Glossary + India Badges):** Searchable cards with **"In simple words"** summaries, tappable **Glossary** terms, **"What to do if data is leaked"** mini-guides, and **India-specific** badges (*DPDP Act 2023* and *CERT-In 2022 Directions — 6-hour incident reporting*).
- **Readiness Check & Results (14 Questions, 7 Categories):** Completed / Not Completed / Not Applicable assessment, **"What does X% mean?"** bands, **"Create a follow-up case from missing actions"**, and PDF export.
- **Me Tab:** Editable profile card, streaks & badges, **readiness score trend chart** (2+ checks), **unified history timeline** (cases + assessments), theme switcher, text size scaling (*Small / Normal / Large*), reminders toggle, **export all data as PDF**, and **clear data** with confirmation.

## Screenshots

Screenshots are stored under `assets/screenshots/`:
- `01-dashboard.png` — Home dashboard
- `02-optimized-dashboard.png` — Optimized layout preview
- *(Add updated screenshots for Onboarding, New Case wizard, Case Detail tracker, Learn Glossary, and Me tab.)*

---

## Prerequisites

Before setting up the project, install:

1. **Git** — https://git-scm.com/downloads
2. **Flutter SDK** (3.x / Dart 3.3+) — https://docs.flutter.dev/get-started/install
3. **One target platform:**
   - **Google Chrome** (fastest way to preview on Web), or
   - **Android Studio + Android SDK** (for Android emulator, USB device, or APK build).

Verify your setup in a terminal:

```powershell
git --version
flutter --version
flutter doctor
```

---

## Quick Setup (After Cloning)

1. **Clone the repository:**

   ```powershell
   git clone https://github.com/yogesh25bscit-stack/mobile-application.git
   cd mobile-application
   ```

2. **Open the Flutter project folder (`Source-Code`):**

   All `flutter` commands must run from inside `Source-Code/`:

   ```powershell
   cd Source-Code
   flutter pub get
   ```

---

## How to Run the Application

### Option A: Run in Google Chrome (Recommended for Quick Preview)

```powershell
cd Source-Code
flutter run -d chrome --web-port=8080 --release
```

*(If debug mode works on your machine without firewall/websocket issues, you can also omit `--release` for hot reload.)*

### Option B: Run on an Android Phone or Emulator

1. Enable **USB Debugging** on your Android phone (or start an Android Emulator in Android Studio).
2. Confirm your device appears:
   ```powershell
   flutter devices
   ```
3. Run the app:
   ```powershell
   cd Source-Code
   flutter run
   ```

---

## Running Checks & Tests

From inside `Source-Code/`:

```powershell
flutter analyze
flutter test
```

---

## Building an Android APK

From inside `Source-Code/`:

```powershell
flutter build apk --release
```

The generated APK is saved at:
`Source-Code/build/app/outputs/flutter-apk/app-release.apk`

---

## Troubleshooting

- **`flutter` is not recognized:** Add `<your-flutter-folder>\bin` (for example `C:\src\flutter\bin` or `C:\tools\flutter\bin`) to your system `PATH` and restart your terminal.
- **Chrome shows a blank page in debug mode (`AppConnectionException`):** Run with `--release`:
  ```powershell
  flutter run -d chrome --web-port=8080 --release
  ```
- **`Android sdkmanager not found` when running `flutter doctor --android-licenses`:** Open **Android Studio → Settings → Languages & Frameworks → Android SDK → SDK Tools**, install **Android SDK Command-line Tools (latest)**, and re-run `flutter doctor --android-licenses`.
- **Gradle download times out on Windows:** Force IPv4 for Java/Gradle before building:
  ```powershell
  $env:JAVA_TOOL_OPTIONS = "-Djava.net.preferIPv4Stack=true"
  flutter build apk --release
  ```

---

## Repository Structure

```text
├── Source-Code/          # Flutter project (lib/, test/, android/, web/, pubspec.yaml)
├── apk/                  # Place built release .apk / .aab artifacts here
├── assets/screenshots/   # Application screenshots
├── setup/                # Project automation, commit skill, and keylogger utilities
├── CHANGELOG.md          # Commit-by-commit progression history
├── IMPLEMENTATION_PLAN.md
└── README.md
```
