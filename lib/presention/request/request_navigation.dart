import 'package:flutter/widgets.dart';

import '../../core/router/route_names.dart';

/// Returns to the C20 · Request a person already in the stack, closing
/// anything above it, so what was typed there is kept. Without one
/// underneath, C20 takes this screen's place.
void backToRequestPerson(BuildContext context) {
  final navigator = Navigator.of(context);
  var found = false;
  navigator.popUntil((route) {
    if (route.settings.name == RouteNames.requestPerson) found = true;
    return found || route.isFirst;
  });
  if (!found) navigator.pushReplacementNamed(RouteNames.requestPerson);
}

/// Opens an empty C20 · Request a person over Home, closing the request that
/// was open.
void startNewRequest(BuildContext context) =>
    Navigator.of(context).pushNamedAndRemoveUntil(
      RouteNames.requestPerson,
      (route) => route.settings.name == RouteNames.home,
    );
