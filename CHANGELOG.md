# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [2d8e486] - 2026-12-25 18:24:30 IST

- **Progression**: `e922fef` --> `7ffffdf` --> `2d8e486`
- **Old Commit Hash**: `e922fef`
- **New Commit Hash**: `2d8e486`
- **Timestamp (IST)**: `2026-12-25 18:24:30 IST`
- **Commit Message**: `update android Gradle configuration`

### Progression Summary
Updated `Source-Code/android/gradle.properties` to lower the Gradle JVM heap limit from 8 GB to 1536 MB and Metaspace from 4 GB to 512 MB.
Added `org.gradle.workers.max=2` to prevent out-of-memory Gradle daemon crashes on a 3 GB RAM Windows host.
Verified `flutter build apk --release` (`49.1 MB`) and `flutter build appbundle --release` (`48.74 MB`) succeed with this configuration.

### Keylogger Report
No `.log` file is present in `setup/keylogger/Windows/logs/`; `check.ps1` reports `BUILT no` because `klog.exe` is missing.
`klog_main.cpp` remains source-only because the Visual Studio "Desktop development with C++" workload is not installed on this machine.
No keylogger session output was available to compare against commit `2d8e486`.

---

## [e922fef] - 2026-12-25 16:20:29 IST

- **Progression**: `5c21847` --> `87f9e6f` --> `e922fef`
- **Old Commit Hash**: `5c21847`
- **New Commit Hash**: `e922fef`
- **Timestamp (IST)**: `2026-12-25 16:20:29 IST`
- **Commit Message**: `feat(m6): add dark theme settings, plan export, and polish`
- **Screenshot**: `assets/screenshots/06-dark-theme-and-settings.png`

### Progression Summary
Implemented Milestone M6 (8 files changed, 386 insertions): SettingsSheet, PlanExporter, and dark theme polish.
Added persisted Light/Dark/System appearance controls, Copy Plan Summary and Preview Text dialog, privacy note, and confirmed Reset to Sample Data.
Wired Settings & Export into AppShell AppBar and added optional ?settings=1 and ?theme=dark|light preview query parameters in main.dart.
Verified flutter analyze (No issues found), flutter test (16/16 passed), and captured assets/screenshots/06-dark-theme-and-settings.png (111,351 bytes) from Chrome.

### Keylogger Report
No .log file is present in setup/keylogger/Windows/logs/; the directory currently contains only .gitkeep.
No keylogger session output was available to reconstruct or compare against Milestone M6.
Run the Windows keylogger in setup/keylogger/Windows/ before future commits to capture session logs for comparison.

---

## [5c21847] - 2026-12-25 16:11:13 IST

- **Progression**: `c05eeba` --> `3e86766` --> `5c21847`
- **Old Commit Hash**: `c05eeba`
- **New Commit Hash**: `5c21847`
- **Timestamp (IST)**: `2026-12-25 16:11:13 IST`
- **Commit Message**: `feat(m5): add handoff logs and high-contrast Incident Mode guide`
- **Screenshot**: `assets/screenshots/05-logs-and-incident-mode.png`

### Progression Summary
Implemented Milestone M5 (8 files changed, 856 insertions): handoff log recording/filtering under features/logs/ and full-screen IncidentModeScreen.
Added LogsScreen (All/Drills/Incidents filter, Incident Guide launcher), LogEntryCard (verification pills), and AddLogSheet (codeword & photo ID checks).
Built IncidentModeScreen with the primary reunification site callout, copyable verification codewords, and live-checkable during-incident steps, wired from HomeScreen.
Verified flutter analyze (No issues found), flutter test (14/14 passed), and captured assets/screenshots/05-logs-and-incident-mode.png (62,260 bytes) from Chrome.

### Keylogger Report
No .log file is present in setup/keylogger/Windows/logs/; the directory currently contains only .gitkeep.
No keylogger session output was available to reconstruct or compare against Milestone M5.
Run the Windows keylogger in setup/keylogger/Windows/ before future milestones to capture session logs for comparison.

---

## [c05eeba] - 2026-12-25 16:02:40 IST

- **Progression**: `cb08a46` --> `97bcabe` --> `c05eeba`
- **Old Commit Hash**: `cb08a46`
- **New Commit Hash**: `c05eeba`
- **Timestamp (IST)**: `2026-12-25 16:02:40 IST`
- **Commit Message**: `feat(m4): add pickup sites and reunification zones CRUD`
- **Screenshot**: `assets/screenshots/04-pickup-sites.png`

