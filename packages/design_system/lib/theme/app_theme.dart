import 'package:material_ui/material_ui.dart';

import 'tokens.g.dart';

/// Builds the Material 3 Expressive themes from the shared design tokens (packages/design-tokens).
///
/// Brand colours are fixed (no wallpaper-based dynamic colour) so BIGSHOR looks the same on every phone.
abstract final class AppTheme {
  /// The bundled variable font. Its width axis gives headlines their wide, heavy look.
  static const fontFamily = 'packages/bigshor_design_system/RobotoFlex';

  static ThemeData light({bool highContrast = false}) => _build((const _Palette(
        brightness: Brightness.light,
        background: BsLightColors.background,
        surface: BsLightColors.surface,
        primary: BsLightColors.primary,
        onPrimary: BsLightColors.onPrimary,
        primaryContainer: BsLightColors.primaryContainer,
        onPrimaryContainer: BsLightColors.onPrimaryContainer,
        accent: BsLightColors.accent,
        onAccent: BsLightColors.onAccent,
        accentContainer: BsLightColors.accentContainer,
        onAccentContainer: BsLightColors.onAccentContainer,
        highlight: BsLightColors.highlight,
        onHighlight: BsLightColors.onHighlight,
        text: BsLightColors.textPrimary,
        textSecondary: BsLightColors.textSecondary,
        border: BsLightColors.border,
        error: BsLightColors.error,
      )).contrast(highContrast));

  static ThemeData dark({bool highContrast = false}) => _build((const _Palette(
        brightness: Brightness.dark,
        background: BsDarkColors.background,
        surface: BsDarkColors.surface,
        primary: BsDarkColors.primary,
        onPrimary: BsDarkColors.onPrimary,
        primaryContainer: BsDarkColors.primaryContainer,
        onPrimaryContainer: BsDarkColors.onPrimaryContainer,
        accent: BsDarkColors.accent,
        onAccent: BsDarkColors.onAccent,
        accentContainer: BsDarkColors.accentContainer,
        onAccentContainer: BsDarkColors.onAccentContainer,
        highlight: BsDarkColors.highlight,
        onHighlight: BsDarkColors.onHighlight,
        text: BsDarkColors.textPrimary,
        textSecondary: BsDarkColors.textSecondary,
        border: BsDarkColors.border,
        error: BsDarkColors.error,
      )).contrast(highContrast));

