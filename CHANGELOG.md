# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [Final Verification] - 2026-12-31 13:24:46 IST

- **Progression**: `89905fc` --> `36952f9` --> `final`
- **Old Commit Hash**: `36952f9`
- **Timestamp (IST)**: `2026-12-31 13:24:46 IST`
- **Commit Message**: `docs(release): final verification, AAB/APK results, and changelog`

### Progression Summary
Verified `flutter pub get`, `flutter analyze` (0 issues, 2.6s), and `flutter test` (17/17 tests passed).
Verified Web bundle compilation (`flutter build web --no-tree-shake-icons`, 40.5s) with `localStorage` and Servixa keys present.
Built release App Bundle `apk/servixa-1.0.0.aab` (49.74 MB, 52,157,988 bytes) and refreshed `apk/servixa-1.0.0-debug.apk` (181.94 MB, 190,782,309 bytes); release APK remained blocked by Windows Smart App Control on `gen_snapshot.EXE`.
Updated `README.md` and `CHANGELOG.md` with final verification outcomes and exact artifact metrics (binaries remain untracked).

### Keylogger Report
Process `klog_logger` (PID 2424) is running and the newest log file `setup/keylogger/Windows/logs/2026-12-31__13-00-52.log` grew from 1 byte to 2336 bytes (+2335 bytes).
Helper scripts (`check.ps1`, `build.ps1`, `run.ps1`, `klog_main.cpp`) are not present in `setup/keylogger/Windows/`.
Keylogger log contents were not read per repository privacy rules.
No keylogger process was started, stopped, or modified during this verification.

---

## [89905fc] - 2026-12-31 13:12:24 IST

- **Progression**: `83ee659` --> `00f27bd` --> `d8524ed` --> `f85591a` --> `89905fc`
- **Old Commit Hash**: `83ee659`
- **New Commit Hash**: `89905fc`
- **Timestamp (IST)**: `2026-12-31 13:12:24 IST`
- **Commit Message**: `fix(ui): improve dark-mode contrast and responsive layouts across screens`

### Progression Summary
Added expanded widget tests (onboarding, login, dashboard, search, request form validation, profile/theme switching) and fixed LoginScreen overflow and RequestFormScreen scrolling validation in `d8524ed`.
Added `test/persistence_reload_test.dart` and verified Web compilation (`flutter build web --no-tree-shake-icons`) containing `localStorage` and Servixa keys in `f85591a`.
Audited light/dark themes and responsive layouts across 10 screens, replacing hardcoded indigo/red colors with `colorScheme` tokens and fixing `DropdownButton` and narrow-screen overflows in `89905fc`.
Verified `flutter analyze` (0 issues) and `flutter test` (17/17 passed) with no pending source changes remaining.

### Keylogger Report
Log files exist under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from git history only.
No keylogger process was started or modified during this update.

---

## [83ee659] - 2026-12-31 12:54:44 IST

- **Progression**: `94494cc` --> `10bd591` --> `83ee659`
- **Old Commit Hash**: `94494cc`
- **New Commit Hash**: `83ee659`
- **Timestamp (IST)**: `2026-12-31 12:54:44 IST`
- **Commit Message**: `feat(security): add Firestore/Storage rules, indexes, repo validation, and README`

### Progression Summary
Added Firestore security rules enforcing auth, immutable roles, no self-join, append-only history/comments, lifecycle transitions, terminal locks, and default deny.
Added 9 composite indexes in firestore.indexes.json and strict image-only Storage rules in storage.rules.
Hardened LocalServiceRequestRepository validation on create, update, comments, and reports with matching unit test assertions.
Updated README.md; verified flutter analyze (0 issues), valid JSON indexes, and flutter test (10/10 passed).

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [94494cc] - 2026-12-31 12:51:13 IST

