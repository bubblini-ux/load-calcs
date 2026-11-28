# NEC CI Workflow

Flutter Android training application for the **NEC 2023 Curriculum/Competency Instruction (CI)** progression:

`Load Calculations -> Feeders -> Overcurrent Protection -> Grounding -> Final Design Validation`

## Features & Architecture

- **Build-time Staged Releases (`--dart-define=RELEASE_STAGE=1..5`)** via `lib/core/config/release_flags.dart`.
- **Declarative `go_router` Navigation** (`lib/core/router/app_router.dart`) with a persistent 4-tab bottom navigation bar (`Roadmap`, `Labs`, `NEC Lookup`, `Progress`) and nested release/lab/assessment/capstone routes.
- **Offline NEC 2023 Curriculum & Tables**:
  - `assets/data/curriculum_seed.json` with all 5 staged releases, Module IX-A (12 topics), and Modules X-A through X-E.
  - `lib/core/data/nec_tables.dart` with Table 310.16 ampacities, Annex C EMT conduit sizing, Standard OCPD ratings (240.6(A)), Table 250.66 GEC, Table 250.122 EGC, and searchable NEC article references.
- **Interactive Calculation Labs**:
  - **Release 1**: Load Calculations Foundation (`LoadCalcLabScreen`, `LoadCalcEngine` — NEC 220.12, 220.52, Table 220.42, 125% continuous, 3% VD check).
  - **Release 2**: Feeders & Services (`FeederLabScreen`, `FeederEngine` — NEC 215.2, Table 310.16, EMT sizing, voltage drop).
  - **Release 3**: OCPD Module IX-A (`OcpdLabScreen`, `OcpdEngine` — NEC 110.9 kAIC check, 240.6(A), 10-ft & 25-ft tap rules).
  - **Release 4**: Grounding Systems Modules X-A to X-E (`GroundingLabScreen`, `GroundingEngine` — Table 250.66/250.122 & 25-ohm single-rod verification).
  - **Capstone (Stage 5)**: 5-step Integrated Electrical System Design validation (`CapstoneValidationScreen`).

## Staged APK Build Commands

```bash
# Ship Release 1 APK (Load Calculations Foundation unlocked)
flutter build apk --release --dart-define=RELEASE_STAGE=1

# Ship Release 3 APK (Releases 1-3 unlocked)
flutter build apk --release --dart-define=RELEASE_STAGE=3

# Ship Full Capstone APK (All 5 stages unlocked)
flutter build apk --release --dart-define=RELEASE_STAGE=5
```

## Verification

```bash
flutter pub get
flutter analyze
flutter test
```
