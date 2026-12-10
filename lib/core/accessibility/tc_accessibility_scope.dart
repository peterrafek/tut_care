import 'package:flutter/widgets.dart';

import 'app_preferences.dart';
import 'tc_ui_scale.dart';

/// Applies the user's accessibility preferences to everything below it.
///
/// Used once in `MaterialApp.builder`. It:
/// * scales all text through `MediaQuery.textScaler` — the phone's text size
///   (when "Use phone's text size" is on) multiplied by the in-app
///   "Text & button size" control;
/// * passes the in-app factor down as [TcUiScale] for non-text dimensions;
/// * merges Bold text, High contrast and Reduce motion with the
///   corresponding phone settings (either one turns the feature on).
class TcAccessibilityScope extends StatelessWidget {
  const TcAccessibilityScope({
    super.key,
    required this.preferences,
    required this.child,
  });

  /// The layouts are designed and checked up to 200% text (Figma a11y rules).
  static const double maxTextScale = 2.0;
  static const double minTextScale = 0.8;

  final AppPreferences preferences;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    // Body text size (18) is used as the reference so that Android's
    // non-linear scaling is represented by the size people read most.
    const referenceSize = 18.0;
    final systemFactor = preferences.followSystemTextSize
        ? mediaQuery.textScaler.scale(referenceSize) / referenceSize
        : 1.0;
    final textFactor = (systemFactor * preferences.uiScale).clamp(
      minTextScale,
      maxTextScale,
    );

    return MediaQuery(
      data: mediaQuery.copyWith(
        textScaler: TextScaler.linear(textFactor),
        boldText: mediaQuery.boldText || preferences.boldText,
        highContrast: mediaQuery.highContrast || preferences.highContrast,
        disableAnimations:
            mediaQuery.disableAnimations || preferences.reduceMotion,
      ),
      child: TcUiScale(factor: preferences.uiScale, child: child),
    );
  }
}
