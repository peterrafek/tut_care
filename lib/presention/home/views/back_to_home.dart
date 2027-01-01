import 'package:flutter/widgets.dart';

import '../../../core/router/route_names.dart';

/// Leaves the current screen for Home (C10).
///
/// Returns to the Home already in the stack, closing anything opened on top of
/// it. When there is no Home underneath (e.g. a deep link), Home takes the
/// first screen's place.
void backToHome(BuildContext context) {
  final navigator = Navigator.of(context);
  var found = false;
  navigator.popUntil((route) {
    if (route.settings.name == RouteNames.home) found = true;
    return found || route.isFirst;
  });
  if (!found) navigator.pushReplacementNamed(RouteNames.home);
}
