import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/theme.dart';
import 'tc_whole_words.dart';

/// A row of [leading], text and [trailing] that never breaks a word.
///
/// While every word fits it is a plain `Row` whose text takes the room that is
/// left. When a word doesn't fit (large text, a small phone) it first gives up
/// some of the space before [trailing], and then puts the text under
/// [leading] and [trailing], over the whole width. A word that is still too
/// wide is drawn smaller.
///
/// Works inside `IntrinsicHeight`, which a `LayoutBuilder` doesn't.
class TcWordRow
    extends SlottedMultiChildRenderObjectWidget<TcWordRowSlot, RenderBox> {
  const TcWordRow({
    super.key,
    this.leading,
    required this.child,
    this.trailing,
    required this.gap,
    this.padding = 0,
    double? stackedPadding,
    this.stackedGap = TcSpacing.s8,
    this.maxTrailingShare = 1,
    this.maxTextShare,
    this.whenStacked = TcWordRowTrailing.beside,
    this.alignTop = false,
  }) : stackedPadding = stackedPadding ?? padding;

  final Widget? leading;

  /// The text. Its longest word decides whether the row fits.
  final Widget child;
  final Widget? trailing;

  /// Between the parts of the row, already scaled.
  final double gap;

  /// At both sides of the row, and of the text when it is under it. Already
  /// scaled.
  final double padding;
  final double stackedPadding;

  /// Between the lines when the parts are under each other. Already scaled.
  final double stackedGap;

  /// How much of the row [trailing] may take before its own text wraps.
  final double maxTrailingShare;

  /// For a label and a value: both wrap, the label within this share of the
  /// row and [trailing] within the rest. Replaces [maxTrailingShare].
  final double? maxTextShare;

  /// Where [trailing] goes when the words don't fit in one row.
  final TcWordRowTrailing whenStacked;

  /// Lines the parts of the row up at the top instead of in the middle.
  final bool alignTop;

  /// What the space before [trailing] can shrink to.
  static const double _minTrailingGap = TcSpacing.s8;

  /// Large text also goes under the row when it would get less than this,
  /// unless it is shorter.
  static const double _minLargeTextWidth = 96;

  @override
  Iterable<TcWordRowSlot> get slots => TcWordRowSlot.values;

  @override
  Widget? childForSlot(TcWordRowSlot slot) => switch (slot) {
        TcWordRowSlot.leading =>
          leading == null ? null : TcWholeWords(child: leading!),
        TcWordRowSlot.text => TcWholeWords(child: child),
        TcWordRowSlot.trailing =>
          trailing == null ? null : TcWholeWords(child: trailing!),
      };

  @override
  SlottedContainerRenderObjectMixin<TcWordRowSlot, RenderBox>
      createRenderObject(
    BuildContext context,
  ) =>
          _RenderWordRow(
              this, Directionality.of(context), _minTextWidth(context));

  static double _minTextWidth(BuildContext context) =>
      isLargeText(context) ? _minLargeTextWidth : 0;

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) =>
      (renderObject as _RenderWordRow).update(
        this,
        Directionality.of(context),
        _minTextWidth(context),
      );
}

/// Where the trailing part of a [TcWordRow] goes when the words don't fit.
enum TcWordRowTrailing {
  /// Stays on the line of the icon, with the text under both. Without an icon
  /// it goes under the text, at the end.
  beside,

  /// Under the text.
  belowStart,
  belowEnd,
}

/// The parts of a [TcWordRow].
enum TcWordRowSlot { leading, text, trailing }

typedef _Layouter = Size Function(RenderBox child, BoxConstraints constraints);