- **Progression**: `454249d` --> `cb61980` --> `94494cc`
- **Old Commit Hash**: `454249d`
- **New Commit Hash**: `94494cc`
- **Timestamp (IST)**: `2026-12-31 12:51:13 IST`
- **Commit Message**: `feat(profile): add EditProfile, Settings, Help, Privacy, and About screens`

### Progression Summary
Added updateProfile persistence across AuthRepository, LocalAuthRepository, and AuthProvider.
Implemented EditProfileScreen, SettingsScreen (theme switcher, notification toggles, sign-out confirm), HelpScreen, PrivacyScreen, and AboutScreen.
Upgraded ProfileScreen with navigation hub links, stats, moderation queue, inline theme toggle, and sign-out.
Verified flutter analyze (0 issues) and flutter test (10/10 passed).

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [454249d] - 2026-12-31 12:47:44 IST

- **Progression**: `08f0e7a` --> `00d8115` --> `454249d`
- **Old Commit Hash**: `08f0e7a`
- **New Commit Hash**: `454249d`
- **Timestamp (IST)**: `2026-12-31 12:47:44 IST`
- **Commit Message**: `feat(activity,notifications): add NotificationScreen and full ActivityScreen actions`

### Progression Summary
Added dedicated NotificationScreen with unread dot/highlight indicators, All/Unread filter chips, mark-as-read, mark-all-read, pull-to-refresh, and RequestDetailScreen navigation.
Upgraded ActivityScreen with Created, Joined, Following, and Resolved/Closed tabs plus quick actions (Details, Edit, Resolve, Cancel with confirm, Withdraw, Unfollow) and notification bell.
Updated HomeScreen notification bell to navigate directly to NotificationScreen.
Verified flutter analyze (0 issues) and flutter test (10/10 passed).

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [08f0e7a] - 2026-12-31 12:43:03 IST

- **Progression**: `e091893` --> `deabb90` --> `08f0e7a`
- **Old Commit Hash**: `e091893`
- **New Commit Hash**: `08f0e7a`
- **Timestamp (IST)**: `2026-12-31 12:43:03 IST`
- **Commit Message**: `docs(release): update README for Servixa v1.0.0 and APK build`

### Progression Summary
Rewrote README.md documenting the complete Servixa offline-first Flutter application (com.servixa).
Listed all implemented modules across Auth, Home, Explore, Create/Edit, Details/Tracking, Activity, and Profile.
Recorded real verification outputs: flutter analyze (0 issues), flutter test (10/10 passed), debug APK (155.86 MB).
Documented Windows Smart App Control blocking gen_snapshot.EXE for release AOT builds.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [e091893] - 2026-12-31 12:40:25 IST

- **Progression**: `231c7ad` --> `09ec76a` --> `e091893`
- **Old Commit Hash**: `231c7ad`
- **New Commit Hash**: `e091893`
- **Timestamp (IST)**: `2026-12-31 12:40:25 IST`
- **Commit Message**: `feat(activity,profile): add ActivityScreen, ProfileScreen, and theme switcher`

### Progression Summary
Implemented ActivityScreen with Created, Joined, Following, and Alerts tabs linked to RequestDetailScreen.
Implemented ProfileScreen with user card, stats, bio/contact info, moderation queue, theme mode switcher, and sign out.
Wired HomeScreen urgent highlight navigation and reactive ThemeMode switching through MainShellScreen and ServixaApp.
Expanded widget_test.dart to tap across all five tabs; flutter analyze (0 issues), flutter test (10/10 passed).

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [231c7ad] - 2026-12-31 12:37:28 IST

- **Progression**: `3f0210c` --> `6c26e96` --> `231c7ad`
- **Old Commit Hash**: `3f0210c`
- **New Commit Hash**: `231c7ad`
- **Timestamp (IST)**: `2026-12-31 12:37:28 IST`
- **Commit Message**: `feat(details): add status tracking timeline, cancel confirm, and comments thread`

