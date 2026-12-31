# Servixa

> **Platform:** Android & Web (Flutter 3.50.3 / Dart 3.14.3)  
> **Package ID:** `com.servixa`  
> **Latest Build:** `v1.0.0` — `apk/servixa-1.0.0.aab` (`49.74 MB`) & `apk/servixa-1.0.0-debug.apk` (`181.94 MB`) *(untracked local artifacts)*  
> **Repository:** `https://github.com/sriharshini1928/mock-demo.git`  
> **Status:** Complete (`79` commits on `main`; prior RainWater Calculator app archived on local branch `rainwater-archive`)

---

## Description

**Servixa** is an offline-first neighborhood service request and volunteer coordination app built with Flutter and Material 3 (`#1E3A8A` deep indigo primary, `#16A34A` emerald success accents, full light and dark modes). It ships with complete authentication, discovery, creation/editing, strict lifecycle tracking, comments, notifications, profile/account management, repository-level validation, and production-ready Firebase Firestore/Storage security rules and composite indexes mirroring the local data model.

---

## Key Features

- **Offline Auth & Session Persistence:** `OnboardingScreen`, `LoginScreen`, `RegisterScreen`, and `ForgotPasswordScreen` backed by `LocalAuthRepository` and salted SHA-256 `PasswordHasher`.
- **Cross-Platform Serialized Storage:** `LocalStorageService` FIFO transaction queue with Android `SharedPreferences` `MethodChannel` (`com.servixa/storage` in `MainActivity.kt`) and conditional-import Web `localStorage`.
- **Home Dashboard (`HomeScreen`):** Branding, greeting, search bar, neighbourhood filter, live Open / In Progress / Resolved summary cards, quick actions, 9 category chips, urgent highlights, unread notification badge, and pull-to-refresh.
- **Explore (`ExploreScreen`):** Keyword search across title/description/category/location/tags, multi-criteria filter sheet, sorting, incremental pagination, and empty state.
- **Create / Edit (`RequestFormScreen`):** Create & edit eligible (`Open` / `In Progress`) requests across all 9 categories with priority selector, Urgent flag, target date, contact preference, tag chips, optional image attachments, validation, and duplicate-submit protection.
- **Details, Tracking & Comments (`RequestDetailScreen`):** Full metadata, attachments, Join/Withdraw actions, Follow/Unfollow toggle, participant list, privacy-safe contact dialog, `ShareService` clipboard sharing, content report dialog, role-guarded status transitions with cancel confirmation, append-only status history timeline, and comments thread.
- **Activity & Notifications (`ActivityScreen`, `NotificationScreen`):** Tabs for *Created*, *Joined*, *Following*, and *Resolved/Closed* with quick actions, plus a dedicated `NotificationScreen` with unread indicators, `All`/`Unread` filters, mark-as-read, mark-all-read, and tap-through navigation.
- **Profile & Account Suite:** `ProfileScreen`, `EditProfileScreen` (persisted profile updates), `SettingsScreen` (System/Light/Dark theme switcher & notification controls), `HelpScreen`, `PrivacyScreen`, and `AboutScreen`.
- **Security Rules, Indexes & Repo Validation:**
  - `Source-Code/firebase/firestore.rules` — auth-gated rules enforcing owner writes, immutable roles, no creator self-join, append-only comments/history, valid `open → inProgress → resolved | cancelled` transitions, terminal locks, and default deny-all.
  - `Source-Code/firebase/firestore.indexes.json` — 9 composite indexes for requests, participations, comments, status history, notifications, and reports.
  - `Source-Code/firebase/storage.rules` — image-only MIME validation (`jpeg`/`png`/`webp`), size limits (`5 MB` request attachments, `2 MB` avatars), and default deny-all.
  - `LocalServiceRequestRepository` — strict input validation on create, update, comments, and reports plus creator/moderator edit checks.

---

## Verification & APK Results

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | **PASS** — `No issues found! (ran in 2.6s)` |
| Unit & Widget Tests | `flutter test` | **PASS** — `00:03 +17: All tests passed!` (`17/17`) |
| Web Build | `flutter build web --no-tree-shake-icons` | **PASS** — `√ Built build\web` (`40.5s`, Wasm dry run succeeded) |
| Release AAB | `flutter build appbundle --release` | **PASS** — `apk/servixa-1.0.0.aab` (`49.74 MB`, `52,157,988` bytes) |
| Debug APK | `flutter build apk --debug` | **PASS** — `apk/servixa-1.0.0-debug.apk` (`181.94 MB`, `190,782,309` bytes) |
| Release APK | `flutter build apk --release` | **BLOCKED** — Windows Smart App Control blocked `gen_snapshot.EXE` |
| Keylogger | Host metadata check | **RUNNING** — `klog_logger` (PID `2424`), `2026-12-31__13-00-52.log` growing (`1 → 2336` bytes); contents not read |

> Note: To build a smaller `--release` APK on this Windows host, exclude `C:\src\flutter` in Windows Security Smart App Control / Application Control settings and re-run `flutter build apk --release`.

---

## Project Structure

```text
.
├── Source-Code/
│   ├── firebase/           # firestore.rules, firestore.indexes.json, storage.rules
│   ├── lib/                # Servixa Flutter app (models, utils, services, repositories, providers, screens, theme)
│   ├── android/            # Android project + SharedPreferences MethodChannel in MainActivity.kt
│   ├── web/                # Flutter Web configuration + localStorage backend
│   └── test/               # Unit & widget test suite
├── apk/                    # Local compiled APK outputs (untracked binaries)
├── assets/                 # Screenshots & documentation assets
├── .agents/                # Commit progression changelog builder skill
├── setup/                  # Setup & workflow configuration
├── IMPLEMENATION_PLAN.md   # Servixa implementation plan
├── CHANGELOG.md            # Two-commit progression history
└── README.md               # Servixa project overview & verification report
```

---

## Changelog

Full commit-by-commit progression history is recorded in [CHANGELOG.md](CHANGELOG.md).
