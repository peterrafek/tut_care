import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// A title that takes the screen reader's focus as soon as it is on screen:
/// for a sheet, or a new step inside one, so the user hears where they are
/// instead of staying on the button that opened it.
class TcFocusOnOpen extends StatefulWidget {
  const TcFocusOnOpen({super.key, required this.child});

  final Widget child;

  @override
  State<TcFocusOnOpen> createState() => _TcFocusOnOpenState();
}

class _TcFocusOnOpenState extends State<TcFocusOnOpen> {
  Animation<double>? _opening;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opening != null) return;
    // After the sheet has slid in: a node that is still moving loses focus.
    final opening =
        ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;
    _opening = opening;
    if (opening.isCompleted) {
      _focus();
    } else {
      opening.addStatusListener(_onStatus);
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _opening?.removeStatusListener(_onStatus);
    _focus();
  }

  void _focus() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.findRenderObject()?.sendSemanticsEvent(
              const FocusSemanticEvent(),
            );
      });

  @override
  void dispose() {
    _opening?.removeStatusListener(_onStatus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Semantics(container: true, header: true, child: widget.child);
}