### Progression Summary
Added Open/In Progress/Resolved/Cancelled badges and role-gated transition actions on RequestDetailScreen.
Added permanent-cancellation confirmation dialog with optional note and permission explanations.
Added append-only status history timeline showing author, timestamp, transition arrow, and notes.
Added validated community comments thread; flutter analyze (0 issues), flutter test (10/10 passed); screenshot not captured (Chrome occluded).

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [3f0210c] - 2026-12-31 12:33:02 IST

- **Progression**: `daf3e9a` --> `cfffa33` --> `3f0210c`
- **Old Commit Hash**: `daf3e9a`
- **New Commit Hash**: `3f0210c`
- **Timestamp (IST)**: `2026-12-31 12:33:02 IST`
- **Commit Message**: `feat(details): add ShareService and RequestDetailScreen core layout`

### Progression Summary
Added ShareService formatting Servixa request summaries for platform clipboard sharing.
Implemented RequestDetailScreen with full metadata, attached image chips, and participant list.
Added Join/Withdraw volunteer actions with duplicate/self-join guards, Follow toggle, privacy-safe contact dialog, and report dialog.
Wired navigation from ExploreScreen via MainShellScreen; flutter analyze (0 issues), flutter test (10/10 passed).

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [daf3e9a] - 2026-12-31 12:28:33 IST

- **Progression**: `3556f9e` --> `08676d0` --> `daf3e9a`
- **Old Commit Hash**: `3556f9e`
- **New Commit Hash**: `daf3e9a`
- **Timestamp (IST)**: `2026-12-31 12:28:33 IST`
- **Commit Message**: `feat(requests): add RequestFormScreen for creating and editing requests`

### Progression Summary
Implemented RequestFormScreen supporting create and edit flows for Open/In Progress requests.
Included all 9 categories, priority selector, Urgent flag, target completion date, and contact preference.
Added tag chips, optional image attachment labels, AppValidators checks, and duplicate-submit guard.
Wired into MainShellScreen tab 2; flutter analyze (0 issues), flutter test (10/10 passed); screenshot not captured (Chrome occluded).

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [3556f9e] - 2026-12-31 12:23:12 IST

- **Progression**: `3e98761` --> `86f05a9` --> `3556f9e`
- **Old Commit Hash**: `3e98761`
- **New Commit Hash**: `3556f9e`
- **Timestamp (IST)**: `2026-12-31 12:23:12 IST`
- **Commit Message**: `feat(explore): add ExploreScreen with search, filter sheet, sort, and pagination`

### Progression Summary
Implemented ExploreScreen with live keyword search across title, description, category, location, and tags.
Added multi-criteria filter sheet for category, neighbourhood, priority, status, and urgent-only requests.
Added sorting (newest, recently updated, priority), incremental pagination, and empty state with clear-filters.
Wired ExploreScreen into MainShellScreen; flutter analyze (0 issues), flutter test (10/10 passed); screenshot not captured (Chrome occluded).

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [3e98761] - 2026-12-31 12:16:07 IST

- **Progression**: `036dd8e` --> `7762060` --> `3e98761`
- **Old Commit Hash**: `036dd8e`
- **New Commit Hash**: `3e98761`
- **Timestamp (IST)**: `2026-12-31 12:16:07 IST`
- **Commit Message**: `feat(home): add 5-tab MainShellScreen and live HomeScreen dashboard`

### Progression Summary
Implemented 5-tab MainShellScreen covering Home, Explore, Create, Activity, and Profile.
Built HomeScreen with branding, greeting, search, neighbourhood filter, and Open/In Progress/Resolved cards.
Added quick actions, 9 category filter chips, urgent highlights, unread notification badge/sheet, and pull-to-refresh.
Verified flutter analyze (0 issues) and flutter test (10/10 passed); screenshot not captured (Chrome occluded).

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [036dd8e] - 2026-12-31 12:10:15 IST

