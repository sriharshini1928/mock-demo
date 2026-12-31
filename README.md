# Servixa

> **Platform:** Android & Web (Flutter 3.50.3 / Dart 3.14.3)  
> **Package ID:** `com.servixa`  
> **Latest Build:** `v1.0.0` — `apk/servixa-1.0.0-debug.apk` (`155.86 MB`, untracked local build)  
> **Repository:** `https://github.com/sriharshini1928/mock-demo.git`  
> **Status:** Complete (`68` commits on `main`; previous RainWater app archived on local branch `rainwater-archive`)

---

## Description

**Servixa** is an offline-first neighborhood service request and volunteer coordination app built with Flutter and Material 3 (`#1E3A8A` deep indigo primary, `#16A34A` emerald success accents, full light and dark modes). Users can onboard, register, sign in locally with salted SHA-256 hashed credentials, post and edit local service requests across **9 categories**, explore and filter requests with live search and pagination, join or withdraw with duplicate/self-join protection, follow requests, track strict **Open → In Progress → Resolved | Cancelled** status transitions with an append-only audit timeline, post comments, submit content reports, receive notifications, and manage profile/theme preferences — completely offline without any backend server.

---

## Key Features

- **Offline Auth & Onboarding:** `OnboardingScreen`, `LoginScreen`, `RegisterScreen`, and `ForgotPasswordScreen` backed by `LocalAuthRepository` and salted SHA-256 `PasswordHasher` with session persistence.
- **Cross-Platform Serialized Storage:** `LocalStorageService` FIFO transaction queue with Android `SharedPreferences` `MethodChannel` (`com.servixa/storage` in `MainActivity.kt`) and conditional-import browser `localStorage` for Web.
- **Home Dashboard (`HomeScreen`):** Branding, greeting, search bar, neighbourhood filter, live Open / In Progress / Resolved summary cards, quick actions, 9 category chips, urgent highlights, unread notification badge/sheet, and pull-to-refresh.
- **Explore (`ExploreScreen`):** Keyword search (title, description, category, location, tags), multi-criteria filter sheet (category, neighbourhood, priority, status, urgent-only), sorting (newest, recently updated, priority), incremental pagination, and empty state.
- **Create / Edit (`RequestFormScreen`):** Supports creating and editing eligible (`Open` / `In Progress`) requests across all 9 categories with priority selector, Urgent flag, target completion date, contact preference, tag chips, optional image attachments, validation, and duplicate-submit protection.
- **Details, Tracking & Comments (`RequestDetailScreen`):** Full metadata, attachments, Join/Withdraw volunteer actions, Follow/Unfollow toggle, participant list, privacy-safe contact dialog, `ShareService` clipboard sharing, content reporting dialog, role-guarded status actions with cancel confirmation, append-only status history timeline, and community comments thread.
- **Activity (`ActivityScreen`):** Tabs for *Created*, *Joined*, *Following*, and *Alerts* (notifications) with mark-all-read and tap-through to details.
- **Profile (`ProfileScreen`):** User identity & role badge, live stats (Posted, Joined, Resolved), System/Light/Dark theme switcher, moderator report queue, and sign out.

---

## Technology Used

| Category | Technology |
|---|---|
| Framework & Language | Flutter `3.50.3`, Dart `3.14.3` |
| UI & Design | Material 3 (`material_ui`, deep indigo `#1E3A8A`, emerald `#16A34A`) |
| State Management | `ChangeNotifier` (`AuthProvider`, `RequestProvider`, `NotificationProvider`) |
| Persistence | Serialized FIFO queue (`LocalStorageService`) + Android `MethodChannel` + Web `localStorage` |
| Security | Salted SHA-256 (`PasswordHasher` with `Random.secure()` & constant-time compare) |
| Testing | `flutter analyze`, `flutter test` (`10/10` passing) |

---

## Verification & APK Results

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | **PASS** — `No issues found! (ran in 1.7s)` |
| Unit & Widget Tests | `flutter test` | **PASS** — `All tests passed!` (`10/10` tests) |
| Release APK | `flutter build apk --release` | **BLOCKED** — Windows Smart App Control blocked `gen_snapshot.EXE` |
| Debug APK | `flutter build apk --debug` | **PASS** — `apk/servixa-1.0.0-debug.apk` (`155.86 MB`, `163,427,998` bytes) |

> To build a smaller release APK on this Windows host, add an exclusion for `C:\src\flutter` in Windows Security Smart App Control / Application Control settings, then run `flutter build apk --release` inside `Source-Code/`.

---

## Project Structure

```text
.
├── Source-Code/            # Servixa Flutter app (lib/, android/, web/, test/, pubspec.yaml)
├── apk/                    # Compiled local APK outputs (untracked binaries)
├── assets/                 # Screenshots & documentation assets
├── .agents/                # Commit progression changelog builder skill
├── setup/                  # Setup & workflow configuration
├── IMPLEMENATION_PLAN.md   # Servixa implementation plan
├── CHANGELOG.md            # Two-commit progression history
└── README.md               # Servixa project overview & verification report
```

---

## Changelog

Every milestone is recorded via the two-commit progression workflow in [CHANGELOG.md](CHANGELOG.md).
