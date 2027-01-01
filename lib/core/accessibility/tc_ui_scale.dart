import 'package:flutter/widgets.dart';

/// Exposes the user's "Text & button size" factor (Size Control on Home,
/// Settings → Accessibility → Text size) to the widget tree.
///
/// Text is scaled separately through `MediaQuery.textScaler`; this factor is
/// for non-text dimensions (control heights, icon tiles, gaps) so the whole
/// interface grows together, as specified in Figma.
class TcUiScale extends InheritedWidget {
  const TcUiScale({super.key, required this.factor, required super.child});

  /// 1.0 = 100%. Range is [AppPreferences.minUiScale]–[AppPreferences.maxUiScale].
  final double factor;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TcUiScale>()?.factor ?? 1.0;

  @override
  bool updateShouldNotify(TcUiScale oldWidget) => factor != oldWidget.factor;
}
