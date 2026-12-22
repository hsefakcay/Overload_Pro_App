import 'package:material_ui/material_ui.dart';

/// Every icon the app uses, by meaning.
///
/// Icons come from the Phosphor icon font (MIT, bundled in
/// assets/fonts/Phosphor): regular weight, filled variants for selected
/// states. Code points are taken from phosphor-icons/core. Widgets use these
/// names instead of a concrete icon set, so the set can be swapped in one
/// place.
abstract final class AppIcons {
  static const _regularFont = 'PhosphorRegular';
  static const _fillFont = 'PhosphorFill';
  static const _boldFont = 'PhosphorBold';

  // Navigation
  /// Phosphor `barbell` (regular).
  static const IconData workout = IconData(0xe0b6, fontFamily: _regularFont);

  /// Phosphor `barbell` (fill).
  static const IconData workoutSelected = IconData(
    0xe0b6,
    fontFamily: _fillFont,
  );

  /// Phosphor `clockCounterClockwise` (regular).
  static const IconData history = IconData(0xe1a0, fontFamily: _regularFont);

  /// Phosphor `clockCounterClockwise` (fill).
  static const IconData historySelected = IconData(
    0xe1a0,
    fontFamily: _fillFont,
  );

  /// Phosphor `user` (regular).
  static const IconData profile = IconData(0xe4c2, fontFamily: _regularFont);

  /// Phosphor `user` (fill).
  static const IconData profileSelected = IconData(
    0xe4c2,
    fontFamily: _fillFont,
  );

  // Actions
  /// Phosphor `plus` (bold).
  static const IconData add = IconData(0xe3d4, fontFamily: _boldFont);

  /// Phosphor `pencilSimple` (regular).
  static const IconData edit = IconData(0xe3b4, fontFamily: _regularFont);

  /// Phosphor `trash` (regular).
  static const IconData delete = IconData(0xe4a6, fontFamily: _regularFont);

  /// Phosphor `magnifyingGlass` (regular).
  static const IconData search = IconData(0xe30c, fontFamily: _regularFont);

  /// Phosphor `x` (regular).
  static const IconData clear = IconData(0xe4f6, fontFamily: _regularFont);

  /// Phosphor `caretRight` (regular).
  static const IconData chevronRight = IconData(
    0xe13a,
    fontFamily: _regularFont,
  );

  /// Phosphor `caretDown` (regular).
  static const IconData dropdown = IconData(0xe136, fontFamily: _regularFont);

  // Content
  /// Phosphor `barbell` (regular).
  static const IconData exercise = IconData(0xe0b6, fontFamily: _regularFont);

  /// Phosphor `trophy` (regular).
  static const IconData record = IconData(0xe67e, fontFamily: _regularFont);

  /// Phosphor `trophy` (fill).
  static const IconData recordSelected = IconData(
    0xe67e,
    fontFamily: _fillFont,
  );

  /// Phosphor `arrowsClockwise` (regular).
  static const IconData lastSession = IconData(
    0xe094,
    fontFamily: _regularFont,
  );

  /// Phosphor `repeat` (regular).
  static const IconData reps = IconData(0xe3f6, fontFamily: _regularFont);

  /// Phosphor `squaresFour` (regular).
  static const IconData category = IconData(0xe464, fontFamily: _regularFont);

  /// Phosphor `calendarBlank` (regular).
  static const IconData calendar = IconData(0xe10a, fontFamily: _regularFont);

  /// Phosphor `scales` (regular).
  static const IconData weight = IconData(0xe750, fontFamily: _regularFont);

  /// Phosphor `target` (regular).
  static const IconData targetWeight = IconData(
    0xe47c,
    fontFamily: _regularFont,
  );

  /// Phosphor `ruler` (regular).
  static const IconData height = IconData(0xe6b8, fontFamily: _regularFont);

  /// Phosphor `heartbeat` (regular).
  static const IconData bmi = IconData(0xe2ac, fontFamily: _regularFont);

  /// Phosphor `chartBar` (regular).
  static const IconData statistics = IconData(0xe150, fontFamily: _regularFont);

  /// Phosphor `chartLine` (regular).
  static const IconData chart = IconData(0xe154, fontFamily: _regularFont);

  /// Phosphor `arrowUp` (regular).
  static const IconData increase = IconData(0xe08e, fontFamily: _regularFont);

  /// Phosphor `arrowDown` (regular).
  static const IconData decrease = IconData(0xe03e, fontFamily: _regularFont);

  /// Phosphor `trendUp` (regular).
  static const IconData trendUp = IconData(0xe4ae, fontFamily: _regularFont);

  /// Phosphor `trendDown` (regular).
  static const IconData trendDown = IconData(0xe4ac, fontFamily: _regularFont);

  /// Phosphor `star` (fill).
  static const IconData star = IconData(0xe46a, fontFamily: _fillFont);

  /// Phosphor `sun` (regular).
  static const IconData lightMode = IconData(0xe472, fontFamily: _regularFont);

  /// Phosphor `moon` (regular).
  static const IconData darkMode = IconData(0xe330, fontFamily: _regularFont);

  /// Phosphor `shieldCheck` (regular).
  static const IconData privacy = IconData(0xe40c, fontFamily: _regularFont);
}