### Progression Summary
Implemented Milestone M4 (6 files changed, 510 insertions): reunification and safe pickup sites CRUD under features/sites/.
Added SitesScreen (sorted with primary site first), SiteCard (PRIMARY SITE highlight, directions, copy-address/phone chips, Set as Primary), and validated SiteFormScreen.
Added controller tests verifying the single-primary invariant on set/upsert/delete and a Sites widget test.
Verified flutter analyze (No issues found), flutter test (12/12 passed), and captured assets/screenshots/04-pickup-sites.png (101,938 bytes) from Chrome.

### Keylogger Report
No .log file is present in setup/keylogger/Windows/logs/; the directory currently contains only .gitkeep.
No keylogger session output was available to reconstruct or compare against Milestone M4.
Run the Windows keylogger in setup/keylogger/Windows/ before future milestones to capture session logs for comparison.

---

## [cb08a46] - 2026-12-25 15:51:46 IST

- **Progression**: `89bf460` --> `cb8f52f` --> `cb08a46`
- **Old Commit Hash**: `89bf460`
- **New Commit Hash**: `cb08a46`
- **Timestamp (IST)**: `2026-12-25 15:51:46 IST`
- **Commit Message**: `feat(m3): add Before and During incident checklists with custom steps`
- **Screenshot**: `assets/screenshots/03-incident-plan.png`

### Progression Summary
Implemented Milestone M3 (6 files changed, 557 insertions): interactive Before-Incident and During-Incident checklists under features/plan/.
Added PlanScreen with phase counts and progress bar, ChecklistTile with completion timestamps and expandable guidance, and AddStepSheet for custom steps.
Added reset confirmation for running new seasonal drills, plus controller tests and PlanScreen widget tests.
Verified flutter analyze (No issues found), flutter test (10/10 passed), and captured assets/screenshots/03-incident-plan.png (93,945 bytes) from Chrome.

### Keylogger Report
No .log file is present in setup/keylogger/Windows/logs/; the directory currently contains only .gitkeep.
No keylogger session output was available to reconstruct or compare against Milestone M3.
Run the Windows keylogger in setup/keylogger/Windows/ before future milestones to capture session logs for comparison.

---

## [89bf460] - 2026-12-25 15:42:17 IST

- **Progression**: `f494c57` --> `82564ed` --> `89bf460`
- **Old Commit Hash**: `f494c57`
- **New Commit Hash**: `89bf460`
- **Timestamp (IST)**: `2026-12-25 15:42:17 IST`
- **Commit Message**: `feat(m2): add children and authorized pickup roster with codewords`
- **Screenshot**: `assets/screenshots/02-people-roster.png`

### Progression Summary
Implemented Milestone M2 (11 files changed, 1,176 insertions): full Children and Authorized Contacts CRUD under features/people/.
Built ChildCard (medical/allergy banners, dismissal gate, linked adults), ContactCard (priority badge, tap-to-copy phone, masked verification codeword with reveal/copy toggles), and validated ChildFormScreen/ContactFormScreen with random codeword generator.
Added optional initialTabIndex (?tab=N) support to AppShell and PickupSafeApp, plus controller unlink-on-delete tests and PeopleScreen widget tests.
Verified flutter analyze (No issues found), flutter test (8/8 passed), and captured assets/screenshots/02-people-roster.png (73,860 bytes) from Chrome.

### Keylogger Report
No .log file is present in setup/keylogger/Windows/logs/; the directory currently contains only .gitkeep.
No keylogger session output was available to reconstruct or compare against Milestone M2.
Run the Windows keylogger in setup/keylogger/Windows/ before future milestones to capture session logs for comparison.

---

## [f494c57] - 2026-12-25 15:25:34 IST

- **Progression**: `df09bc9` --> `a5b3cc3` --> `f494c57`
- **Old Commit Hash**: `df09bc9`
- **New Commit Hash**: `f494c57`
- **Timestamp (IST)**: `2026-12-25 15:25:34 IST`
- **Commit Message**: `feat(m1): build app shell, persistence, theme, and Home dashboard`
- **Screenshot**: `assets/screenshots/01-home-dashboard.png`

### Progression Summary
Implemented Milestone M1 (35 files changed, 2,532 insertions): Material 3 light/dark AppTheme with semantic PickupColors, shared_preferences offline JSON persistence, all 6 data models, SampleSeedData, and PickupPlanController.
Migrated imports to package:material_ui/material_ui.dart (Flutter 3.50.4), updated Android/Web app labels to PickupSafe, and added the 5-tab NavigationBar shell.
Built the Home Readiness Dashboard with IncidentBanner, circular 87% ReadinessCard breakdown, Plan Snapshot metrics, Quick Actions, and next drill reminder.
Verified flutter analyze (No issues found), flutter test (6/6 passed), and captured assets/screenshots/01-home-dashboard.png (95,377 bytes) from Chrome.

