# PickupSafe — Implementation Plan

## 1. Goal

**App Name:** PickupSafe (`pickup_safe`, package ID `com.example.pickup_safe`)

**Statement:** Communities need practical guidance to handle an emergency child pickup plan before and during an incident. This solution organizes essential safety information and response steps so users can act more confidently.

**Outcome:** Opening PickupSafe gives parents, guardians, and school/community coordinators immediate, offline-first access to:
- A readiness dashboard showing overall preparedness and an instant **Incident Mode** launcher.
- A roster of children and their authorized pickup contacts with shared verification codewords and medical/gate notes.
- Actionable **Before Incident** preparation checklists and **During Incident** step-by-step response guides.
- Primary and backup pickup/reunification sites with clear arrival instructions.
- A timestamped handoff/drill log and a copyable plain-text emergency summary — all stored locally on the device with no login required.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation (`NavigationBar` — 5 tabs)
| Index | Label | Icon | Screen |
|---|---|---|---|
| 0 | Home | `Icons.shield_outlined` / `Icons.shield` | `HomeScreen` |
| 1 | People | `Icons.groups_outlined` / `Icons.groups` | `PeopleScreen` |
| 2 | Plan | `Icons.checklist_outlined` / `Icons.checklist` | `PlanScreen` |
| 3 | Sites | `Icons.location_on_outlined` / `Icons.location_on` | `SitesScreen` |
| 4 | Logs | `Icons.history_outlined` / `Icons.history` | `LogsScreen` |

### Screens (one line each)
- **`HomeScreen`** — Readiness score dashboard with active-incident alert banner, quick actions, plan stats, and next drill reminder.
- **`PeopleScreen`** — Segmented directory of registered children and authorized pickup contacts with search and verification badges.
- **`ChildFormScreen`** — Modal/route form to create, edit, or delete a child profile (grade, school/room, gate, allergies, authorized pickups).
- **`ContactFormScreen`** — Modal/route form to create, edit, or delete an authorized pickup contact (relationship, phone, priority, codeword, ID note).
- **`PlanScreen`** — Interactive **Before Incident** and **During Incident** checklists with progress bars, step details, timestamps, and custom step entry.
- **`SitesScreen`** — List of primary and backup pickup/reunification locations showing address, gate directions, parking notes, and site contact.
- **`SiteFormScreen`** — Modal/route form to create, edit, or delete a pickup or reunification site.
- **`LogsScreen`** — Timestamped log of real pickups and practice drills (child, pickup person, codeword check, status, notes) with quick add.
- **`IncidentModeScreen`** — High-contrast emergency action screen bundling urgent pickup steps, verification codewords, key contacts, and primary site details.
- **`SettingsSheet`** — Bottom sheet for Light/Dark/System theme mode, emergency plan text export/copy, and load/reset sample data.

---

## 3. Data Model & Offline-First Persistence

### Persistence Approach
- **Storage engine:** `shared_preferences` storing versioned JSON documents behind a `LocalStorageService` interface and `PickupPlanRepository`.
- **Why `shared_preferences`:** Works identically offline on **Android and Chrome Web** (`--web-port=8080`) with zero native/WASM configuration, fast startup, and clean unit testing via `SharedPreferences.setMockInitialValues({})`.
- **Offline-first & no auth:** App boots directly into the dashboard with realistic starter sample data (clearly labeled as sample data, editable or resettable anytime). All mutations persist immediately to local storage.
- **Schema key:** `pickupsafe_state_v1` (with `schemaVersion: 1` for safe future migrations).

### Core Entities (`lib/models/`)
- **`ChildProfile`**
  - `id: String`, `name: String`, `ageOrGrade: String`, `schoolOrGroup: String`, `roomOrGate: String`, `medicalNotes: String`, `authorizedContactIds: List<String>`, `updatedAt: DateTime`
- **`AuthorizedContact`**
  - `id: String`, `name: String`, `relationship: String`, `phone: String`, `verificationCode: String`, `priority: ContactPriority` (`primary` | `backup` | `emergencyOnly`), `requiresPhotoId: bool`, `notes: String`
