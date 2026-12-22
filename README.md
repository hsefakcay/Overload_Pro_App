# Overload Pro

**A fast, offline workout log built around progressive overload.** Pick an exercise, see your record and last set at a glance, and try to beat it today.

[![CI](https://github.com/hsefakcay/Overload_Pro_App/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/hsefakcay/Overload_Pro_App/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS-lightgrey)
![Status](https://img.shields.io/badge/status-in%20development-orange)

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/1_workouts.webp" width="240" alt="Workouts with the record of every exercise"></td>
    <td align="center"><img src="docs/screenshots/2_progress.webp" width="240" alt="Progress chart with the top set of each day"></td>
    <td align="center"><img src="docs/screenshots/3_log_set.webp" width="240" alt="Logging a set, prefilled from the last set"></td>
  </tr>
  <tr>
    <td align="center"><b>Records at a glance</b><br><sub>Best set of every exercise on the home screen</sub></td>
    <td align="center"><b>See the progress</b><br><sub>Top set of each day; tap a point for its details</sub></td>
    <td align="center"><b>Log in seconds</b><br><sub>Prefilled from your last set, record shown above</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/4_history.webp" width="240" alt="History grouped by exercise"></td>
    <td align="center"><img src="docs/screenshots/5_exercise_history.webp" width="240" alt="All sets of one exercise by day"></td>
    <td align="center"><img src="docs/screenshots/6_picker.webp" width="240" alt="Exercise picker grouped by muscle"></td>
  </tr>
  <tr>
    <td align="center"><b>History by exercise</b><br><sub>Last set and when you did it</sub></td>
    <td align="center"><b>Every set, by day</b><br><sub>Tap to edit, swipe to delete with undo</sub></td>
    <td align="center"><b>Find any exercise</b><br><sub>Grouped by muscle, with search and filters</sub></td>
  </tr>
</table>

## Why

Most workout apps are built around routines and social feeds. In the gym the only question that matters is *"what did I do last time, and can I beat it?"* Overload Pro is built around that question and around speed:

- find an exercise in under 5 seconds,
- see the **record** and the **last set** before lifting,
- log a set in **3 taps or fewer**.

## Features

- **Log a set in seconds** – the add button opens the exercise picker; the set page starts from your last set's weight, reps and set type, with the record shown above.
- **Progress chart** – the top set of each training day over time; tap a point to see weight × reps, set type and date. Highest and lowest sets are shown in full below the chart.
- **Exercise library with images** – grouped by muscle, searchable, with chip filters.
- **History by exercise** – one card per exercise with its last set; open it to see every set grouped by day, record highlighted. Tap to edit, swipe to delete with undo.
- **Set types** – warm-up, RIR 1–2, to failure, drop set.
- **Profile & body weight** – weight history, target weight and BMI.
- **Turkish and English** – every string localized, locale-aware dates and decimal input (`60,5` or `60.5`).
- **Dark-first design** – "Volt" palette, Material 3 navigation, Phosphor icons, Plus Jakarta Sans.
- **Private by design** – fully offline. No account, no server, no analytics, no ads. Data never leaves the device.

## Tech stack

| Area | Choice |
| --- | --- |
| Framework | Flutter 3.50 (Dart 3), `material_ui` |
| State management | `flutter_bloc` (Bloc / Cubit) |
| Dependency injection | `get_it` |
| Storage | SQLite (`sqflite`, moving to **Drift** – see roadmap), `shared_preferences` |
| Localization | `gen-l10n` with ARB files (`lib/core/l10n`) |
| Charts | `fl_chart` |
| Quality | `very_good_analysis`, unit and widget tests, GitHub Actions CI |

## Architecture

```
lib/
├── core/       # theme, router, l10n, enums, extensions, shared widgets, pure utils
├── features/   # exercise, workout, history, profile, main – each with domain / data / presentation
└── product/    # database, dependency injection, app init, shared models
```

- Business logic that can be pure Dart is pure Dart and unit tested (grouping, records, decimal parsing, date labels).
- UI talks to blocs, blocs talk to repositories; widgets never touch the database directly.
- Weights are always stored in kilograms; images are bundled assets or files on disk, never database blobs.

## Getting started

Requirements: Flutter **3.50.4** (stable), Xcode for iOS, Android SDK for Android.

```bash
git clone https://github.com/hsefakcay/Overload_Pro_App.git
cd Overload_Pro_App
flutter pub get
flutter run
```

Useful commands:

```bash
flutter analyze                      # must be clean
flutter test                         # unit and widget tests
flutter gen-l10n                     # after editing lib/core/l10n/*.arb
tool/build_exercise_images.sh        # design/exercise_images → assets/exercises/*.webp
tool/update_brand.sh                 # design/brand → app icons and native launch screen
```

## Development workflow

- `main` is protected and always releasable: changes land through pull requests with a green CI run (format, analyze, test).
- One topic per branch (`feature/…`, `fix/…`, `chore/…`, `docs/…`), [Conventional Commits](https://www.conventionalcommits.org/), squash merge.
- Changes are recorded in [CHANGELOG.md](CHANGELOG.md); versions follow Semantic Versioning.

## Roadmap

Planned work and technical decisions live in [ROADMAP.md](ROADMAP.md) (in Turkish). Next up:

1. **Data layer** – migrate to Drift with typed queries, repository interfaces and tested, non-destructive migrations.
2. **Exercise library** – ~150 exercises in Turkish and English, custom exercises with photos.
3. **Logging flow** – ± steppers for weight and reps, multiple sets in a row, record celebration.
4. **Backup** – export and import everything as a single `.zip`.
5. **Release** – Google Play closed test, then production (target: February 2027).

## Privacy

Overload Pro collects no data. Everything is stored locally on the device; backups are files the user exports and keeps.

---

Developed by **Hüseyin Sefa Akçay**.
