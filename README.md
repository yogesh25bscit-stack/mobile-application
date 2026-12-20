# Legal Awareness (Breachly)

**Legal Awareness** is a beginner-friendly, offline-first Flutter application built for the **Breachly** domain. It helps individuals and teams understand data breach concepts, follow a structured 7-step response guide, complete a readiness checklist assessment, identify missing actions with explainable priorities, and save or export PDF follow-up plans.

> **Educational Notice:** All content, completion percentages, and priority levels in this app are for general data breach awareness only. They are not formal legal advice or a legal compliance determination. Consult qualified legal counsel for jurisdiction-specific reporting obligations.

---

## Key Features

- **Home Dashboard:** Welcome overview, quick **Start / Continue Assessment** button, shortcuts to **Learn** and the **7-Step Response Guide**, live readiness summary, and recently saved follow-up plans.
- **Learn Hub (7 Categories):** Searchable, plain-English cards covering *Understanding Breaches*, *Types of Breaches*, *Legal Definitions*, *Individual Rights*, *Responsibilities*, *Protection Practices*, and *What to Do*, with examples and *Jurisdiction-specific* callouts.
- **Data Breach Response Guide (7 Steps):** Interactive step-by-step timeline (*Identify → Contain → Assess → Preserve Evidence → Determine Notifications → Recover → Prevent*).
- **Checklist Assessment (14 Questions, 7 Categories):** One-question-at-a-time guided flow with **Completed**, **Not Completed**, and **Not Applicable** options, contextual guidance, and a pre-submission **Review Assessment** screen.
- **Results & Explainable Priorities:** Circular completion indicator (excluding *Not Applicable* items), category-wise progress bars, and prioritized missing actions (**High**, **Medium**, **Low**) with reasons and suggested next steps.
- **Saved Plans & PDF Reports:** Save assessments offline (`shared_preferences`), track follow-up tasks with personal notes, resume earlier assessments, and export multi-page **PDF Reports** (`Download PDF`).
- **Light & Dark Theme:** Switch between System, Light, and Dark modes from the top bar.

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
