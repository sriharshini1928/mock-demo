# Implementation Plan — RainWater Calculator

## Goal
Build **RainWater Calculator**, a complete offline-first Flutter mobile application for homeowners, students, and sustainability planners to estimate annual and monthly rainwater harvesting potential, size storage tanks, calculate water-bill savings, save and compare calculations locally, and follow actionable harvesting and maintenance guidance.

## Outcome
Opening the app delivers a polished Material 3 experience (light + dark themes, responsive layout, bottom navigation) with real persisted data via `shared_preferences`, zero-error `flutter analyze`, passing unit/widget tests, a clean 40-commit progression history in `CHANGELOG.md`, and a compiled release APK inside `apk/`.

## Screens & Bottom Navigation
1. **Home (`DashboardScreen`)** — Live KPI summary (total saved potential, average annual yield, tank capacity, checklist progress), hero CTA, quick-start presets (Urban Flat, Suburban Home, Farmhouse), and recent saved calculations.
2. **Calculate (`CalculatorScreen`)** — Interactive rainwater calculator supporting metric (`m²`, `mm`, `L`) and imperial (`ft²`, `in`, `gal`) units, roof area & material runoff coefficient selector, climate/rainfall presets, tank sizing & household daily demand inputs, first-flush loss toggle, live results card, water-bill savings estimate, monthly harvest bar chart, and Save/Update action.
3. **History (`HistoryScreen`)** — Searchable, filterable, sortable list of saved calculations with detail bottom sheet, reload-into-calculator editing, side-by-side comparison mode for any 2 entries, and delete with undo.
4. **Guide (`GuideScreen`)** — Structured harvesting guide featuring seasonal tips, filtration & system components, interactive setup/maintenance checklist (persisted locally), and expandable FAQs.
5. **Settings (`SettingsScreen`, pushed route)** — Theme mode selector (System / Light / Dark), default unit system, water tariff rate, currency symbol, and clear/reset local data confirmation.

Bottom navigation bar items: **Home**, **Calculate**, **History**, **Guide**.

## Data Model & Local Persistence
- **Models (`lib/models/`)**:
  - `RainwaterCalculation` — inputs, computed annual/monthly yield, recommended tank size, cost savings, notes, tags, timestamps, JSON serialization.
  - `MonthlyHarvest` — month index/label, rainfall mm, harvestable liters.
  - `ChecklistItem` — id, category, title, description, completed state.
  - `AppSettings` — themeMode, unitSystem, waterTariffPerKl, currencySymbol.
  - `GuideArticle` & `FaqItem` — offline educational content models.
- **Storage (`lib/services/storage_service.dart`)**: Offline-first persistence backed by `shared_preferences` (JSON-encoded lists & preferences, resilient to corrupted/empty data).

## Theme & File Structure (`Source-Code/lib/`)
Material 3 teal/water seed (`#177B86`) with full light and dark color schemes, rounded cards, clear typography, and high-contrast accessible controls.

```text
Source-Code/lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants.dart
│   └── roof_materials.dart
├── models/
│   ├── app_settings.dart
│   ├── checklist_item.dart
│   ├── guide_content.dart
│   └── rainwater_calculation.dart
├── providers/
│   └── rainwater_controller.dart
├── routes/
│   └── app_routes.dart
├── screens/
│   ├── calculator_screen.dart
│   ├── dashboard_screen.dart
│   ├── guide_screen.dart
│   ├── history_screen.dart
│   └── settings_screen.dart
├── services/
│   ├── guide_repository.dart
│   └── storage_service.dart
├── theme/
│   └── app_theme.dart
├── utils/
│   ├── formatters.dart
│   ├── rainwater_formulas.dart
│   └── unit_converter.dart
└── widgets/
    ├── calculation_card.dart
    ├── empty_state_view.dart
    ├── metric_card.dart
    └── monthly_bar_chart.dart
```

## 40-Commit Progression Plan
Using the repository's two-commit progression workflow (change commit + `docs(changelog): record progression for <hash>`), starting from existing commit `a95a8d8` (commit #1):

| Checkpoint | Commits | Deliverable |
|---|---|---|
| C1 | 2–3 | Implementation plan, prompt log, clean `setup/AGENTS.md` |
| C2 | 4–5 | Core constants, roof materials, and rainfall presets |
| C3 | 6–7 | Domain models with JSON serialization |
| C4 | 8–9 | Formula engine, unit converter, and formatters |
| C5 | 10–11 | Offline `shared_preferences` storage service |
| C6 | 12–13 | Guide content repository, FAQs, and maintenance checklist |
| C7 | 14–15 | Reactive `RainwaterController` (`ChangeNotifier`) |
| C8 | 16–17 | Refined Material 3 light/dark `AppTheme` |
| C9 | 18–19 | Reusable metric cards, monthly bar chart, and empty states |
| C10 | 20–21 | Live Dashboard screen with KPIs and quick presets |
| C11 | 22–23 | Calculator form with validation, roof chips, and unit toggle |
| C12 | 24–25 | Calculator results card, tank sizing, savings, and chart |
| C13 | 26–27 | History screen with search, filter chips, and sorting |
| C14 | 28–29 | History detail sheet, compare mode, reload, and undo delete |
| C15 | 30–31 | Guide screen with tabs, interactive checklist, and FAQs |
| C16 | 32–33 | Settings screen for theme, units, tariff, and reset |
| C17 | 34–35 | App shell wiring, routes, and persistent state loading |
| C18 | 36–37 | Unit tests for formulas, converters, models, and storage |
| C19 | 38–39 | Widget tests for dashboard, calculator, history, guide, settings |
| Final | 40 | README, prompt log, and v1.0.0 release summary |

## Verification
- `flutter analyze` → 0 errors / 0 warnings at milestone completion.
- `flutter test` → all unit and widget tests passing.
- `flutter build apk --release` → copied to `apk/rainwater_calculator-1.0.0.apk`.

## Risks & Notes
- `python` is not installed on this machine, so `CHANGELOG.md` entries are updated directly in the exact repository format without modifying keylogger logs.
- All Flutter files remain inside `Source-Code/`; the compiled APK is placed in `apk/` and left untracked to avoid committing large binaries.
- Keylogger log contents are never read or exposed.
