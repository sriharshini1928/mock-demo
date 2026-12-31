# Implementation Plan — Servixa

> **Draft Notice:** No Statement or Outcome paragraph for **Servixa** was provided in the prompt yet. The goal below is drafted for **Servixa** as an offline-first local services booking & job-tracking app. Please confirm or edit the Statement/Outcome before approving implementation.

## Goal (Restated from Draft Statement & Outcome)
- **Statement (Draft):** Servixa is an offline-first mobile app for customers and local service providers to browse home/field services, book appointments, track job status, record service notes/receipts, and manage bookings without requiring an active internet connection or login.
- **Outcome (Draft):** Opening the app reveals a polished Material 3 light/dark workspace with bottom navigation, seeded offline service catalog, end-to-end booking creation and status tracking, saved booking history with search/filters, verified with `flutter analyze`, tests, screenshots, and a compiled Android APK.

## Screens & Bottom Navigation Items
Bottom navigation bar (**4 tabs**):
1. **Home (`HomeScreen`)** — Greeting, quick-search bar, KPI summary (upcoming bookings, completed jobs, saved spend), service category shortcuts, and upcoming appointment cards.
2. **Services (`ServicesScreen`)** — Filterable catalog of local services (Plumbing, Electrical, Cleaning, AC/Appliance, Painting, Handyman), pricing guidance, and instant "Book service" flow into booking creation.
3. **Bookings (`BookingsScreen`)** — Segmented tabs for *Upcoming*, *Completed*, and *Cancelled*, with search, status filter chips, detail bottom sheet, reschedule/status update, and delete with undo.
4. **Profile (`ProfileScreen`)** — Saved addresses/contacts summary, checklist/reminders progress, theme mode switcher (System / Light / Dark), currency/defaults, and local data reset.

Additional pushed/modal screens:
- **Booking Form (`BookingFormScreen`)** — Create or edit a service booking (service type, provider name, date/time slot, address, estimated cost, priority, notes) with inline validation.
- **Booking Detail Sheet (`BookingDetailSheet`)** — Full summary, timeline status actions (Confirm → In Progress → Completed / Cancel), edit, and delete.

## Offline-First Data Models & Persistence
- **Models (`Source-Code/lib/models/`)**:
  - `ServiceItem` — id, category, title, basePrice, estimatedMinutes, description, iconKey.
  - `ServiceBooking` — id, serviceId, serviceTitle, providerName, scheduledAt, address, status (`pending`, `confirmed`, `inProgress`, `completed`, `cancelled`), estimatedCost, priority, notes, createdAt.
  - `ServiceAddress` — id, label, street, city, phone, isDefault.
  - `AppSettings` — themePreference (`system`, `light`, `dark`), currencySymbol, defaultCity, remindersEnabled.
- **Persistence (`Source-Code/lib/services/storage_service.dart`)**:
  - Offline-first JSON storage using `shared_preferences` (resilient fallback to defaults on missing/corrupt data).
  - Pre-seeded offline service catalog via `ServiceCatalogRepository` (no backend, no login required).

## Theme (Material 3 Light + Dark)
- Seed color: `#177B86` (or Servixa brand color upon confirmation) using `ColorScheme.fromSeed` for both `Brightness.light` and `Brightness.dark`.
- Consistent 16–20 px rounded cards, outlined form inputs, tonal status badges, high-contrast typography, and adaptive `NavigationBar`.

## `Source-Code/lib/` Folder Structure
```text
Source-Code/lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants.dart
│   └── service_catalog.dart
├── models/
│   ├── app_settings.dart
│   ├── service_address.dart
│   ├── service_booking.dart
│   └── service_item.dart
├── providers/
│   └── servixa_controller.dart
├── routes/
│   └── app_routes.dart
├── screens/
│   ├── booking_form_screen.dart
│   ├── bookings_screen.dart
│   ├── home_screen.dart
│   ├── profile_screen.dart
│   └── services_screen.dart
├── services/
│   └── storage_service.dart
├── theme/
│   └── app_theme.dart
├── utils/
│   ├── formatters.dart
│   └── validators.dart
└── widgets/
    ├── booking_card.dart
    ├── booking_detail_sheet.dart
    ├── empty_state_view.dart
    ├── metric_card.dart
    └── service_card.dart
```

## Milestones (M1 – M6)

| Milestone | Scope | Screenshot |
|---|---|---|
| **M1 — Foundation & Theme** | Core constants, data models, `StorageService`, `ServixaController`, Material 3 light/dark `AppTheme`, 4-tab shell | `assets/screenshots/01-servixa-shell.png` |
| **M2 — Home Dashboard** | Live KPI cards, quick categories, search shortcut, upcoming booking previews, empty state | `assets/screenshots/02-servixa-home.png` |
| **M3 — Services Catalog** | Category filter chips, service cards, pricing & duration estimates, search, Book CTA | `assets/screenshots/03-servixa-services.png` |
| **M4 — Booking Form & CRUD** | Validated create/edit booking form, date/time picker, address selector, `shared_preferences` save | `assets/screenshots/04-servixa-booking-form.png` |
| **M5 — Bookings History & Lifecycle** | Status tabs (*Upcoming*, *Completed*, *Cancelled*), detail sheet, status transitions, undo delete | `assets/screenshots/05-servixa-bookings.png` |
| **M6 — Profile, Polish & Tests** | Theme switcher, saved addresses, currency settings, reset data, unit & widget tests, APK build | `assets/screenshots/06-servixa-profile.png` |

## Verification Steps
At each milestone M1–M6:
1. Run `flutter analyze` inside `Source-Code/` → target `0` errors / `0` warnings.
2. Run `flutter test` inside `Source-Code/` → note: on this Windows host, Smart App Control currently blocks `flutter_tester.exe` and `gen_snapshot.EXE`, so report real output and do not fabricate test runs.
3. Capture screenshot into `assets/screenshots/NN-short-name.png` (or record `"screenshot not captured"` if unavailable).
4. Commit via the two-commit progression workflow (change commit + `docs(changelog): record progression for <hash>`) and push to `origin`.
5. At completion, build `flutter build apk --release` (or `--debug` fallback if `gen_snapshot.EXE` remains blocked) and report exact APK path and size.

## Risks & Open Questions
1. **Missing Statement / Outcome:** Please confirm whether **Servixa** is indeed a local service-booking app or a different domain (e.g., IT helpdesk, vehicle servicing, salon booking, etc.).
2. **Existing `Source-Code/` App:** `Source-Code/` currently contains the completed **RainWater Calculator** app on branch `main` (40 commits pushed to `https://github.com/sriharshini1928/mock-demo.git`). Confirm whether to replace it with Servixa or build Servixa on a separate branch/folder.
3. **Existing `IMPLEMENTATION_PLAN.md`:** A file named `IMPLEMENTATION_PLAN.md` already exists for RainWater Calculator; this draft was saved as `IMPLEMENATION_PLAN.md` (matching the requested filename) without overwriting the existing file.
4. **Windows Smart App Control:** Blocks `flutter_tester.exe` (`flutter test`) and `gen_snapshot.EXE` (`flutter build apk --release`) unless `C:\src\flutter` is excluded in Windows Security settings.
5. **Keylogger Policy:** No keylogger logs are read or modified.
