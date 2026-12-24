import 'package:material_ui/material_ui.dart';

/// Colors of the app icon: night indigo surfaces, turquoise for the main
/// color and amber as the second one. The light theme uses darker versions so
/// text in these colors stays readable on a light background.
abstract final class AppTheme {
  static const _turquoise = Color(0xFF35D0C4);

  static final ThemeData light = _build(
    ColorScheme.fromSeed(seedColor: _turquoise).copyWith(
      primary: const Color(0xFF086E67),
      secondaryContainer: const Color(0xFFD9DFFB),
      onSecondaryContainer: const Color(0xFF171D4B),
      onPrimary: Colors.white,
      tertiary: const Color(0xFF8F5B00),
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFFFE3AE),
      onTertiaryContainer: const Color(0xFF2E1D00),
      surface: const Color(0xFFF4F8FA),
      onSurface: const Color(0xFF141B33),
      onSurfaceVariant: const Color(0xFF46506B),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFEEF4F6),
      surfaceContainer: const Color(0xFFE8F0F3),
      surfaceContainerHigh: const Color(0xFFE2ECEF),
      surfaceContainerHighest: const Color(0xFFDCE8EC),
    ),
  );

  static final ThemeData dark = _build(
    ColorScheme.fromSeed(
      seedColor: _turquoise,
      brightness: Brightness.dark,
    ).copyWith(
      secondaryContainer: const Color(0xFF323C7A),
      onSecondaryContainer: Colors.white,
      primary: const Color(0xFF5FE0D4),
      onPrimary: const Color(0xFF00332F),
      tertiary: const Color(0xFFFFC145),
      onTertiary: const Color(0xFF3F2A00),
      tertiaryContainer: const Color(0xFF5B4100),
      onTertiaryContainer: const Color(0xFFFFE3AE),
      surface: const Color(0xFF0F1433),
      onSurface: const Color(0xFFE6EAF5),
      onSurfaceVariant: const Color(0xFFB9C1DC),
      surfaceContainerLowest: const Color(0xFF0A0E26),
      surfaceContainerLow: const Color(0xFF151B3D),
      surfaceContainer: const Color(0xFF192044),
      surfaceContainerHigh: const Color(0xFF1E264D),
      surfaceContainerHighest: const Color(0xFF242D57),
    ),
  );

  /// Body text and labels. A road-sign style typeface, bundled as a Latin
  /// subset (`assets/fonts/`).
  static const bodyFont = 'Barlow';

  /// Titles and big numbers; narrow, so long country names fit.
  static const titleFont = 'BarlowSemiCondensed';

  /// Corner radius of cards and other large surfaces.
  static const double cardRadius = 20;

  /// Corner radius of buttons, options and fields.
  static const double controlRadius = 14;

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(colorScheme: scheme, fontFamily: bodyFont);
    final text = _textTheme(base.textTheme);
    final control = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(controlRadius),
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 12);
    final buttonText = text.titleMedium;
    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineSmall?.copyWith(color: scheme.onSurface),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: control,
          padding: buttonPadding,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: control,
          padding: buttonPadding,
          textStyle: buttonText,
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: control, textStyle: buttonText),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(shape: control),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      chipTheme: ChipThemeData(
        // Selection inverts the chip, so it does not rely on hue; without a
        // check mark, chips keep their width when picked.
        showCheckmark: false,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        labelStyle: text.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
          shape: WidgetStatePropertyAll(control),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant),
          ),
          backgroundColor: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.surface,
          ),
          foregroundColor: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: text.titleMedium?.copyWith(color: scheme.onSurface),
        subtitleTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        titleTextStyle: text.headlineSmall?.copyWith(color: scheme.onSurface),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(cardRadius)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: control,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }

  static TextTheme _textTheme(TextTheme base) {
    TextStyle? title(TextStyle? style, double size) => style?.copyWith(
      fontFamily: titleFont,
      fontWeight: FontWeight.w700,
      fontSize: size,
      letterSpacing: 0,
      height: 1.12,
    );
    TextStyle? body(TextStyle? style, FontWeight weight) =>
        style?.copyWith(fontWeight: weight, letterSpacing: 0);
    return base.copyWith(
      displayLarge: title(base.displayLarge, 88),
      displayMedium: title(base.displayMedium, 60),
      displaySmall: title(base.displaySmall, 44),
      headlineLarge: title(base.headlineLarge, 36),
      headlineMedium: title(base.headlineMedium, 30),
      headlineSmall: title(base.headlineSmall, 25),
      titleLarge: title(base.titleLarge, 22),
      titleMedium: body(base.titleMedium, FontWeight.w600),
      titleSmall: body(base.titleSmall, FontWeight.w600),
      bodyLarge: body(base.bodyLarge, FontWeight.w400),
      bodyMedium: body(base.bodyMedium, FontWeight.w400),
      bodySmall: body(base.bodySmall, FontWeight.w400),
      labelLarge: body(base.labelLarge, FontWeight.w600),
      labelMedium: body(base.labelMedium, FontWeight.w500),
      labelSmall: body(base.labelSmall, FontWeight.w500),
    );
  }
}
