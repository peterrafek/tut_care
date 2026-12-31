import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// The round picture above the title of the two account deletion screens.
class AccountCircle extends StatelessWidget {
  const AccountCircle({
    super.key,
    required this.icon,
    required this.iconSize,
    required this.color,
    required this.background,
    this.ring = false,
  });

  final String icon;

  /// Size of [icon] at 100%.
  final double iconSize;
  final Color color;
  final Color background;

  /// Draws the circle's edge in [color].
  final bool ring;

  /// Design: the circle.
  static const double size = 80;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    return Center(
      child: ExcludeSemantics(
        child: Container(
          width: size * scale,
          height: size * scale,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            shape: BoxShape.circle,
            border:
                ring ? Border.all(color: color, width: TcBorders.medium) : null,
          ),
          child: TcIcon(icon, size: iconSize, color: color),
        ),
      ),
    );
  }
}
