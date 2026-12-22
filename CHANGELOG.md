# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- GitHub Actions CI (format, analyze, test) and pull request template.
- Project roadmap and contributor guide.
- Bundled exercise images with an icon fallback.
- Exercise picker grouped by muscle, with search and chip filters.
- History grouped by exercise, with a detail page per exercise: sets by
  day, record highlighted, tap to edit, swipe to delete with undo.
- Set page opened straight from the add button, prefilled from the last
  set and showing the record.
- Volt colour palette, plate logo as app icon and native launch screen.
- Turkish and English for every string, locale-aware dates and numbers.
- README with screenshots.
- Progress chart shows the top set of each day; its tooltip stays on the
  tapped point, and the highest and lowest cards show weight × reps, set
  type and date.

### Changed
- Flutter 3.50.4 with `material_ui`; Android and iOS projects migrated.
- Permanent app id `com.hsefakcay.overloadpro`; app name Overload Pro.
- Material 3 navigation bar with full-width tap targets; tabs keep their
  state.
- Phosphor icons and Plus Jakarta Sans font; app opens in dark mode.
- iOS plugins resolved with Swift Package Manager instead of CocoaPods.
- Requires Dart 3.14 and Flutter 3.50; code formatted in the tall style.

### Fixed
- Profile edits other than weight were lost after saving.
- Decimal input with a comma (`60,5`) was rejected.
- White flash on app start.
- Undo snack bar stayed on screen until tapped.
- Last workout details on the progress page showed the oldest set.

### Removed
- Flutter splash screen, replaced by the native launch screen.