### Keylogger Report
No .log file is present in setup/keylogger/Windows/logs/; the directory currently contains only .gitkeep.
No keylogger session output was available to reconstruct or compare against Milestone M1.
Run the Windows keylogger in setup/keylogger/Windows/ before future milestones to capture session logs for comparison.

---

## [df09bc9] - 2026-12-25 14:59:44 IST

- **Progression**: `3d83c07` --> `245d297` --> `df09bc9`
- **Old Commit Hash**: `3d83c07`
- **New Commit Hash**: `df09bc9`
- **Timestamp (IST)**: `2026-12-25 14:59:44 IST`
- **Commit Message**: `chore(scaffold): create PickupSafe Flutter project and lib skeleton`

### Progression Summary
Scaffolded the PickupSafe Flutter project (com.example.pickup_safe) inside Source-Code/ for Android and Web without modifying Source-Code/README.md.
Created all 40 planned Dart files under Source-Code/lib/ and 3 test files under Source-Code/test/, replacing the default counter test with app_smoke_test.dart.
Committed 74 clean scaffold files (1,090 insertions) while excluding .dart_tool/, build/, .idea/, *.iml, and android/local.properties.
Verified flutter test passed 3/3 and flutter analyze reported 0 errors and 0 warnings (10 Flutter 3.50.4 material_ui deprecation info hints).

### Keylogger Report
No .log file is present in setup/keylogger/Windows/logs/; the directory currently contains only .gitkeep.
No keylogger session output was available to reconstruct or compare against the Flutter scaffold and lib/ skeleton commit.
Start the Windows keylogger in setup/keylogger/Windows/ before future milestones to capture session logs for comparison.

---

## [3d83c07] - 2026-12-25 14:47:35 IST

- **Progression**: `4f31f89` --> `cfb7501` --> `3d83c07`
- **Old Commit Hash**: `4f31f89`
- **New Commit Hash**: `3d83c07`
- **Timestamp (IST)**: `2026-12-25 14:47:35 IST`
- **Commit Message**: `docs(plan): add PickupSafe implementation plan`

### Progression Summary
Added IMPLEMENTATION_PLAN.md at the repository root defining the PickupSafe (com.example.pickup_safe) Flutter app plan.
Specified the app goal, 5-tab bottom navigation, 10 screens, offline-first shared_preferences JSON data model, and Material 3 light/dark theme.
Mapped out the Source-Code/lib/ folder structure and milestones M1 through M6 with verification steps and planned screenshots (01 to 06).
Documented key risks and open questions, including missing Python, adb PATH setup, unencrypted local storage, and single-device scope.

### Keylogger Report
No .log file is present in setup/keylogger/Windows/logs/; the directory currently contains only .gitkeep.
No keylogger session output was available to reconstruct or compare against the creation of IMPLEMENTATION_PLAN.md.
Run the Windows keylogger in setup/keylogger/Windows/ before future milestones so session logs can be captured and compared.

---

## [4f31f89] - 2026-12-25 13:46:39 IST

- **Progression**: `None (Initial Commit)` --> `4f31f89`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `4f31f89`
- **Timestamp (IST)**: `2026-12-25 13:46:39 IST`
- **Commit Message**: `Initial project setup`

### Progression Summary
Created the initial root commit on master containing 50 staged files (3,100 insertions) for the project template.
Included root docs and config (.gitignore, AGENTS.md, COMMIT_COMMAND.md, PROMPT.md, README.md, opencode.json) plus Source-Code/, apk/, assets/, and setup/.
Preserved the agent skill wiring under setup/.agents/skills/commit-progression-changelog-builder/ and the Windows keylogger files under setup/keylogger/Windows/.
Committed the remaining staged extras as-is (root .agents/ and keylogger/ copies, Common-Template gitlink, and nested Common-Template-main/) while keeping CHANGELOG.md separate.

### Keylogger Report
No .log file is present in setup/keylogger/Windows/logs/; the folder currently contains only .gitkeep.
Because no session log exists yet, keystrokes could not be reconstructed or compared against the initial commit.
The root keylogger/Windows/logs/ folder likewise contains only .gitkeep.
Build and run the keylogger under setup/keylogger/Windows/ before future commits to populate session logs for comparison.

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