- **`ChecklistItem`**
  - `id: String`, `phase: PlanPhase` (`before` | `during`), `title: String`, `guidance: String`, `category: String`, `isCompleted: bool`, `isCustom: bool`, `order: int`, `completedAt: DateTime?`
- **`PickupSite`**
  - `id: String`, `name: String`, `type: SiteType` (`primaryGate` | `backupReunification` | `neighborhoodSafeSpot` | `medicalShelter`), `address: String`, `directions: String`, `contactPhone: String`, `isPrimary: bool`
- **`HandoffLogEntry`**
  - `id: String`, `childId: String`, `childName: String`, `contactId: String?`, `pickedUpByName: String`, `siteName: String`, `codeVerified: bool`, `idVerified: bool`, `isDrill: bool`, `timestamp: DateTime`, `notes: String`
- **`PickupPlanState`**
  - `schemaVersion: int`, `themeMode: String`, `incidentModeActive: bool`, `nextDrillDate: DateTime?`, `children: List<ChildProfile>`, `contacts: List<AuthorizedContact>`, `checklist: List<ChecklistItem>`, `sites: List<PickupSite>`, `logs: List<HandoffLogEntry>`
- **Derived Readiness Score:** Weighted percentage computed in `PickupPlanController`:
  - At least 1 child + 2 authorized contacts with codewords (30%)
  - Primary + backup pickup site configured (20%)
  - Before-incident checklist completion rate (35%)
  - Recent drill/handoff logged (15%)

### Dependencies (`Source-Code/pubspec.yaml`)
- `flutter` (SDK)
- `shared_preferences` (offline local JSON persistence on Android & Web)
- `intl` (clean date/time formatting)
- Dev: `flutter_test`, `flutter_lints`

