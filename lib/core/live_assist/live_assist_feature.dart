import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../router/route_names.dart';

/// The switch for Live Assist and Share Screen: on in debug, off in release until the AI is
/// connected. While it is off, their entry points do nothing and their routes
/// don't exist.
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
void openLiveAssist(BuildContext context) =>
    _openOnce(context, RouteNames.liveAssist);

/// Opens Share Screen, in the same way, from Home's "Share Screen".
void openShareScreen(BuildContext context) =>
    _openOnce(context, RouteNames.shareScreen);

void _openOnce(BuildContext context, String name) {
  if (!LiveAssistFeature.isEnabled) return;
  final navigator = Navigator.of(context);
  String? top;
  // Looks at the top route without closing anything.
  navigator.popUntil((route) {
    top = route.settings.name;
    return true;
  });
  if (top == name) return;
  navigator.pushNamed(name);
}
