import 'package:material_ui/material_ui.dart';

import 'tokens.g.dart';

/// Builds Material themes from the shared design tokens (packages/design-tokens).
abstract final class AppTheme {
  static ThemeData light() => _build(
        brightness: Brightness.light,
        background: BsLightColors.background,
        surface: BsLightColors.surface,
        primary: BsLightColors.primary,
        onPrimary: BsLightColors.onPrimary,
        accent: BsLightColors.accent,
        onAccent: BsLightColors.onAccent,
        text: BsLightColors.textPrimary,
        textSecondary: BsLightColors.textSecondary,
        border: BsLightColors.border,
        error: BsLightColors.error,
      );

  static ThemeData dark() => _build(
        brightness: Brightness.dark,
        background: BsDarkColors.background,
        surface: BsDarkColors.surface,
        primary: BsDarkColors.primary,
        onPrimary: BsDarkColors.onPrimary,
        accent: BsDarkColors.accent,
        onAccent: BsDarkColors.onAccent,
        text: BsDarkColors.textPrimary,
        textSecondary: BsDarkColors.textSecondary,
        border: BsDarkColors.border,
        error: BsDarkColors.error,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color primary,
    required Color onPrimary,
    required Color accent,
    required Color onAccent,
    required Color text,
    required Color textSecondary,
    required Color border,
    required Color error,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: accent,
      onSecondary: onAccent,
      error: error,
      onError: onPrimary,
      surface: background,
      onSurface: text,
      surfaceContainerHighest: surface,
      onSurfaceVariant: textSecondary,
      outline: border,
    );
    final cardShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(BsRadius.card));
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: const TextTheme(
        displaySmall: TextStyle(fontSize: BsFontSize.display, fontWeight: FontWeight.w700),
        headlineSmall: TextStyle(fontSize: BsFontSize.headline, fontWeight: FontWeight.w700),
        titleLarge: TextStyle(fontSize: BsFontSize.title, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(fontSize: BsFontSize.bodyLarge),
        bodyMedium: TextStyle(fontSize: BsFontSize.body),
        bodySmall: TextStyle(fontSize: BsFontSize.caption),
      ).apply(bodyColor: text, displayColor: text),
      cardTheme: CardThemeData(color: surface, elevation: 0, shape: cardShape, margin: EdgeInsets.zero),
      appBarTheme: AppBarTheme(backgroundColor: background, foregroundColor: text, elevation: 0, centerTitle: false),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: background, indicatorColor: primary.withValues(alpha: 0.14)),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: onAccent,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(BsRadius.card)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(BsRadius.card)),
        filled: true,
        fillColor: surface,
      ),
      chipTheme: ChipThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(BsRadius.chip))),
      bottomSheetTheme: const BottomSheetThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(BsRadius.sheet))),
      ),
    );
  }
}
