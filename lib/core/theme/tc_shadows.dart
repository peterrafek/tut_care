import 'package:flutter/widgets.dart';

/// Elevation effects from Figma ("03 · Foundations" → Elevation).
abstract final class TcShadows {
  /// Elevation/1 — cards, offer & request cards.
  /// DROP_SHADOW #001C2B @ 8%, offset (0, 2), blur 8.
  static List<BoxShadow> elevation1(Color shadow) => [
        BoxShadow(
          color: shadow.withValues(alpha: 0.08),
          offset: const Offset(0, 2),
          blurRadius: 8,
        ),
      ];

  /// Elevation/2 — bottom navigation, bottom sheets.
  /// DROP_SHADOW #001C2B @ 14%, offset (0, −4), blur 20.
  static List<BoxShadow> elevation2(Color shadow) => [
        BoxShadow(
          color: shadow.withValues(alpha: 0.14),
          offset: const Offset(0, -4),
          blurRadius: 20,
        ),
      ];

  /// Shadow on the floating Bottom Nav instance in the screens
  /// (#001C2B @ 14%, offset (0, −4), blur 10).
  static List<BoxShadow> bottomNav(Color shadow) => [
        BoxShadow(
          color: shadow.withValues(alpha: 0.14),
          offset: const Offset(0, -4),
          blurRadius: 10,
        ),
      ];
}
