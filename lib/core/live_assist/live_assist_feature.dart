import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../router/route_names.dart';

/// The switch for Live Assist: on in debug, off in release until the AI is
/// connected. While it is off, its entry points do nothing and its route
/// doesn't exist.
abstract final class LiveAssistFeature {
  /// Lets a test check what a release build does.
  @visibleForTesting
  static bool simulateRelease = false;

  static bool get isEnabled => !kReleaseMode && !simulateRelease;
}

/// Opens Live Assist on top of the current screen, so that leaving it returns
/// there. Every entry point uses this: the Live tab and Home's "Ask AI Live".
///
/// Does nothing while the feature is off, or when Live Assist is already the
/// top screen (a double tap).
void openLiveAssist(BuildContext context) {
  if (!LiveAssistFeature.isEnabled) return;
  final navigator = Navigator.of(context);
  String? top;
  // Looks at the top route without closing anything.
  navigator.popUntil((route) {
    top = route.settings.name;
    return true;
  });
  if (top == RouteNames.liveAssist) return;
  navigator.pushNamed(RouteNames.liveAssist);
}