  /// Wide, heavy display style. Use for event names, greetings and big numbers.
  static TextStyle display(double size, {Color? color, double width = BsFontWidth.display}) => TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        fontWeight: FontWeight.w800,
        height: 1.05,
        letterSpacing: -0.02 * size,
        color: color,
        fontVariations: [FontVariation.width(width), const FontVariation.weight(820)],
      );

  static ThemeData _build(_Palette p) {
    final scheme = ColorScheme(
      brightness: p.brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.primaryContainer,
      onPrimaryContainer: p.onPrimaryContainer,
      secondary: p.accent,
      onSecondary: p.onAccent,
      secondaryContainer: p.accentContainer,
      onSecondaryContainer: p.onAccentContainer,
      tertiary: p.highlight,
      onTertiary: p.onHighlight,
      error: p.error,
      onError: p.onPrimary,
      surface: p.background,
      onSurface: p.text,
      surfaceContainerLow: p.surface,
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.surface,
      surfaceContainerHighest: p.surface,
      onSurfaceVariant: p.textSecondary,
      outline: p.border,
      outlineVariant: p.border,
    );

    final text = TextTheme(
      displaySmall: display(BsFontSize.display),
      headlineSmall: display(BsFontSize.headline),
      titleLarge: const TextStyle(fontSize: BsFontSize.title, fontWeight: FontWeight.w700),
      titleMedium: const TextStyle(fontSize: BsFontSize.bodyLarge, fontWeight: FontWeight.w700),
      bodyLarge: const TextStyle(fontSize: BsFontSize.bodyLarge, height: 1.45),
      bodyMedium: const TextStyle(fontSize: BsFontSize.body, height: 1.45),
      bodySmall: const TextStyle(fontSize: BsFontSize.caption),
      labelLarge: const TextStyle(fontSize: BsFontSize.body, fontWeight: FontWeight.w700),
      labelMedium: const TextStyle(fontSize: BsFontSize.label, fontWeight: FontWeight.w600),
    ).apply(fontFamily: fontFamily, bodyColor: p.text, displayColor: p.text);

    const pill = StadiumBorder();
    final card = RoundedRectangleBorder(borderRadius: BorderRadius.circular(BsRadius.card));
    // Buttons are pills at rest and morph to a rounded square while pressed.
    final buttonShape = WidgetStateProperty.resolveWith<OutlinedBorder>((states) => states.contains(WidgetState.pressed)
        ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(BsRadius.buttonPressed))
        : pill);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: text,
      scaffoldBackgroundColor: p.background,
      cardTheme: CardThemeData(color: p.surface, elevation: 0, shape: card, margin: EdgeInsets.zero),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: p.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: display(22, color: p.text),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        indicatorColor: p.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(text.labelMedium),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: p.background,
        indicatorColor: p.primaryContainer,
        selectedIconTheme: IconThemeData(color: p.onPrimaryContainer),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? p.border : p.accent),
          foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? p.textSecondary : p.onAccent),
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(52)),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(style: ButtonStyle(shape: buttonShape)),
      textButtonTheme: TextButtonThemeData(style: ButtonStyle(shape: buttonShape)),
      elevatedButtonTheme: const ElevatedButtonThemeData(variant: StyleVariant.material3Expressive),
      iconButtonTheme: const IconButtonThemeData(variant: StyleVariant.material3Expressive),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(BsRadius.field), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BsRadius.field),
          borderSide: BorderSide(color: p.primary, width: 2),
        ),
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(p.surface),
        shape: const WidgetStatePropertyAll(pill),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: BsSpace.lg)),
      ),
      chipTheme: ChipThemeData(
        shape: pill,
        side: BorderSide(color: p.border),
        selectedColor: p.primaryContainer,
        labelStyle: text.labelMedium,
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: ShapeDecoration(shape: pill, color: p.primary),
        labelColor: p.onPrimary,
        unselectedLabelColor: p.text,
        labelStyle: text.labelMedium,
        unselectedLabelStyle: text.labelMedium,
        labelPadding: const EdgeInsets.symmetric(horizontal: BsSpace.lg),
        splashBorderRadius: BorderRadius.circular(BsRadius.chip),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.primaryContainer : null),
          foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.onPrimaryContainer : p.text),
        ),
      ),
      listTileTheme: ListTileThemeData(shape: card),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(BsRadius.field)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.background,
        showDragHandle: true,
        dragHandleColor: p.border,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(BsRadius.sheet))),
      ),
      dialogTheme: DialogThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(BsRadius.sheet))),
      dividerTheme: DividerThemeData(color: p.border, space: 1),
    );
  }
}

class _Palette {
  const _Palette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.accent,
    required this.onAccent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.highlight,
    required this.onHighlight,
    required this.text,
    required this.textSecondary,
    required this.border,
    required this.error,
  });

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color accent;
  final Color onAccent;
  final Color accentContainer;
  final Color onAccentContainer;
  final Color highlight;
  final Color onHighlight;
  final Color text;
  final Color textSecondary;
  final Color border;
  final Color error;

  /// Stronger contrast: pure black and white text, and borders and hints dark enough to see easily.
  _Palette contrast(bool on) {
    if (!on) return this;
    final light = brightness == Brightness.light;
    return _Palette(
      brightness: brightness,
      background: light ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
      surface: light ? const Color(0xFFF2F2F7) : const Color(0xFF16161F),
      primary: light ? const Color(0xFF2318A8) : const Color(0xFFD5D0FF),
      onPrimary: light ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
      primaryContainer: primaryContainer,
      onPrimaryContainer: light ? const Color(0xFF0C0657) : const Color(0xFFFFFFFF),
      accent: light ? const Color(0xFFB3261E) : const Color(0xFFFFB4A8),
      onAccent: light ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
      accentContainer: accentContainer,
      onAccentContainer: light ? const Color(0xFF410002) : const Color(0xFFFFFFFF),
      highlight: highlight,
      onHighlight: onHighlight,
      text: light ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
      textSecondary: light ? const Color(0xFF2E2E3A) : const Color(0xFFE2E2EC),
      border: light ? const Color(0xFF6A6A7A) : const Color(0xFF9A9AAC),
      error: light ? const Color(0xFF9B1C13) : const Color(0xFFFFB4AB),
    );
  }
}