- **Progression**: `5ae27cb` --> `b278b7e` --> `036dd8e`
- **Old Commit Hash**: `5ae27cb`
- **New Commit Hash**: `036dd8e`
- **Timestamp (IST)**: `2026-12-31 12:10:15 IST`
- **Commit Message**: `feat(requests): add atomic request repository, providers, and tests`

### Progression Summary
Added ServiceRequestRepository interface, RepoResult, and ServixaSnapshot models.
Implemented LocalServiceRequestRepository with atomic join/withdraw, follow/unfollow, status history, comments, reports, and notifications.
Added RequestProvider and NotificationProvider ChangeNotifier controllers.
Added repositories_test.dart; flutter analyze (0 issues) and flutter test (10/10 passed).

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [5ae27cb] - 2026-12-31 11:48:42 IST

- **Progression**: `adcfbfb` --> `5c217b0` --> `5ae27cb`
- **Old Commit Hash**: `adcfbfb`
- **New Commit Hash**: `5ae27cb`
- **Timestamp (IST)**: `2026-12-31 11:48:42 IST`
- **Commit Message**: `feat(auth): add auth repository, provider, onboarding, and auth screens`

### Progression Summary
Added AuthRepository interface and LocalAuthRepository with salted SHA-256 hashes and session persistence.
Added AuthProvider managing onboarding state, login, registration, password reset, and logout.
Implemented OnboardingScreen, LoginScreen, RegisterScreen, and ForgotPasswordScreen with validation.
Added auth_test.dart; flutter analyze (0 issues), flutter test (9/9 passed); screenshot not captured (Chrome occluded).

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [adcfbfb] - 2026-12-31 11:41:30 IST

- **Progression**: `38e54d0` --> `7b05385` --> `adcfbfb`
- **Old Commit Hash**: `38e54d0`
- **New Commit Hash**: `adcfbfb`
- **Timestamp (IST)**: `2026-12-31 11:41:30 IST`
- **Commit Message**: `feat(services): add password hasher, serialized local storage, and seed data`

### Progression Summary
Added PasswordHasher using salted SHA-256 with Random.secure() and constant-time verify.
Implemented LocalStorageService with FIFO transaction queue and conditional IO/Web backends.
Added Android SharedPreferences MethodChannel (com.servixa/storage) in MainActivity.kt.
Added SeedDataService generating offline demo accounts, requests, comments, history, notifications, and reports.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [38e54d0] - 2026-12-31 11:36:24 IST

- **Progression**: `16b4bbc` --> `e4a3e0b` --> `38e54d0`
- **Old Commit Hash**: `16b4bbc`
- **New Commit Hash**: `38e54d0`
- **Timestamp (IST)**: `2026-12-31 11:36:24 IST`
- **Commit Message**: `feat(utils): add validators, date formatter, status transitions, and unit tests`

### Progression Summary
Added RequestStatus.resolved and isTerminal helper to ServiceRequest model.
Implemented AppValidators and DateFormatter covering form checks and relative timestamps.
Implemented StatusTransition enforcing open->inProgress->resolved/cancelled, role guards, terminal locks, and no self-join.
Added 7 unit tests in validators_and_transitions_test.dart; flutter analyze (0 issues) and flutter test (8/8 passed).

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [16b4bbc] - 2026-12-31 11:30:34 IST

- **Progression**: `29e9f8b` --> `ebf800e` --> `16b4bbc`
- **Old Commit Hash**: `29e9f8b`
- **New Commit Hash**: `16b4bbc`
- **Timestamp (IST)**: `2026-12-31 11:30:34 IST`
- **Commit Message**: `feat(theme,models): add Material 3 theme tokens and Servixa domain models`

### Progression Summary
Added AppColors and refined AppTheme with deep indigo #1E3A8A and emerald #16A34A accents.
Implemented light and dark Material 3 ThemeData for surfaces, cards, inputs, buttons, and nav bar.
Added ServiceCategory enum (9 categories) plus AppUser, ServiceRequest, and Participation models.
Added RequestComment, AppNotification, StatusHistoryEntry, and ContentReport with JSON serialization.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [29e9f8b] - 2026-12-31 11:22:02 IST

