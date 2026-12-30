import 'package:flutter/material.dart';

/// Semantic colour tokens from the Figma design system
/// ("03 · Foundations" → Colour tokens).
///
/// Names mirror the Figma variables (`color/bg/brand` → [bgBrand]).
/// Values exist for `Theme / Light` and `Theme / Dark`; widgets must read
/// colours through `context.tcColors` and never hardcode hex values.
@immutable
class TcColors extends ThemeExtension<TcColors> {
  const TcColors({
    required this.bgAccent,
    required this.bgBrand,
    required this.bgBrandPressed,
    required this.bgBrandSubtle,
    required this.bgCanvas,
    required this.bgChoice,
    required this.bgChoiceTile,
    required this.bgDanger,
    required this.bgDangerSubtle,
    required this.bgDisabled,
    required this.bgOverlay,
    required this.bgSuccessSubtle,
    required this.bgSurface,
    required this.bgSurfaceRaised,
    required this.bgSurfaceSunken,
    required this.bgWarningSubtle,
    required this.borderChoice,
    required this.borderDanger,
    required this.borderDefault,
    required this.borderFocus,
    required this.borderStrong,
    required this.borderSubtle,
    required this.roleAssistantBg,
    required this.roleAssistantBgPressed,
    required this.roleAssistantBorder,
    required this.roleAssistantSubtle,
    required this.roleAssistantText,
    required this.textBrand,
    required this.textChoiceAccent,
    required this.textDanger,
    required this.textDisabled,
    required this.textOnBrand,
    required this.textOnChoice,
    required this.textOnChoiceMuted,
    required this.textOnDanger,
    required this.textPrimary,
    required this.textSecondary,
    required this.textSuccess,
    required this.textWarning,
    required this.shadow,
  });

  // ── Backgrounds ───────────────────────────────────────────────
  final Color bgAccent;
  final Color bgBrand;
  final Color bgBrandPressed;
  final Color bgBrandSubtle;
  final Color bgCanvas;
  final Color bgChoice;
  final Color bgChoiceTile;
  final Color bgDanger;
  final Color bgDangerSubtle;
  final Color bgDisabled;
  final Color bgOverlay;
  final Color bgSuccessSubtle;
  final Color bgSurface;
  final Color bgSurfaceRaised;
  final Color bgSurfaceSunken;
  final Color bgWarningSubtle;

  // ── Borders ───────────────────────────────────────────────────
  final Color borderChoice;
  final Color borderDanger;
  final Color borderDefault;
  final Color borderFocus;
  final Color borderStrong;
  final Color borderSubtle;

  // ── Role: assistant ───────────────────────────────────────────
  final Color roleAssistantBg;
  final Color roleAssistantBgPressed;
  final Color roleAssistantBorder;
  final Color roleAssistantSubtle;
  final Color roleAssistantText;

  // ── Text ──────────────────────────────────────────────────────
  final Color textBrand;
  final Color textChoiceAccent;
  final Color textDanger;
  final Color textDisabled;
  final Color textOnBrand;
  final Color textOnChoice;
  final Color textOnChoiceMuted;
  final Color textOnDanger;
  final Color textPrimary;
  final Color textSecondary;
  final Color textSuccess;
  final Color textWarning;

  /// Base colour of the Elevation/1 and Elevation/2 drop shadows (#001C2B).
  final Color shadow;

