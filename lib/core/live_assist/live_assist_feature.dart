import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../availability/not_available.dart';
import '../di/di.dart';
import '../permissions/permission_status_service.dart';
import '../router/route_names.dart';

/// The switch for Live Assist and Share Screen: on in debug, off in release
/// until the AI is connected. While it is off, their entry points say that it
/// isn't available yet and their routes don't exist.
abstract final class LiveAssistFeature {
  /// Lets a test check what a release build does.
  @visibleForTesting
  static bool simulateRelease = false;

  static bool get isEnabled => !kReleaseMode && !simulateRelease;
}

/// Opens Live Assist on top of the current screen, so that leaving it returns
/// there. Every entry point uses this: the Live tab and Home's "Ask AI Live".
///
/// Without the camera permission it opens the screen that gets it instead, and
/// Live Assist then takes that screen's place.
///
/// Only says so while the feature is off. Does nothing when one of these
/// screens is already open or opening (a double tap).
void openLiveAssist(BuildContext context) =>
    unawaited(_openLiveAssist(context));

/// Where Live Assist starts, given what the phone says about the camera.
@visibleForTesting
String liveAssistRoute(CameraAccess camera) => switch (camera) {
      CameraAccess.allowed => RouteNames.liveAssist,
      CameraAccess.canAsk => RouteNames.cameraPermission,
      CameraAccess.refused => RouteNames.cameraOff,
    };

/// The navigator that is waiting for the phone's answer about the camera.
NavigatorState? _opening;

Future<void> _openLiveAssist(BuildContext context) async {
  if (!LiveAssistFeature.isEnabled) return showNotAvailable(context);
  final navigator = Navigator.of(context);
  if (_opening == navigator) return;
  final from = _topRoute(navigator);
  if (CameraAccess.values.map(liveAssistRoute).contains(from?.settings.name)) {
    return;
  }

  _opening = navigator;
  final CameraAccess camera;
  try {
    camera = await getIt<PermissionStatusService>().cameraAccess();
  } finally {
    _opening = null;
  }
  // The person may have gone elsewhere meanwhile.
  if (!navigator.mounted || _topRoute(navigator) != from) return;
  unawaited(navigator.pushNamed(liveAssistRoute(camera)));
}

/// Opens Share Screen, in the same way, from Home's "Share Screen". It never
/// needs the camera permission.
void openShareScreen(BuildContext context) {
  if (!LiveAssistFeature.isEnabled) return showNotAvailable(context);
  final navigator = Navigator.of(context);
  if (_topRoute(navigator)?.settings.name == RouteNames.shareScreen) return;
  navigator.pushNamed(RouteNames.shareScreen);
}

/// Looks at the top route without closing anything.
Route<dynamic>? _topRoute(NavigatorState navigator) {
  Route<dynamic>? top;
  navigator.popUntil((route) {
    top = route;
    return true;
  });
  return top;
}