- **Progression**: `36dcfb7` --> `579d1cd` --> `29e9f8b`
- **Old Commit Hash**: `36dcfb7`
- **New Commit Hash**: `29e9f8b`
- **Timestamp (IST)**: `2026-12-31 11:22:02 IST`
- **Commit Message**: `feat(servixa): scaffold servixa project and compiling lib skeleton`

### Progression Summary
Archived the previous RainWater Calculator state on local branch rainwater-archive (579d1cd).
Updated Source-Code/ metadata to servixa (com.servixa) for Android and Web platforms.
Created the full compiling lib/ skeleton matching IMPLEMENATION_PLAN.md (24 Dart files).
Updated test/widget_test.dart and verified flutter analyze passes with 0 issues.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [36dcfb7] - 2026-12-31 11:07:55 IST

- **Progression**: `4366e64` --> `36dcfb7`
- **Old Commit Hash**: `4366e64`
- **New Commit Hash**: `36dcfb7`
- **Timestamp (IST)**: `2026-12-31 11:07:55 IST`
- **Commit Message**: `docs(plan): add Servixa implementation plan`

### Progression Summary
Added IMPLEMENATION_PLAN.md at the repository root outlining the Servixa architecture.
Documented draft goal/outcome, screens, 4-tab bottom navigation, and offline-first models.
Defined Material 3 light/dark theme, lib/ folder structure, and M1-M6 milestones with screenshots.
Listed verification steps, Windows Smart App Control note, and open questions before coding.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [c7b6b26] - 2026-12-31 10:57:31 IST

- **Progression**: `494b764` --> `a8461f3` --> `c7b6b26`
- **Old Commit Hash**: `494b764`
- **New Commit Hash**: `c7b6b26`
- **Timestamp (IST)**: `2026-12-31 10:57:31 IST`
- **Commit Message**: `test: update widget test for tabbed navigation and state injection`

### Progression Summary
Updated widget test to inject RainwaterController with mocked SharedPreferences.
Verified rendering of Home, Calculate, History, and Guide navigation destinations.
Added tab-switching assertions confirming calculator, empty history, and guide screens.
Confirmed clean static analysis via flutter analyze (0 issues).

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [494b764] - 2026-12-31 10:57:30 IST

- **Progression**: `fa1ae00` --> `a13c8ce` --> `494b764`
- **Old Commit Hash**: `fa1ae00`
- **New Commit Hash**: `494b764`
- **Timestamp (IST)**: `2026-12-31 10:57:30 IST`
- **Commit Message**: `test: add unit tests for formulas, converters, models, and formatters`

### Progression Summary
Added unit tests verifying annual harvest math with and without first-flush loss.
Verified metric-to-imperial round-trip accuracy for area, rainfall, and volume.
Added JSON serialization round-trip test for RainwaterCalculation model.
Tested compact volume and currency formatting helpers.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [fa1ae00] - 2026-12-31 10:57:29 IST

- **Progression**: `4b1bcc5` --> `eacaf16` --> `fa1ae00`
- **Old Commit Hash**: `4b1bcc5`
- **New Commit Hash**: `fa1ae00`
- **Timestamp (IST)**: `2026-12-31 10:57:29 IST`
- **Commit Message**: `feat(app): wire state controller, routes, navigation shell, and fixes`

### Progression Summary
Wired RainwaterController across Dashboard, Calculator, History, and Guide tabs.
Added AppRoutes.openSettings using MaterialApp inner context for safe navigation.
Replaced deprecated RadioListTile groupValue/onChanged with RadioGroup in SettingsScreen.
Fixed IconButton.filledTonal call in DashboardScreen; flutter analyze reports 0 issues.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [4b1bcc5] - 2026-12-31 10:56:48 IST

