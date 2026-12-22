import 'package:material_ui/material_ui.dart';
import 'package:overload_pro_app/core/constants/app_constants.dart';

/// App-wide light and dark themes.
///
/// Both themes use the "volt" palette (lime on graphite) and the same
/// component styles: flat cards with a hairline border, borderless filled
/// inputs and pill-shaped chips.
@immutable
class AppTheme {
  const AppTheme._();

  /// Brand accent ("volt").
  static const Color volt = Color(0xFFC6F135);

  /// Near-black used for text and primary controls in the light theme.
  static const Color ink = Color(0xFF111214);

  /// Bundled font; supports the full Turkish alphabet.
  static const String fontFamily = 'PlusJakartaSans';

  static const double _radius = AppConstants.radiusL;

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    // Volt palette: lime accent on graphite. In light mode lime is too pale
    // for text, so primary controls are ink with lime content instead.
    final base = ColorScheme.fromSeed(seedColor: volt, brightness: brightness);
    final colors = base.copyWith(
      primary: isDark ? volt : ink,
      onPrimary: isDark ? ink : volt,
      secondary: isDark ? volt : const Color(0xFF5E7A00),
      onSecondary: ink,
      surface: isDark ? const Color(0xFF0E0F11) : const Color(0xFFF5F6F3),
      onSurface: isDark ? const Color(0xFFF2F3F5) : ink,
      onSurfaceVariant: isDark
          ? const Color(0xFF9A9DA6)
          : const Color(0xFF5F636B),
      surfaceContainerLowest: isDark ? const Color(0xFF18191C) : Colors.white,
      surfaceContainerHigh: isDark
          ? const Color(0xFF222428)
          : const Color(0xFFEBEDE8),
      outlineVariant: isDark
          ? const Color(0xFF2A2C30)
          : const Color(0xFFE2E4DF),
    );
    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
    );
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: colors.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colors.surfaceContainerLowest,
        shape: roundedShape.copyWith(
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      listTileTheme: ListTileThemeData(shape: roundedShape),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerHigh,
        hintStyle: TextStyle(color: colors.onSurfaceVariant),
        prefixIconColor: colors.onSurfaceVariant,
        suffixIconColor: colors.onSurfaceVariant,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: 14,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: colors.outlineVariant),
        backgroundColor: colors.surfaceContainerLowest,
        selectedColor: colors.primary,
        checkmarkColor: colors.onPrimary,
        showCheckmark: false,
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
          color: colors.onSurface,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
          color: colors.onPrimary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(
            colors.surfaceContainerLowest,
          ),
          shape: WidgetStatePropertyAll(roundedShape),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingL,
            vertical: AppConstants.paddingM,
          ),
          shape: roundedShape,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 2,
        shape: roundedShape,
      ),
      dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 0,
        backgroundColor: colors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colors.primary,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? colors.onPrimary
                : colors.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? colors.onSurface
                : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
