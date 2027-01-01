import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Keeps every word of the text in [child] in one piece.
///
/// Text wraps between words, but a word wider than its line is broken up
/// anywhere. With large text on a small phone that happens easily, so when the
/// longest word doesn't fit this first gives up some [sidePadding], down to
/// [minSidePadding], and then draws the child a little smaller. While the
/// words fit it changes nothing.
///
/// Works inside `IntrinsicHeight`, which a `LayoutBuilder` doesn't.
class TcWholeWords extends SingleChildRenderObjectWidget {
  const TcWholeWords({
    super.key,
    this.sidePadding = 0,
    double? minSidePadding,
    this.oneLine = false,
    required Widget super.child,
  }) : minSidePadding = minSidePadding ?? sidePadding;

  /// Space at both sides of [child], already scaled.
  final double sidePadding;
  final double minSidePadding;

  /// Keeps the whole text on one line instead of only its words.
  final bool oneLine;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWholeWords(sidePadding, minSidePadding, oneLine);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) =>
      (renderObject as _RenderWholeWords)
          .update(sidePadding, minSidePadding, oneLine);
}

typedef _Fit = ({double side, double scale, BoxConstraints child});

class _RenderWholeWords extends RenderBox
    with RenderObjectWithChildMixin<RenderBox> {
  _RenderWholeWords(this._padding, this._minPadding, this._oneLine);

  double _padding;
  double _minPadding;
  bool _oneLine;

  double _side = 0;
  double _scale = 1;

  void update(double padding, double minPadding, bool oneLine) {
    if (padding == _padding &&
        minPadding == _minPadding &&
        oneLine == _oneLine) {
      return;
    }
    _padding = padding;
    _minPadding = minPadding;
    _oneLine = oneLine;
    markNeedsLayout();
  }

  _Fit _fit(BoxConstraints constraints) {
    var side = _padding;
    var scale = 1.0;
    var width = constraints.maxWidth;
    if (constraints.hasBoundedWidth) {
      final needed = _oneLine
          ? child!.getMaxIntrinsicWidth(double.infinity)
          : child!.getMinIntrinsicWidth(double.infinity);
      if (needed > constraints.maxWidth - side * 2) {
        side = ((constraints.maxWidth - needed) / 2)
            .clamp(math.min(_minPadding, _padding), _padding);
      }
      width = math.max(0.0, constraints.maxWidth - side * 2);
      if (needed > width && width > 0) {
        scale = width / needed;
        width = needed;
      }
    }
    return (
      side: side,
      scale: scale,
      child: BoxConstraints(
        minWidth: math.min(
          width,
          math.max(0.0, constraints.minWidth - side * 2) / scale,
        ),
        maxWidth: width,
        minHeight: constraints.minHeight / scale,
        maxHeight: constraints.maxHeight / scale,
      ),
    );
  }

  Size _sizeFor(BoxConstraints constraints, _Fit fit, Size child) =>
      constraints.constrain(
        Size(
          child.width * fit.scale + fit.side * 2,
          child.height * fit.scale,
        ),
      );

  @override
  void performLayout() {
    final fit = _fit(constraints);
    _side = fit.side;
    _scale = fit.scale;
    child!.layout(fit.child, parentUsesSize: true);
    size = _sizeFor(constraints, fit, child!.size);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final fit = _fit(constraints);
    return _sizeFor(constraints, fit, child!.getDryLayout(fit.child));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final fit = _fit(constraints);
    final distance = child!.getDryBaseline(fit.child, baseline);
    return distance == null ? null : distance * fit.scale;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = child!.getDistanceToActualBaseline(baseline);
    return distance == null ? null : distance * _scale;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      child!.getMinIntrinsicWidth(double.infinity) + _padding * 2;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      child!.getMaxIntrinsicWidth(double.infinity) + _padding * 2;

  @override
  double computeMinIntrinsicHeight(double width) {
    final fit = _fit(BoxConstraints(maxWidth: width));
    return child!.getMinIntrinsicHeight(fit.child.maxWidth) * fit.scale;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final fit = _fit(BoxConstraints(maxWidth: width));
    return child!.getMaxIntrinsicHeight(fit.child.maxWidth) * fit.scale;
  }

  Matrix4 get _transform => Matrix4.translationValues(_side, 0, 0)
    ..scaleByDouble(_scale, _scale, 1, 1);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.multiply(_transform);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _transform,
        position: position,
        hitTest: (result, position) =>
            child!.hitTest(result, position: position),
      );

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) {
      layer = null;
      context.paintChild(child!, offset + Offset(_side, 0));
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child!, offset),
      oldLayer: layer as TransformLayer?,
    );
  }
}

/// The size of a text as `Text` would draw it here: the width of its longest
/// word and of the whole text on one line, and its height in [maxWidth].
({double word, double line, double height}) measureText(
  BuildContext context,
  String text,
  TextStyle style, {
  double maxWidth = double.infinity,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: MediaQuery.boldTextOf(context)
          ? style.copyWith(fontWeight: FontWeight.bold)
          : style,
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout(maxWidth: maxWidth);
  final sizes = (
    word: painter.minIntrinsicWidth,
    line: painter.maxIntrinsicWidth,
    height: painter.height,
  );
  painter.dispose();
  return sizes;
}

/// Whether text is shown larger than designed.
bool isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1;