- **Progression**: `873c2dc` --> `d77672c` --> `4b1bcc5`
- **Old Commit Hash**: `873c2dc`
- **New Commit Hash**: `4b1bcc5`
- **Timestamp (IST)**: `2026-12-31 10:56:48 IST`
- **Commit Message**: `feat(settings): add settings screen for theme, units, tariff, and reset`

### Progression Summary
Built SettingsScreen with Material 3 segmented theme switcher (System, Light, Dark).
Added default unit system selector supporting metric and imperial workflows.
Added water tariff, currency symbol, and default first-flush preferences.
Included confirmed full local data reset and offline app version summary.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [873c2dc] - 2026-12-31 10:56:46 IST

- **Progression**: `cf58336` --> `ad6572c` --> `873c2dc`
- **Old Commit Hash**: `cf58336`
- **New Commit Hash**: `873c2dc`
- **Timestamp (IST)**: `2026-12-31 10:56:46 IST`
- **Commit Message**: `feat(guide): build harvesting guide with tips, checklist, and FAQs`

### Progression Summary
Built GuideScreen with a three-tab layout covering Tips, Checklist, and FAQ.
Rendered structured harvesting articles with category badges and step checklists.
Added persisted interactive checklist with live progress bar and reset button.
Added expandable FAQ tiles answering core rainwater calculation and safety questions.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [cf58336] - 2026-12-31 10:56:45 IST

- **Progression**: `b3ee7b8` --> `a37cb18` --> `cf58336`
- **Old Commit Hash**: `b3ee7b8`
- **New Commit Hash**: `cf58336`
- **Timestamp (IST)**: `2026-12-31 10:56:45 IST`
- **Commit Message**: `feat(history): implement searchable history, filter chips, sort, and compare`

### Progression Summary
Implemented HistoryScreen with live search by title or notes and roof material filter chips.
Added sorting menu for newest, highest annual yield, and highest estimated savings.
Added two-plan comparison mode opening a side-by-side metrics dialog.
Wired CalculationDetailSheet opening and delete-with-undo snackbar support.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [b3ee7b8] - 2026-12-31 10:56:26 IST

- **Progression**: `f950029` --> `06c5f94` --> `b3ee7b8`
- **Old Commit Hash**: `f950029`
- **New Commit Hash**: `b3ee7b8`
- **Timestamp (IST)**: `2026-12-31 10:56:26 IST`
- **Commit Message**: `feat(history): add calculation detail bottom sheet with edit and delete`

### Progression Summary
Added CalculationDetailSheet displaying complete input/output summary and notes.
Embedded MonthlyBarChart computed dynamically for the selected saved plan.
Added Delete and Edit in calculator action buttons for quick workflow loops.
Styled with DraggableScrollableSheet for smooth phone and tablet interaction.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [f950029] - 2026-12-31 10:56:25 IST

- **Progression**: `e2fb31a` --> `c7935fe` --> `f950029`
- **Old Commit Hash**: `e2fb31a`
- **New Commit Hash**: `f950029`
- **Timestamp (IST)**: `2026-12-31 10:56:25 IST`
- **Commit Message**: `feat(calculator): build interactive calculator form with validation and presets`

### Progression Summary
Built CalculatorScreen with metric/imperial segmented toggle and live unit conversion.
Added validated text fields for plan name, roof area, annual rainfall, daily demand, and notes.
Added choice chips for roof materials and regional climate presets plus dry-season slider.
Wired first-flush toggle, live CalculationResultsView preview, and persistent save/update.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [e2fb31a] - 2026-12-31 10:56:02 IST

- **Progression**: `ba3e346` --> `84a983f` --> `e2fb31a`
- **Old Commit Hash**: `ba3e346`
- **New Commit Hash**: `e2fb31a`
- **Timestamp (IST)**: `2026-12-31 10:56:02 IST`
- **Commit Message**: `feat(calculator): add results summary card, tank sizing, and monthly chart`

