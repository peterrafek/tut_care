import 'package:flutter/widgets.dart';

import '../../../core/router/route_names.dart';

/// Leaves a Profile settings screen for Profile (S01).
///
/// Returns to the Profile already in the stack, closing anything opened on
/// top of it. When the screen was opened without Profile underneath (e.g. a
/// deep link), Profile takes its place.
void backToProfile(BuildContext context) {
  final navigator = Navigator.of(context);
  var found = false;
  navigator.popUntil((route) {
    if (route.settings.name == RouteNames.profile) found = true;
    return found || route.isFirst;
  });
  if (!found) navigator.pushReplacementNamed(RouteNames.profile);
}
