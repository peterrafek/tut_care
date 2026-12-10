import 'package:flutter/material.dart';

import 'tc_colors.dart';
import 'tc_typography.dart';

/// Builds the app [ThemeData] from the Figma tokens.
///
/// Four combinations exist in Figma (EN/AR × Light/Dark). Colours come from
/// [TcColors]; the typeface and line heights come from the locale through
/// [TcTextStyles]. Both are attached as theme extensions so widgets read
/// them with `context.tcColors` / `context.tcText`.
abstract final class TcTheme {
  static ThemeData light({required bool isArabic}) =>
      _build(TcColors.light, Brightness.light, isArabic);

  static ThemeData dark({required bool isArabic}) =>
      _build(TcColors.dark, Brightness.dark, isArabic);

  static ThemeData _build(TcColors c, Brightness brightness, bool isArabic) {
    final text = TcTextStyles.forLocale(isArabic: isArabic);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.bgBrand,
      onPrimary: c.textOnBrand,
      primaryContainer: c.bgBrandSubtle,
      onPrimaryContainer: c.textBrand,
      secondary: c.bgAccent,
      onSecondary: c.textOnBrand,
      error: c.bgDanger,
      onError: c.textOnDanger,
      errorContainer: c.bgDangerSubtle,
      onErrorContainer: c.textDanger,
      surface: c.bgCanvas,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.bgCanvas,
      surfaceContainerLow: c.bgSurface,
      surfaceContainer: c.bgSurface,
      surfaceContainerHigh: c.bgSurfaceRaised,
      surfaceContainerHighest: c.bgSurfaceSunken,
      outline: c.borderDefault,
      outlineVariant: c.borderSubtle,
      shadow: c.shadow,
      scrim: c.bgOverlay,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: isArabic ? TcFonts.arabic : TcFonts.english,
      textTheme: text.toTextTheme(c.textPrimary, c.textSecondary),
      scaffoldBackgroundColor: c.bgCanvas,
      canvasColor: c.bgCanvas,
      extensions: <ThemeExtension<dynamic>>[c, text],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: c.bgCanvas,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      dividerTheme: DividerThemeData(
        color: c.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.textBrand,
        selectionHandleColor: c.textBrand,
        selectionColor: c.bgAccent.withValues(alpha: 0.3),
      ),
    );
  }
}
