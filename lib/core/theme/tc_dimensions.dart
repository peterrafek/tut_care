import 'package:flutter/widgets.dart';

/// Spacing scale from Figma ("03 · Foundations" → Spacing, 4-point grid).
///
/// Screen side margins 24, card padding 16, gaps between items 12–16.
abstract final class TcSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;

  /// Horizontal margin of every screen.
  static const double screenMargin = s24;

  /// Inner padding of cards.
  static const double cardPadding = s16;

  /// Standard padding for screen content. Directional so it mirrors in RTL.
  static const EdgeInsetsDirectional screenPadding =
      EdgeInsetsDirectional.symmetric(horizontal: screenMargin);
}

/// Corner radii from Figma ("03 · Foundations" → Radius).
abstract final class TcRadius {
  /// sm · 10
  static const double sm = 10;

  /// md · 14 — text fields, icon tiles.
  static const double md = 14;

  /// lg · 20 — cards, selectable cards.
  static const double lg = 20;

  /// xl · 28
  static const double xl = 28;

  /// full · 999 — buttons, chips, toggles, bottom nav (pill).
  static const double full = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));
}

/// Component sizes and touch targets from Figma
/// ("03 · Foundations" → Touch targets, plus component specs).
abstract final class TcSizes {
  /// size/touch-min — every tappable element.
  static const double touchMin = 48;

  /// size/touch-primary — main buttons, steppers, icon buttons.
  static const double touchPrimary = 56;

  /// Minimum height of a List Row (whole row is the tap target).
  static const double listRowMin = 64;

  /// Default icon size (24px, 2px stroke).
  static const double icon = 24;

  /// Icons inside 56px icon tiles.
  static const double iconInTile = 28;

  /// Square icon tile used by cards (radius md).
  static const double iconTile = 56;

  /// Circular leading tile of a List Row.
  static const double listLeading = 40;

  /// Mic button inside a Text Field.
  static const double fieldVoiceButton = 44;

  /// Widest a screen's content and actions grow on tablets. Not from Figma,
  /// which only has 390-wide frames. Phones never reach it.
  static const double contentMaxWidth = 600;
}

/// Stroke widths used by the components in Figma.
abstract final class TcBorders {
  /// Default outline of fields, cards and icon buttons.
  static const double regular = 1.5;

  /// Secondary button, toggle, radio.
  static const double medium = 2;

  /// Strong outline of highlighted cards (e.g. "Get a person").
  static const double strong = 2.5;

  /// Selected cards and the keyboard / switch-access focus ring.
  static const double focus = 3;
}
