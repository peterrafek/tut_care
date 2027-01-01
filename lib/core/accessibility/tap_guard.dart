import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Ignores touches for a moment after a screen, sheet or dialog opens or
/// closes.
///
/// Buttons are often in the same place on two screens: "Send request" and
/// then "Cancel request", "Continue to payment" and then "Pay". Without this,
/// a quick second tap, which a shaking hand easily makes, presses the button
/// that has just appeared. Screen reader taps are not touches and always
/// work.
class TapGuardObserver extends NavigatorObserver {
  _TapGuardState? _guard;

  // The first screen has nothing before it that could be tapped twice.
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) _guard?._start();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _guard?._start();

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _guard?._start();
}

/// Goes around the whole app; [observer] is in the navigator's observers.
class TapGuard extends StatefulWidget {
  const TapGuard({super.key, required this.observer, required this.child});

  /// Longer than a double tap, shorter than reading the new screen.
  static const Duration pause = Duration(milliseconds: 500);

  final TapGuardObserver observer;
  final Widget child;

  @override
  State<TapGuard> createState() => _TapGuardState();
}

class _TapGuardState extends State<TapGuard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pause = AnimationController(
    vsync: this,
    duration: TapGuard.pause,
    // Just as long when animations are turned off.
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void initState() {
    super.initState();
    widget.observer._guard = this;
  }

  void _start() => _pause.forward(from: 0);

  @override
  void dispose() {
    if (widget.observer._guard == this) widget.observer._guard = null;
    _pause.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _TouchFilter(pause: _pause, child: widget.child);
}

class _TouchFilter extends SingleChildRenderObjectWidget {
  const _TouchFilter({required this.pause, required super.child});

  final AnimationController pause;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTouchFilter(pause);
}

class _RenderTouchFilter extends RenderProxyBox {
  _RenderTouchFilter(this._pause);

  final AnimationController _pause;

  /// Only touches are stopped: unlike `AbsorbPointer`, the screen reader
  /// still sees everything.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      _pause.isAnimating
          ? size.contains(position)
          : super.hitTest(result, position: position);
}
