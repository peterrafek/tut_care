import 'package:flutter/material.dart';

/// Font families bundled in `pubspec.yaml`.
abstract final class TcFonts {
  static const String english = 'Inter';
  static const String arabic = 'Cairo';
}

/// Text styles from the Figma design system ("03 · Foundations" → Typography).
///
/// English uses Inter (`EN/*` styles); Arabic uses Cairo with ~15% taller
/// line heights (`AR/*` styles). The right set is chosen from the locale in
/// `TcTheme`, so widgets just ask for `context.tcText.bodyLarge` etc.
///
/// Sizes are logical pixels. They are NOT pre-scaled (no `.sp`): user text
/// size is applied once, app-wide, through `MediaQuery.textScaler`.
/// Colours are left unset; widgets apply a [TcColors] token.
@immutable
class TcTextStyles extends ThemeExtension<TcTextStyles> {
  const TcTextStyles({
    required this.display,
    required this.titleLarge,
    required this.titleMedium,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.labelLarge,
    required this.labelMedium,
    required this.caption,
  });

  /// Display — EN 32/40 Bold −0.5 · AR 32/46 Bold.
  final TextStyle display;

  /// Title / Large — EN 24/32 Bold −0.2 · AR 24/37 Bold.
  final TextStyle titleLarge;

  /// Title / Medium — EN 20/28 SemiBold · AR 20/32 SemiBold.
  final TextStyle titleMedium;

  /// Body / Large (default body text) — EN 18/28 · AR 18/32 Regular.
  final TextStyle bodyLarge;

  /// Body / Medium — EN 16/24 · AR 16/28 Regular.
  final TextStyle bodyMedium;

  /// Label / Large (buttons, row titles) — EN 18/24 · AR 18/28 SemiBold.
  final TextStyle labelLarge;

  /// Label / Medium — EN 16/22 · AR 16/25 SemiBold.
  final TextStyle labelMedium;

  /// Caption — EN 14/20 Medium · AR 14/23 SemiBold.
  final TextStyle caption;

  static TcTextStyles forLocale({required bool isArabic}) =>
      isArabic ? arabic : english;

  static final TcTextStyles english = TcTextStyles(
    display: _style(TcFonts.english, 32, 40, FontWeight.w700, -0.5),
    titleLarge: _style(TcFonts.english, 24, 32, FontWeight.w700, -0.2),
    titleMedium: _style(TcFonts.english, 20, 28, FontWeight.w600),
    bodyLarge: _style(TcFonts.english, 18, 28, FontWeight.w400),
    bodyMedium: _style(TcFonts.english, 16, 24, FontWeight.w400),
    labelLarge: _style(TcFonts.english, 18, 24, FontWeight.w600),
    labelMedium: _style(TcFonts.english, 16, 22, FontWeight.w600),
    caption: _style(TcFonts.english, 14, 20, FontWeight.w500),
  );

  static final TcTextStyles arabic = TcTextStyles(
    display: _style(TcFonts.arabic, 32, 46, FontWeight.w700),
    titleLarge: _style(TcFonts.arabic, 24, 37, FontWeight.w700),
    titleMedium: _style(TcFonts.arabic, 20, 32, FontWeight.w600),
    bodyLarge: _style(TcFonts.arabic, 18, 32, FontWeight.w400),
    bodyMedium: _style(TcFonts.arabic, 16, 28, FontWeight.w400),
    labelLarge: _style(TcFonts.arabic, 18, 28, FontWeight.w600),
    labelMedium: _style(TcFonts.arabic, 16, 25, FontWeight.w600),
    caption: _style(TcFonts.arabic, 14, 23, FontWeight.w600),
  );

  static TextStyle _style(
    String family,
    double size,
    double lineHeight,
    FontWeight weight, [
    double letterSpacing = 0,
  ]) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      // Matches Figma, which centres glyphs inside the line box.
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  /// Maps the design styles onto Material's [TextTheme] so stock widgets
  /// (dialogs, snack bars, text fields) pick up the right fonts.
  TextTheme toTextTheme(Color primary, Color secondary) {
    return TextTheme(
      displayLarge: display.copyWith(color: primary),
      headlineMedium: titleLarge.copyWith(color: primary),
      titleLarge: titleLarge.copyWith(color: primary),
      titleMedium: titleMedium.copyWith(color: primary),
      bodyLarge: bodyLarge.copyWith(color: primary),
      bodyMedium: bodyMedium.copyWith(color: primary),
      bodySmall: caption.copyWith(color: secondary),
      labelLarge: labelLarge.copyWith(color: primary),
      labelMedium: labelMedium.copyWith(color: primary),
      labelSmall: caption.copyWith(color: secondary),
    );
  }

  @override
  TcTextStyles copyWith({
    TextStyle? display,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? caption,
  }) {
    return TcTextStyles(
      display: display ?? this.display,
      titleLarge: titleLarge ?? this.titleLarge,
      titleMedium: titleMedium ?? this.titleMedium,
      bodyLarge: bodyLarge ?? this.bodyLarge,
      bodyMedium: bodyMedium ?? this.bodyMedium,
      labelLarge: labelLarge ?? this.labelLarge,
      labelMedium: labelMedium ?? this.labelMedium,
      caption: caption ?? this.caption,
    );
  }

  @override
  TcTextStyles lerp(ThemeExtension<TcTextStyles>? other, double t) {
    if (other is! TcTextStyles) return this;
    TextStyle l(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    return TcTextStyles(
      display: l(display, other.display),
      titleLarge: l(titleLarge, other.titleLarge),
      titleMedium: l(titleMedium, other.titleMedium),
      bodyLarge: l(bodyLarge, other.bodyLarge),
      bodyMedium: l(bodyMedium, other.bodyMedium),
      labelLarge: l(labelLarge, other.labelLarge),
      labelMedium: l(labelMedium, other.labelMedium),
      caption: l(caption, other.caption),
    );
  }
}
