import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// A screen's [content] with its [actions] pinned below it.
///
/// Large text can make the buttons as tall as a small phone. When they would
/// leave [content] less than a third of the room, the buttons go under the
/// content instead and everything scrolls together.
///
/// [content] fills the room it gets while the actions are pinned, and must be
/// able to take its own height when they are not (a scroll view does both).
class TcPinnedActions extends StatelessWidget {
  const TcPinnedActions({
    super.key,
    required this.content,
    required this.actions,
  });

  final Widget content;
  final Widget actions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: _PinnedActions(
            height: constraints.maxHeight,
            children: [content, actions],
          ),
        ),
      );
}

class _PinnedActions extends MultiChildRenderObjectWidget {
  const _PinnedActions({required this.height, required super.children});

  /// The height of the screen's part this is in.
  final double height;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPinnedActions(height);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) =>
      (renderObject as _RenderPinnedActions).height = height;
}

class _ParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderPinnedActions extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ParentData> {
  _RenderPinnedActions(this._height);

  static const double _minContentShare = 1 / 3;

  double _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ParentData) child.parentData = _ParentData();
  }

  @override
  void performLayout() {
    final content = firstChild!, actions = lastChild!;
    final width = constraints.maxWidth;
    actions.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
    final room = _height - actions.size.height;
    content.layout(
      room >= _height * _minContentShare
          ? BoxConstraints.tight(Size(width, room))
          : BoxConstraints.tightFor(width: width),
      parentUsesSize: true,
    );
    // Short content still leaves the actions at the bottom.
    final top = math.max(content.size.height, room);
    (actions.parentData! as _ParentData).offset = Offset(0, top);
    size = constraints.constrain(Size(width, top + actions.size.height));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
