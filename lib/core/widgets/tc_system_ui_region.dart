import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme.dart';

/// Makes the phone's status and navigation bars blend into `bg/canvas`,
/// with icons that stay readable in light and dark themes.
class TcSystemUiRegion extends StatelessWidget {
  const TcSystemUiRegion({
    super.key,
    required this.child,
    this.navigationBarColor,
  });

  final Widget child;

  /// Replaces `bg/canvas` as the navigation bar's colour, for a surface that
  /// isn't the canvas (a bottom sheet).
  final Color? navigationBarColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconBrightness = isDark ? Brightness.light : Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: iconBrightness,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor:
            navigationBarColor ?? context.tcColors.bgCanvas,
        systemNavigationBarIconBrightness: iconBrightness,
      ),
      child: child,
    );
  }
}