*(Minimal dependency footprint; state management uses Flutter's built-in `ChangeNotifier` + `ListenableBuilder` / `InheritedNotifier` so there is zero boilerplate bloat.)*

---

## 4. Theme & `lib/` File Structure

### Material 3 Theme (Light + Dark)
- **Design direction:** Calm, trustworthy safety utility — clear hierarchy, generous tap targets (48dp+), high legibility under stress.
- **Seed & semantic colors:**
  - Primary: Deep Safety Teal (`#0F6E6E`) — calm preparedness and guidance
  - Secondary: Warm Slate Blue (`#3B5B7C`) — contacts and logistics
  - Incident / Urgent accent: Alert Amber-Red (`#B42318` in light, `#F97066` in dark) — reserved exclusively for active Incident Mode and critical warnings
  - Verified / Ready accent: Forest Green (`#1B7F4D` in light, `#5AD492` in dark)
- **Typography:** Clean sans-serif Material 3 `TextTheme` with strong display numbers for readiness score and codewords (monospace accent for verification codewords).
- **Support:** Full `ThemeMode.light`, `ThemeMode.dark`, and `ThemeMode.system`, switchable in `SettingsSheet` and persisted locally.

### Folder-by-Folder Structure (`Source-Code/lib/`)
```text
Source-Code/lib/
├── main.dart                          # App entry point, initializes storage + controller
├── app.dart                           # MaterialApp (M3 light/dark theme), AppShell scope
├── core/
│   ├── theme/
│   │   ├── app_theme.dart             # Light & dark ThemeData + semantic color extension
│   │   └── app_spacing.dart           # Spacing, radius, and breakpoint constants
│   ├── utils/
│   │   ├── date_formatters.dart       # IST/local timestamp & relative date helpers
│   │   └── plan_exporter.dart         # Plain-text emergency summary builder
│   └── widgets/
│       ├── empty_state_view.dart      # Reusable empty state with icon + CTA
│       ├── section_header.dart        # Consistent card/section title row
│       └── status_badge.dart          # Priority, verified, and phase pill chips
├── models/
│   ├── authorized_contact.dart        # AuthorizedContact & ContactPriority enum
│   ├── checklist_item.dart            # ChecklistItem & PlanPhase enum
│   ├── child_profile.dart             # ChildProfile model
│   ├── handoff_log_entry.dart         # HandoffLogEntry model
│   ├── pickup_plan_state.dart         # Aggregate state + JSON serialization + readiness calc
│   └── pickup_site.dart               # PickupSite & SiteType enum
├── data/
│   ├── local_storage_service.dart     # SharedPreferences read/write wrapper
│   ├── pickup_plan_repository.dart    # Load/save/reset API over LocalStorageService
│   └── sample_seed_data.dart          # Realistic community starter plan (editable/resettable)
├── state/
│   ├── pickup_plan_controller.dart    # ChangeNotifier managing state, CRUD, filters, theme
│   └── plan_scope.dart                # InheritedNotifier exposing controller cleanly
├── navigation/
│   └── app_shell.dart                 # Responsive Scaffold + Material 3 NavigationBar
├── features/
│   ├── home/
│   │   ├── home_screen.dart           # Readiness dashboard + Incident Mode toggle + quick actions
│   │   └── widgets/
│   │       ├── readiness_card.dart    # Circular/linear readiness gauge + breakdown
│   │       └── incident_banner.dart   # Urgent action banner for active/standby incident mode
│   ├── people/
│   │   ├── people_screen.dart         # Segmented Children / Contacts list with search
│   │   ├── child_form_screen.dart     # Create/edit/delete child profile
│   │   ├── contact_form_screen.dart   # Create/edit/delete authorized pickup contact
│   │   └── widgets/
│   │       ├── child_card.dart        # Child summary card with medical & pickup count pills
│   │       └── contact_card.dart      # Contact card with priority badge & codeword toggle
│   ├── plan/
│   │   ├── plan_screen.dart           # Before / During incident checklist tabs
│   │   └── widgets/
│   │       ├── checklist_tile.dart    # Expandable checkable guidance step with timestamp
│   │       └── add_step_sheet.dart    # Quick modal to add custom checklist item
│   ├── sites/
│   │   ├── sites_screen.dart          # Primary & backup reunification sites
│   │   ├── site_form_screen.dart      # Create/edit/delete pickup site
│   │   └── widgets/
│   │       └── site_card.dart         # Site card with primary badge, directions & phone
│   ├── logs/
│   │   ├── logs_screen.dart           # Chronological pickup & drill handoff log
│   │   └── widgets/
│   │       ├── add_log_sheet.dart     # Log a handoff/drill with codeword & ID verification
│   │       └── log_entry_card.dart    # Handoff log item card
│   ├── incident/
│   │   └── incident_mode_screen.dart  # High-contrast full-screen emergency pickup guide
│   └── settings/
│       └── settings_sheet.dart        # Theme selector, plain-text plan copy, sample data reset
└── test/                              # (at Source-Code/test/)
    ├── models/pickup_plan_state_test.dart
    ├── state/pickup_plan_controller_test.dart
    └── widget/app_smoke_test.dart
```

---

## 5. Milestones (M1 – M6)

Each milestone is a working, testable, commit-ready increment that produces one screenshot in `assets/screenshots/`.

| Milestone | Scope / Deliverable | Key Files | Screenshot | Verification |
|---|---|---|---|---|
| **M1** | App shell, Material 3 light/dark theme, models, `shared_preferences` persistence, seed data, `PickupPlanController`, bottom `NavigationBar`, and **Home Readiness Dashboard** (with Incident Mode banner & quick actions). Stub views for tabs 1–4 so navigation works cleanly. | `main.dart`, `app.dart`, `core/`, `models/`, `data/`, `state/`, `navigation/app_shell.dart`, `features/home/` | `assets/screenshots/01-home-dashboard.png` | `flutter analyze` (0 errors) + unit tests for JSON serialization & readiness score + widget smoke test |
| **M2** | **People roster:** Full Children & Authorized Pickup Contacts CRUD, search filter, medical/gate notes, verification codeword reveal/hide toggle, and linking contacts to children. | `features/people/` | `assets/screenshots/02-people-roster.png` | `flutter analyze` + controller CRUD tests + People screen widget test |
| **M3** | **Before & During Incident Plan:** Interactive segmented checklists, expandable practical guidance, completion timestamps, reset progress for new drills, and custom step creation. | `features/plan/` | `assets/screenshots/03-incident-plan.png` | `flutter analyze` + checklist toggle/reset/add tests + Plan screen widget test |
| **M4** | **Pickup Sites & Reunification Zones:** Primary gate, backup reunification site, safe house/shelter cards, primary toggle, address/directions/phone CRUD. | `features/sites/` | `assets/screenshots/04-pickup-sites.png` | `flutter analyze` + site CRUD & single-primary invariant tests + Sites widget test |
| **M5** | **Handoff Log & Incident Mode:** Log real or drill pickups with codeword/ID checkmarks, filter Drill vs. Incident entries, and launch the high-contrast `IncidentModeScreen` with urgent steps, codewords, contacts, and primary site. | `features/logs/`, `features/incident/` | `assets/screenshots/05-logs-and-incident-mode.png` | `flutter analyze` + log creation/filtering tests + Incident Mode navigation widget test |
| **M6** | **Dark Theme, Settings, Export & Polish:** Theme mode switcher (Light/Dark/System persisted), plain-text Emergency Plan copy/preview, sample-data reset with confirmation, responsive layout polish for phone & web, full test pass. | `features/settings/`, `core/utils/plan_exporter.dart`, polish across views | `assets/screenshots/06-dark-theme-and-settings.png` | `flutter analyze` (0 errors, 0 warnings if possible) + full `flutter test` suite + release readiness review |

### Commit Plan Alignment
- Step 1 (baseline) — 2 commits *(done: `4f31f89`, `cfb7501`)*
- Step 2 (this plan) — 2 commits
- Step 3 (scaffold + `lib/` skeleton) — 2 commits
- Step 4 (M1 … M6) — 12 commits (2 per milestone)
- Step 5 (release build APK/AAB + final report) — 2 commits
- **Total:** **20 commits** and **6 screenshots** (no padding/empty commits).

---

## 6. Verification Strategy (Every Milestone)

After each milestone `M1 … M6`, run from `Source-Code/`:
1. `flutter analyze` — must exit `0` with **0 errors**.
2. `flutter test` — all unit and widget tests must pass (real output pasted).
3. Launch app on Chrome (`flutter run -d chrome --web-port=8080`), inspect UI visually, and capture `assets/screenshots/NN-short-name.png`.
4. List changed files, ask `"Commit these files?"`, and on confirmation commit via the `commit-progression-changelog-builder` workflow (primary commit + `docs(changelog)` commit referencing the screenshot + push to `origin`).

---

## 7. Risks & Open Questions

1. **Missing `python` on this machine:** `update_changelog.py` cannot be invoked until Python is installed; changelog entries will be updated directly following the exact same format.
2. **`adb` not on `PATH` / no device attached:** `adb.exe` exists at `C:\Users\ASUS\AppData\Local\Android\Sdk\platform-tools\adb.exe`, but no device/emulator is connected. Development screenshots will be captured from Chrome (`--web-port=8080`).
3. **Unencrypted local storage:** `shared_preferences` JSON is convenient and cross-platform (Android + Web), but is **not encrypted at rest**. Sample data should remain fictional; if real medical/child records are stored in production, add encrypted storage (`flutter_secure_storage` / encrypted SQLite).
4. **No live phone/SMS/map permissions:** To keep the app offline-first and lightweight, phone numbers and addresses offer tap-to-copy rather than requiring `CALL_PHONE` or location permissions. (Can add `url_launcher` later if requested.)
5. **Single-device plan (no cloud sync):** Sharing a plan with another parent or coordinator currently uses the copyable plain-text Emergency Summary in Settings (M6). Multi-device sync is out of scope for v1.
6. **Pre-existing duplicate template folders:** Step 1 committed duplicate root `.agents/`, `keylogger/`, `Common-Template` gitlink, and `Common-Template-main/` copies alongside `setup/`. We will leave them untouched unless you ask to clean them up.
7. **Open question — Package org & app icon/branding:** Using default `com.example.pickup_safe` and Material 3 vector icons unless you specify a custom org ID or branding colors before Step 3.
8. **Open question — Keylogger status:** `setup/keylogger/Windows/` currently has no built executable or `.log` files yet; Step 5 will run `check.ps1` and report its real status.