class _RenderWordRow extends RenderBox
    with SlottedContainerRenderObjectMixin<TcWordRowSlot, RenderBox> {
  _RenderWordRow(this._row, this._direction, this._minTextWidth);

  TcWordRow _row;
  TextDirection _direction;
  double _minTextWidth;

  void update(TcWordRow row, TextDirection direction, double minTextWidth) {
    final same = row.gap == _row.gap &&
        row.padding == _row.padding &&
        row.stackedPadding == _row.stackedPadding &&
        row.stackedGap == _row.stackedGap &&
        row.maxTrailingShare == _row.maxTrailingShare &&
        row.maxTextShare == _row.maxTextShare &&
        row.whenStacked == _row.whenStacked &&
        minTextWidth == _minTextWidth &&
        row.alignTop == _row.alignTop &&
        direction == _direction;
    _row = row;
    _direction = direction;
    _minTextWidth = minTextWidth;
    if (!same) markNeedsLayout();
  }

  RenderBox? get _leading => childForSlot(TcWordRowSlot.leading);
  RenderBox get _text => childForSlot(TcWordRowSlot.text)!;
  RenderBox? get _trailing => childForSlot(TcWordRowSlot.trailing);

  static double _min(RenderBox? box) =>
      box?.getMinIntrinsicWidth(double.infinity) ?? 0;
  static double _max(RenderBox? box) =>
      box?.getMaxIntrinsicWidth(double.infinity) ?? 0;

  /// Lays the parts out with [layout] and tells [place] where they go, start
  /// and top. Returns the size.
  Size _arrange(
    BoxConstraints constraints,
    _Layouter layout, [
    void Function(RenderBox child, Size size, Offset startTop)? place,
  ]) {
    final leading = _leading, text = _text, trailing = _trailing;
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : computeMaxIntrinsicWidth(double.infinity);

    final room = math.max(0.0, width - _row.padding * 2);
    final leadingWidth = _max(leading);
    final beforeText = leading == null ? 0.0 : leadingWidth + _row.gap;
    final needed = math.max(
      _min(text),
      math.min(_minTextWidth, _max(text)),
    );
    // What the text and the trailing part can share.
    final shared = math.max(0.0, room - beforeText - _row.gap);
    final textRoom = _row.maxTextShare == null
        ? double.infinity
        : shared * _row.maxTextShare!;
    final trailingRoom = _row.maxTextShare == null
        ? room * _row.maxTrailingShare
        : shared - textRoom;
    final trailingWidth = math.min(_max(trailing), trailingRoom);
    // What is left for the space before the trailing part.
    final spare = room - beforeText - trailingWidth - needed;
    const nearly = .01;

    final inRow = trailing == null
        ? spare >= -nearly
        : spare >= math.min(_row.gap, TcWordRow._minTrailingGap) - nearly &&
            needed <= textRoom + nearly &&
            _min(trailing) <= trailingRoom + nearly;
    if (inRow) {
      final gap = trailing == null ? 0.0 : math.min(_row.gap, spare);
      return _line(
        constraints,
        layout,
        place,
        width: width,
        side: _row.padding,
        leading: leading,
        text: text,
        trailing: trailing,
        trailingWidth: trailingWidth,
        trailingGap: gap,
        textRoom: trailing == null ? double.infinity : textRoom,
      );
    }

    final below = trailing != null &&
        (_row.whenStacked != TcWordRowTrailing.beside || leading == null);
    if (below && needed <= room - beforeText + nearly) {
      return _stack(
        constraints,
        layout,
        place,
        width: width,
        side: _row.padding,
        inline: leading,
        top: null,
        topEnd: null,
        below: trailing,
      );
    }
    return _stack(
      constraints,
      layout,
      place,
      width: width,
      side: _row.stackedPadding,
      inline: null,
      top: leading,
      topEnd: below ? null : trailing,
      below: below ? trailing : null,
    );
  }

  Size _line(
    BoxConstraints constraints,
    _Layouter layout,
    void Function(RenderBox child, Size size, Offset startTop)? place, {
    required double width,
    required double side,
    required RenderBox? leading,
    required RenderBox text,
    required RenderBox? trailing,
    double trailingWidth = 0,
    double trailingGap = 0,
    double textRoom = double.infinity,
  }) {
    final loose = BoxConstraints(maxHeight: constraints.maxHeight);
    final leadingSize = leading == null ? Size.zero : layout(leading, loose);
    final trailingSize = trailing == null
        ? Size.zero
        : layout(trailing, loose.copyWith(maxWidth: trailingWidth));
    final textStart =
        side + (leading == null ? 0 : leadingSize.width + _row.gap);
    final textWidth = math.min(
      textRoom,
      math.max(
        0.0,
        width - side - trailingSize.width - trailingGap - textStart,
      ),
    );
    final textSize = layout(
      text,
      loose.copyWith(minWidth: textWidth, maxWidth: textWidth),
    );
    final height = constraints.constrainHeight(
      math.max(
        textSize.height,
        math.max(leadingSize.height, trailingSize.height),
      ),
    );
    if (place != null) {
      double top(Size size) => _row.alignTop ? 0 : (height - size.height) / 2;
      if (leading != null) {
        place(leading, leadingSize, Offset(side, top(leadingSize)));
      }
      place(text, textSize, Offset(textStart, top(textSize)));
      if (trailing != null) {
        place(
          trailing,
          trailingSize,
          Offset(width - side - trailingSize.width, top(trailingSize)),
        );
      }
    }
    return Size(constraints.constrainWidth(width), height);
  }

  Size _stack(
    BoxConstraints constraints,
    _Layouter layout,
    void Function(RenderBox child, Size size, Offset startTop)? place, {
    required double width,
    required double side,
    required RenderBox? inline,
    required RenderBox? top,
    required RenderBox? topEnd,
    required RenderBox? below,
  }) {
    final room = math.max(0.0, width - side * 2);
    final loose = BoxConstraints(maxWidth: room);
    final topSize = top == null ? Size.zero : layout(top, loose);
    final topEndSize = topEnd == null
        ? Size.zero
        : layout(
            topEnd,
            BoxConstraints(
              maxWidth: math.max(0, room - topSize.width),
            ),
          );
    final topHeight = math.max(topSize.height, topEndSize.height);
    final hasTop = top != null || topEnd != null;

    final inlineSize = inline == null ? Size.zero : layout(inline, loose);
    final textStart = side + (inline == null ? 0 : inlineSize.width + _row.gap);
    final textSize = layout(
      _text,
      BoxConstraints.tightFor(width: math.max(0, width - side - textStart)),
    );
    final middle = math.max(inlineSize.height, textSize.height);
    final belowSize = below == null ? Size.zero : layout(below, loose);

    final content = topHeight +
        (hasTop ? _row.stackedGap : 0) +
        middle +
        (below == null ? 0 : _row.stackedGap + belowSize.height);
    final height = constraints.constrainHeight(content);

    if (place != null) {
      var y = _row.alignTop ? 0.0 : math.max(0.0, (height - content) / 2);
      if (top != null) {
        place(top, topSize, Offset(side, y + (topHeight - topSize.height) / 2));
      }
      if (topEnd != null) {
        place(
          topEnd,
          topEndSize,
          Offset(
            width - side - topEndSize.width,
            y + (topHeight - topEndSize.height) / 2,
          ),
        );
      }
      if (hasTop) y += topHeight + _row.stackedGap;
      if (inline != null) {
        place(
          inline,
          inlineSize,
          Offset(side, y + (middle - inlineSize.height) / 2),
        );
      }
      place(
        _text,
        textSize,
        Offset(textStart, y + (middle - textSize.height) / 2),
      );
      if (below != null) {
        place(
          below,
          belowSize,
          Offset(
            _row.whenStacked == TcWordRowTrailing.belowStart
                ? textStart
                : width - side - belowSize.width,
            y + middle + _row.stackedGap,
          ),
        );
      }
    }
    return Size(constraints.constrainWidth(width), height);
  }

  @override
  void performLayout() {
    final places = <(RenderBox, Size, Offset)>[];
    size = _arrange(
      constraints,
      (child, constraints) {
        child.layout(constraints, parentUsesSize: true);
        return child.size;
      },
      (child, size, startTop) => places.add((child, size, startTop)),
    );
    for (final (child, childSize, at) in places) {
      (child.parentData! as BoxParentData).offset =
          _direction == TextDirection.ltr
              ? at
              : Offset(size.width - at.dx - childSize.width, at.dy);
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, (child, c) => child.getDryLayout(c));

  double _width(double Function(RenderBox?) of) {
    var sum = _row.padding * 2 + of(_text);
    if (_leading case final box?) sum += _max(box) + _row.gap;
    if (_trailing case final box?) sum += of(box) + _row.gap;
    return sum;
  }

  /// The narrowest it can be with its words whole: under each other.
  @override
  double computeMinIntrinsicWidth(double height) =>
      _row.stackedPadding * 2 +
      [
        _min(_text),
        _row.whenStacked == TcWordRowTrailing.beside && _leading != null
            ? _max(_leading) + _min(_trailing)
            : math.max(_max(_leading), _min(_trailing)),
      ].reduce(math.max);

  @override
  double computeMaxIntrinsicWidth(double height) => _width(_max);

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = _text.getDistanceToActualBaseline(baseline);
    return distance == null
        ? null
        : distance + (_text.parentData! as BoxParentData).offset.dy;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children.toList().reversed) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, position) => child.hitTest(
          result,
          position: position,
        ),
      );
      if (hit) return true;
    }
    return false;
  }
}
