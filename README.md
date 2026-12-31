# RainWater Calculator

> **Platform:** Android (Flutter 3.50.3 / Dart 3.14.3)  
> **Package ID:** `com.example.rainwater_calculator`  
> **Latest Build:** `v1.0.0` — `apk/rainwater_calculator-1.0.0-debug.apk` (155.75 MB, untracked local build)  
> **Repository:** `https://github.com/sriharshini1928/mock-demo.git`  
> **Status:** Complete (40 commits)

---

## Description

**RainWater Calculator** is an offline-first Flutter mobile application that helps homeowners, students, and sustainability planners estimate rooftop rainwater harvesting potential, size storage tanks, and project annual water-bill savings. Users can switch seamlessly between Metric (`m²`, `mm`, `L`) and Imperial (`ft²`, `in`, `gal`) units, pick roof materials with standard runoff coefficients, apply regional climate presets, inspect a 12-month harvest bar chart, save and edit plans locally, compare any two plans side-by-side, and track system readiness through an interactive maintenance checklist. Everything runs locally on-device using `shared_preferences` with a clean Material 3 light and dark theme.

---

## Key Features

- **Home Dashboard:** Live KPI cards (total saved yield, average yield per plan, estimated savings, checklist readiness), horizontal quick-start presets (`Urban Flat`, `Suburban Home`, `Farmhouse`), and recent saved calculations.
- **Interactive Calculator:** Live unit conversion toggle, validated numeric inputs, roof material and rainfall climate preset chips, dry-season reserve slider, optional 5% first-flush deduction, demand-coverage progress bar, tank size recommendation, and 12-month harvest bar chart.
- **Saved History & Comparison:** Search by name or notes, filter by roof material, sort (newest / highest yield / highest savings), view full detail sheet, reload into calculator for editing, delete with Undo, and compare any 2 saved plans side-by-side.
- **Water Guide:** Three-tab educational section with structured harvesting tips, persisted interactive maintenance checklist, and expandable FAQs.
- **Settings:** System/Light/Dark theme switcher, default unit system, water tariff and currency symbol defaults, first-flush default toggle, and confirmed local data reset.

---

## Technology Used

| Category | Technology |
|---|---|
| Framework & Language | Flutter `3.50.3`, Dart `3.14.3` |
| UI & Design | Material 3 (`material_ui` package, light + dark themes) |
| State Management | `ChangeNotifier` (`RainwaterController`) |
| Local Persistence | `shared_preferences` (offline-first JSON storage) |
| Quality & Checks | `flutter analyze`, `flutter_test` |
| Version Control | Git & GitHub (40-commit progression workflow) |

---

## Project Structure

All Flutter application code lives inside `Source-Code/`:

```text
.
├── Source-Code/            # Flutter app (lib/, android/, web/, test/, pubspec.yaml)
├── apk/                    # Local compiled APK output (untracked binary)
├── assets/                 # App screenshots & assets
├── .agents/                # Commit progression changelog builder skill
├── setup/                  # Setup docs & workflow configuration
├── IMPLEMENTATION_PLAN.md  # Architecture & 40-commit plan
├── PROMPTS.md              # Logged user prompts & actions
├── CHANGELOG.md            # Two-commit progression history
└── README.md               # Project overview & verification report
```

---

## Verification & Build Status

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | **PASS** — `No issues found! (ran in 2.0s)` |
| Unit & Widget Tests | `flutter test` | **BLOCKED** — Windows Smart App Control blocked `flutter_tester.exe` |
| Release APK | `flutter build apk --release` | **BLOCKED** — Windows Smart App Control blocked `gen_snapshot.EXE` |
| Debug APK | `flutter build apk --debug` | **PASS** — `apk/rainwater_calculator-1.0.0-debug.apk` (`155.75 MB`, `163,310,578` bytes) |

> To run `flutter test` and `flutter build apk --release` on Windows, allow or exclude `C:\src\flutter` in Windows Security Smart App Control / Application Control settings.

---

## Getting Started

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter build apk --debug      # works even when gen_snapshot is blocked
flutter build apk --release    # requires Smart App Control exclusion
```

---

## Changelog

Full commit-by-commit progression history (40 commits total on `main`) is tracked in [CHANGELOG.md](CHANGELOG.md).
