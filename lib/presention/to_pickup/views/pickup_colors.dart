import 'package:flutter/material.dart';

/// Colours of the To pickup card and Back button in the Figma frames.
///
/// The card uses its own blues, which are not in the app's colour tokens (the
/// dark card is `#0E2132`, not `bgSurfaceRaised`), so they are kept here, once,
/// as measured from the frames.
@immutable
class PickupColors {
  const PickupColors({
    required this.panel,
    required this.ink,
    required this.circle,
    required this.circleRing,
    required this.accent,
    required this.cancelBorder,
    required this.cancelText,
    required this.primary,
    required this.onPrimary,
    required this.avatar,
    required this.onAvatar,
    required this.muted,
  });

  /// The card, and the Back button's fill.
  final Color panel;

  /// Text, the rating's star and the Back chevron.
  final Color ink;

  /// The call and message buttons: fill, ring (none in light) and icon.
  final Color circle;
  final Color? circleRing;
  final Color accent;

  /// The Cancel button: outline and text.
  final Color cancelBorder;
  final Color cancelText;

  /// The "I've arrived" button: fill and text.
  final Color primary;
  final Color onPrimary;

  /// The avatar: fill and initial.
  final Color avatar;
  final Color onAvatar;

  /// Secondary text (the in-trip card's "Destination" and status line).
  final Color muted;

  static const PickupColors light = PickupColors(
    panel: Color(0xFFFFFFFF),
    ink: Color(0xFF0A1A2A),
    circle: Color(0xFFF1F5F9),
    circleRing: null,
    accent: Color(0xFF083B66),
    cancelBorder: Color(0xFFE3E9EE),
    cancelText: Color(0xFFC0392B),
    primary: Color(0xFF083B66),
    onPrimary: Color(0xFFFFFFFF),
    avatar: Color(0xFF083B66),
    onAvatar: Color(0xFFFFFFFF),
    muted: Color(0xFF5D6D7B),
  );

  static const PickupColors dark = PickupColors(
    panel: Color(0xFF0E2132),
    ink: Color(0xFFEAF4FB),
    circle: Color(0xFF163149),
    circleRing: Color(0xFF2A5B80),
    accent: Color(0xFF86CCF2),
    cancelBorder: Color(0xFF2A5B80),
    cancelText: Color(0xFFFF8F85),
    primary: Color(0xFF86CCF2),
    onPrimary: Color(0xFF06243A),
    avatar: Color(0xFF86CCF2),
    onAvatar: Color(0xFF0E2132),
    muted: Color(0xFF9BB5C8),
  );

  static PickupColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}