### Progression Summary
Added CalculatorResultsView displaying annual and monthly average rainwater harvest.
Highlighted recommended standard tank size and estimated annual water-bill savings.
Included a demand-coverage progress bar reflecting household usage offset.
Embedded MonthlyBarChart to visualize seasonal yield distribution.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [ba3e346] - 2026-12-31 10:56:01 IST

- **Progression**: `9719b51` --> `5f29243` --> `ba3e346`
- **Old Commit Hash**: `9719b51`
- **New Commit Hash**: `ba3e346`
- **Timestamp (IST)**: `2026-12-31 10:56:01 IST`
- **Commit Message**: `feat(dashboard): build live home dashboard with KPIs and quick presets`

### Progression Summary
Built DashboardScreen with hero banner, Settings shortcut, and live 2x2 KPI grid.
Displayed saved yield, average plan yield, estimated annual savings, and checklist readiness.
Added horizontal quick-start presets for Urban Flat, Suburban Home, and Farmhouse.
Rendered up to three recent calculations with empty-state call to action.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [9719b51] - 2026-12-31 10:55:36 IST

- **Progression**: `87da4a8` --> `1464bce` --> `9719b51`
- **Old Commit Hash**: `87da4a8`
- **New Commit Hash**: `9719b51`
- **Timestamp (IST)**: `2026-12-31 10:55:36 IST`
- **Commit Message**: `feat(widgets): add metric card, empty state, bar chart, and calculation card`

### Progression Summary
Added MetricCard for concise KPI display with tinted icon badge and subtitle.
Added EmptyStateView with optional CTA button for zero-data screens.
Added MonthlyBarChart visualizing 12-month rainwater harvest distribution with peak callout.
Added CalculationCard supporting compact badges and comparison selection state.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [87da4a8] - 2026-12-31 10:55:35 IST

- **Progression**: `31cf609` --> `55f16ff` --> `87da4a8`
- **Old Commit Hash**: `31cf609`
- **New Commit Hash**: `87da4a8`
- **Timestamp (IST)**: `2026-12-31 10:55:35 IST`
- **Commit Message**: `feat(theme): refine Material 3 light and dark theme system`

### Progression Summary
Refined AppTheme with cohesive Material 3 light and dark ColorSchemes derived from seed #177B86.
Added consistent rounded styling for cards, outlined inputs, chips, filled/outlined buttons.
Configured navigation bar theming and subtle surface borders for visual clarity.
Maintained high-contrast text and accessible spacing across both brightness modes.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [31cf609] - 2026-12-31 10:55:18 IST

- **Progression**: `02f1c8f` --> `693eca4` --> `31cf609`
- **Old Commit Hash**: `02f1c8f`
- **New Commit Hash**: `31cf609`
- **Timestamp (IST)**: `2026-12-31 10:55:18 IST`
- **Commit Message**: `feat(providers): add reactive rainwater app state controller`

### Progression Summary
Implemented RainwaterController extending ChangeNotifier to coordinate all app state.
Added CRUD methods for calculations including edit staging and undo restore.
Added checklist toggling, reset, settings updates, and full local data reset.
Exposed live aggregate KPIs for total harvest, average yield, savings, and checklist progress.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [02f1c8f] - 2026-12-31 10:55:17 IST

- **Progression**: `9c6ebb7` --> `4702ad1` --> `02f1c8f`
- **Old Commit Hash**: `9c6ebb7`
- **New Commit Hash**: `02f1c8f`
- **Timestamp (IST)**: `2026-12-31 10:55:17 IST`
- **Commit Message**: `feat(services): add guide repository, checklist, and FAQs`

### Progression Summary
Added GuideRepository containing four practical rainwater harvesting guide articles.
Defined six default pre-monsoon, filtration, storage, and overflow checklist items.
Added five offline FAQ entries explaining formulas, roof runoff, safety, and storage.
Structured content using GuideArticle, ChecklistItem, and FaqItem models.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [9c6ebb7] - 2026-12-31 10:55:16 IST

