import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tut_care/api/client/session_store.dart';
import 'package:tut_care/core/router/route_names.dart';

/// Sends the user back to the first screen when the API session is over
/// (refresh refused). A lost network never triggers this.
class SessionEndListener extends StatefulWidget {
  const SessionEndListener({
    super.key,
    required this.navigatorKey,
    required this.session,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final SessionStore session;
  final Widget child;

  @override
  State<SessionEndListener> createState() => _SessionEndListenerState();
}

class _SessionEndListenerState extends State<SessionEndListener> {
  StreamSubscription<void>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.session.onSessionEnded.listen((_) {
      widget.navigatorKey.currentState?.pushNamedAndRemoveUntil(
        RouteNames.welcome,
        (_) => false,
      );
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