  static const TcColors light = TcColors(
    bgAccent: Color(0xFF60CAED),
    bgBrand: Color(0xFF083B66),
    bgBrandPressed: Color(0xFF002B41),
    bgBrandSubtle: Color(0xFFEEF6FB),
    bgCanvas: Color(0xFFFFFFFF),
    bgChoice: Color(0xFF083B66),
    bgChoiceTile: Color(0xFFFFFFFF),
    bgDanger: Color(0xFFDC2626),
    bgDangerSubtle: Color(0xFFFDE8E8),
    bgDisabled: Color(0xFFEDF1F4),
    bgOverlay: Color(0xFF121C24),
    bgSuccessSubtle: Color(0xFFE7F6EC),
    bgSurface: Color(0xFFF6F8FA),
    bgSurfaceRaised: Color(0xFFFFFFFF),
    bgSurfaceSunken: Color(0xFFEDF1F4),
    bgWarningSubtle: Color(0xFFFFF4CC),
    borderChoice: Color(0xFF083B66),
    borderDanger: Color(0xFFDC2626),
    borderDefault: Color(0xFF7F8F9C),
    borderFocus: Color(0xFF2A93C4),
    borderStrong: Color(0xFF083B66),
    borderSubtle: Color(0xFFDCE3E8),
    roleAssistantBg: Color(0xFF083B66),
    roleAssistantBgPressed: Color(0xFF002B41),
    roleAssistantBorder: Color(0xFF083B66),
    roleAssistantSubtle: Color(0xFFEEF6FB),
    roleAssistantText: Color(0xFF083B66),
    textBrand: Color(0xFF083B66),
    textChoiceAccent: Color(0xFF083B66),
    textDanger: Color(0xFFB91C1C),
    textDisabled: Color(0xFF6B7A86),
    textOnBrand: Color(0xFFFFFFFF),
    textOnChoice: Color(0xFFFFFFFF),
    textOnChoiceMuted: Color(0xFFFFFFFF),
    textOnDanger: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF002B41),
    textSecondary: Color(0xFF4F5D69),
    textSuccess: Color(0xFF17703A),
    textWarning: Color(0xFF7A5200),
    shadow: Color(0xFF001C2B),
  );

  static const TcColors dark = TcColors(
    bgAccent: Color(0xFF58C3EB),
    bgBrand: Color(0xFF7DD3F5),
    bgBrandPressed: Color(0xFF58C3EB),
    bgBrandSubtle: Color(0xFF1C3D54),
    bgCanvas: Color(0xFF162A3B),
    bgChoice: Color(0xFF1D3448),
    bgChoiceTile: Color(0xFF1C3D54),
    bgDanger: Color(0xFFF87171),
    bgDangerSubtle: Color(0xFF3D1F27),
    bgDisabled: Color(0xFF0F1E2A),
    bgOverlay: Color(0xFF0B1620),
    bgSuccessSubtle: Color(0xFF16392C),
    bgSurface: Color(0xFF12232F),
    bgSurfaceRaised: Color(0xFF1D3448),
    bgSurfaceSunken: Color(0xFF0F1E2A),
    bgWarningSubtle: Color(0xFF3A3218),
    borderChoice: Color(0xFF284259),
    borderDanger: Color(0xFFFCA5A5),
    borderDefault: Color(0xFF6B8AA2),
    borderFocus: Color(0xFFF5C451),
    borderStrong: Color(0xFF58C3EB),
    borderSubtle: Color(0xFF284259),
    roleAssistantBg: Color(0xFF58C3EB),
    roleAssistantBgPressed: Color(0xFF8AD6F2),
    roleAssistantBorder: Color(0xFF58C3EB),
    roleAssistantSubtle: Color(0xFF1C3D54),
    roleAssistantText: Color(0xFF58C3EB),
    textBrand: Color(0xFF58C3EB),
    textChoiceAccent: Color(0xFF58C3EB),
    textDanger: Color(0xFFFCA5A5),
    textDisabled: Color(0xFF7D93A5),
    textOnBrand: Color(0xFF0E1F2C),
    textOnChoice: Color(0xFFEAF4FA),
    textOnChoiceMuted: Color(0xFFA9BDCC),
    textOnDanger: Color(0xFF0E1F2C),
    textPrimary: Color(0xFFEAF4FA),
    textSecondary: Color(0xFFA9BDCC),
    textSuccess: Color(0xFF5DD39E),
    textWarning: Color(0xFFF5C451),
    shadow: Color(0xFF001C2B),
  );

  @override
  TcColors copyWith({
    Color? bgAccent,
    Color? bgBrand,
    Color? bgBrandPressed,
    Color? bgBrandSubtle,
    Color? bgCanvas,
    Color? bgChoice,
    Color? bgChoiceTile,
    Color? bgDanger,
    Color? bgDangerSubtle,
    Color? bgDisabled,
    Color? bgOverlay,
    Color? bgSuccessSubtle,
    Color? bgSurface,
    Color? bgSurfaceRaised,
    Color? bgSurfaceSunken,
    Color? bgWarningSubtle,
    Color? borderChoice,
    Color? borderDanger,
    Color? borderDefault,
    Color? borderFocus,
    Color? borderStrong,
    Color? borderSubtle,
    Color? roleAssistantBg,
    Color? roleAssistantBgPressed,
    Color? roleAssistantBorder,
    Color? roleAssistantSubtle,
    Color? roleAssistantText,
    Color? textBrand,
    Color? textChoiceAccent,
    Color? textDanger,
    Color? textDisabled,
    Color? textOnBrand,
    Color? textOnChoice,
    Color? textOnChoiceMuted,
    Color? textOnDanger,
    Color? textPrimary,
    Color? textSecondary,
    Color? textSuccess,
    Color? textWarning,
    Color? shadow,
  }) {
    return TcColors(
      bgAccent: bgAccent ?? this.bgAccent,
      bgBrand: bgBrand ?? this.bgBrand,
      bgBrandPressed: bgBrandPressed ?? this.bgBrandPressed,
      bgBrandSubtle: bgBrandSubtle ?? this.bgBrandSubtle,
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgChoice: bgChoice ?? this.bgChoice,
      bgChoiceTile: bgChoiceTile ?? this.bgChoiceTile,
      bgDanger: bgDanger ?? this.bgDanger,
      bgDangerSubtle: bgDangerSubtle ?? this.bgDangerSubtle,
      bgDisabled: bgDisabled ?? this.bgDisabled,
      bgOverlay: bgOverlay ?? this.bgOverlay,
      bgSuccessSubtle: bgSuccessSubtle ?? this.bgSuccessSubtle,
      bgSurface: bgSurface ?? this.bgSurface,
      bgSurfaceRaised: bgSurfaceRaised ?? this.bgSurfaceRaised,
      bgSurfaceSunken: bgSurfaceSunken ?? this.bgSurfaceSunken,
      bgWarningSubtle: bgWarningSubtle ?? this.bgWarningSubtle,
      borderChoice: borderChoice ?? this.borderChoice,
      borderDanger: borderDanger ?? this.borderDanger,
      borderDefault: borderDefault ?? this.borderDefault,
      borderFocus: borderFocus ?? this.borderFocus,
      borderStrong: borderStrong ?? this.borderStrong,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      roleAssistantBg: roleAssistantBg ?? this.roleAssistantBg,
      roleAssistantBgPressed:
          roleAssistantBgPressed ?? this.roleAssistantBgPressed,
      roleAssistantBorder: roleAssistantBorder ?? this.roleAssistantBorder,
      roleAssistantSubtle: roleAssistantSubtle ?? this.roleAssistantSubtle,
      roleAssistantText: roleAssistantText ?? this.roleAssistantText,
      textBrand: textBrand ?? this.textBrand,
      textChoiceAccent: textChoiceAccent ?? this.textChoiceAccent,
      textDanger: textDanger ?? this.textDanger,
      textDisabled: textDisabled ?? this.textDisabled,
      textOnBrand: textOnBrand ?? this.textOnBrand,
      textOnChoice: textOnChoice ?? this.textOnChoice,
      textOnChoiceMuted: textOnChoiceMuted ?? this.textOnChoiceMuted,
      textOnDanger: textOnDanger ?? this.textOnDanger,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textSuccess: textSuccess ?? this.textSuccess,
      textWarning: textWarning ?? this.textWarning,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  TcColors lerp(ThemeExtension<TcColors>? other, double t) {
    if (other is! TcColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return TcColors(
      bgAccent: l(bgAccent, other.bgAccent),
      bgBrand: l(bgBrand, other.bgBrand),
      bgBrandPressed: l(bgBrandPressed, other.bgBrandPressed),
      bgBrandSubtle: l(bgBrandSubtle, other.bgBrandSubtle),
      bgCanvas: l(bgCanvas, other.bgCanvas),
      bgChoice: l(bgChoice, other.bgChoice),
      bgChoiceTile: l(bgChoiceTile, other.bgChoiceTile),
      bgDanger: l(bgDanger, other.bgDanger),
      bgDangerSubtle: l(bgDangerSubtle, other.bgDangerSubtle),
      bgDisabled: l(bgDisabled, other.bgDisabled),
      bgOverlay: l(bgOverlay, other.bgOverlay),
      bgSuccessSubtle: l(bgSuccessSubtle, other.bgSuccessSubtle),
      bgSurface: l(bgSurface, other.bgSurface),
      bgSurfaceRaised: l(bgSurfaceRaised, other.bgSurfaceRaised),
      bgSurfaceSunken: l(bgSurfaceSunken, other.bgSurfaceSunken),
      bgWarningSubtle: l(bgWarningSubtle, other.bgWarningSubtle),
      borderChoice: l(borderChoice, other.borderChoice),
      borderDanger: l(borderDanger, other.borderDanger),
      borderDefault: l(borderDefault, other.borderDefault),
      borderFocus: l(borderFocus, other.borderFocus),
      borderStrong: l(borderStrong, other.borderStrong),
      borderSubtle: l(borderSubtle, other.borderSubtle),
      roleAssistantBg: l(roleAssistantBg, other.roleAssistantBg),
      roleAssistantBgPressed: l(
        roleAssistantBgPressed,
        other.roleAssistantBgPressed,
      ),
      roleAssistantBorder: l(roleAssistantBorder, other.roleAssistantBorder),
      roleAssistantSubtle: l(roleAssistantSubtle, other.roleAssistantSubtle),
      roleAssistantText: l(roleAssistantText, other.roleAssistantText),
      textBrand: l(textBrand, other.textBrand),
      textChoiceAccent: l(textChoiceAccent, other.textChoiceAccent),
      textDanger: l(textDanger, other.textDanger),
      textDisabled: l(textDisabled, other.textDisabled),
      textOnBrand: l(textOnBrand, other.textOnBrand),
      textOnChoice: l(textOnChoice, other.textOnChoice),
      textOnChoiceMuted: l(textOnChoiceMuted, other.textOnChoiceMuted),
      textOnDanger: l(textOnDanger, other.textOnDanger),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textSuccess: l(textSuccess, other.textSuccess),
      textWarning: l(textWarning, other.textWarning),
      shadow: l(shadow, other.shadow),
    );
  }
}