- **Progression**: `0a41a3f` --> `f28bc5e` --> `9c6ebb7`
- **Old Commit Hash**: `0a41a3f`
- **New Commit Hash**: `9c6ebb7`
- **Timestamp (IST)**: `2026-12-31 10:55:16 IST`
- **Commit Message**: `feat(services): add offline storage service using shared_preferences`

### Progression Summary
Added StorageService for offline JSON persistence of calculations, settings, and checklist states.
Backed storage by shared_preferences with optional injection for testability.
Added safe error handling to return clean defaults if stored JSON is missing or malformed.
Included clearAll helper to support full local data reset from Settings.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [0a41a3f] - 2026-12-31 10:54:55 IST

- **Progression**: `aae22e8` --> `6fad618` --> `0a41a3f`
- **Old Commit Hash**: `aae22e8`
- **New Commit Hash**: `0a41a3f`
- **Timestamp (IST)**: `2026-12-31 10:54:55 IST`
- **Commit Message**: `feat(utils): add rainwater formula engine, unit converter, and formatters`

### Progression Summary
Implemented RainwaterFormulas computing annual harvest, tank sizing, demand coverage, savings, and monthly yields.
Added UnitConverter handling metric and imperial conversions for area, rainfall, and volume.
Added AppFormatters for human-readable numbers, compact volumes, currency, and dates.
Clamped numeric bounds safely to prevent invalid or extreme calculations.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [aae22e8] - 2026-12-31 10:54:12 IST

- **Progression**: `7d8fec6` --> `25c8966` --> `aae22e8`
- **Old Commit Hash**: `7d8fec6`
- **New Commit Hash**: `aae22e8`
- **Timestamp (IST)**: `2026-12-31 10:54:12 IST`
- **Commit Message**: `feat(models): add calculation, settings, checklist, and guide models`

### Progression Summary
Added AppSettings with UnitSystem and AppThemePreference enums and JSON serialization.
Added RainwaterCalculation and MonthlyHarvest domain models with copyWith and safe parsing.
Added ChecklistItem model for persisted setup and maintenance tracking.
Added GuideArticle and FaqItem models for offline educational guidance.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [7d8fec6] - 2026-12-31 10:53:55 IST

- **Progression**: `f1f3b39` --> `c032b30` --> `7d8fec6`
- **Old Commit Hash**: `f1f3b39`
- **New Commit Hash**: `7d8fec6`
- **Timestamp (IST)**: `2026-12-31 10:53:55 IST`
- **Commit Message**: `feat(core): add domain constants, roof materials, and rainfall presets`

### Progression Summary
Added AppConstants with default parameters, conversion factors, tank sizes, and rainfall profiles.
Added RoofMaterial, RainfallPreset, and PropertyPreset catalog definitions in roof_materials.dart.
Included urban flat, suburban home, and farmhouse quick-start templates for the dashboard.
Provided helper lookup methods for safe material and climate preset resolution.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

---
## [f1f3b39] - 2026-12-31 10:53:39 IST

- **Progression**: `a95a8d8` --> `f1f3b39`
- **Old Commit Hash**: `a95a8d8`
- **New Commit Hash**: `f1f3b39`
- **Timestamp (IST)**: `2026-12-31 10:53:39 IST`
- **Commit Message**: `docs(plan): add implementation plan, prompt log, and resolve AGENTS.md`

### Progression Summary
Added IMPLEMENTATION_PLAN.md detailing the full RainWater Calculator architecture and 40-commit progression plan.
Added PROMPTS.md recording the user prompts driving the automated GitHub workflow.
Resolved merge conflict markers in setup/AGENTS.md while preserving privacy and safety rules.
Updated Source-Code/pubspec.lock after resolving project dependencies.

### Keylogger Report
A log file exists under setup/keylogger/Windows/logs/.
Keylogger log contents were not read per repository privacy rules.
This checkpoint was recorded cleanly from staged git changes only.
No keylogger process was started or modified during this build.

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
