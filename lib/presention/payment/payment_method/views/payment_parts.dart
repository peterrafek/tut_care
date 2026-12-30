import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Icon tile, trash tile and their glyphs (closest tokens to the design's 42/22).
const double _tileSize = TcSizes.listLeading;
const double _tileIcon = TcSizes.icon;

/// One row: a 48 tap box with 8 above and below, inside the border.
const double _rowInnerHeight = TcSizes.touchMin;
const double _rowPaddingV = TcSpacing.s8;
const double _rowPaddingH = TcSpacing.s12;
const double _rowBorder = TcBorders.regular;
const double _selectedBorder = TcBorders.medium;

/// The "Total to pay" card: the amount, and what it is for.
class PaymentTotalCard extends StatelessWidget {
  const PaymentTotalCard({
    super.key,
    required this.label,
    required this.amount,
    required this.currency,
    required this.chip,
  });

  final String label;
  final String amount;
  final String currency;
  final String chip;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;

    return MergeSemantics(
      child: Semantics(
        label: '$label, $amount $currency, $chip',
        child: Container(
          width: double.infinity,
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: TcSpacing.s20 * scale,
            vertical: TcSpacing.s16 * scale,
          ),
          decoration: BoxDecoration(
            color: c.bgChoice,
            borderRadius: TcRadius.lgAll,
            border: Border.all(
              color: c.borderStrong,
              width: TcBorders.regular,
            ),
          ),
          child: ExcludeSemantics(
            child: Row(
              spacing: TcSpacing.s12 * scale,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: t.caption.copyWith(color: c.textOnChoiceMuted),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        spacing: TcSpacing.s8 * scale,
                        children: [
                          Text(
                            amount,
                            style: t.display.copyWith(color: c.textOnChoice),
                          ),
                          Flexible(
                            child: Text(
                              currency,
                              style: t.labelMedium.copyWith(
                                color: c.textOnChoice,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _TripFareChip(
                  label: chip,
                  background: c.bgChoiceTile,
                  foreground: c.textChoiceAccent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The word in a pill ("Trip fare").
class _TripFareChip extends StatelessWidget {
  const _TripFareChip({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: TcSpacing.s12 * scale,
        vertical: TcSpacing.s4 * scale,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: TcRadius.fullAll,
      ),
      child: Text(
        label,
        style: context.tcText.caption.copyWith(color: foreground),
      ),
    );
  }
}

/// "Online payment" / "Cash": a small heading above a group of rows.
class PaymentSectionLabel extends StatelessWidget {
  const PaymentSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: context.tcText.caption.copyWith(
          color: context.tcColors.textSecondary,
        ),
      ),
    );
  }
}

/// One way to pay: icon tile, name, how it works, and a radio.
///
/// The whole row is one radio button for screen readers. [trailing] (the
/// delete button on the saved card) stays a separate button beside it.
class PaymentMethodTile extends StatelessWidget {
  const PaymentMethodTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.icon,
    this.logo,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  /// Asset from `AppIcons` shown in the tile; or [logo] for a brand logo.
  final String? icon;

  /// Replaces the icon tile's contents (a brand logo). Fills the tile.
  final Widget? logo;

  /// A button at the end of the row, after the radio.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    final borderWidth = selected ? _selectedBorder : _rowBorder;
    // The border is thicker when selected; the padding gives that back so
    // every row is the same height.
    final inset = (_selectedBorder - borderWidth) / 2;

    final row = Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        (_rowPaddingH + inset) * scale,
        (_rowPaddingV + inset) * scale,
        ((trailing == null ? _rowPaddingH : TcSpacing.s4) + inset) * scale,
        (_rowPaddingV + inset) * scale,
      ),
      decoration: BoxDecoration(
        color: selected ? c.bgBrandSubtle : c.bgSurfaceRaised,
        borderRadius: TcRadius.mdAll,
        border: Border.all(
          color: selected ? c.borderStrong : c.borderSubtle,
          width: borderWidth,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: _rowInnerHeight * scale),
        child: Row(
          children: [
            // Icon, words and radio are one radio button for a screen reader;
            // the delete button beside them is its own button.
            Expanded(
              child: Semantics(
                checked: selected,
                inMutuallyExclusiveGroup: true,
                label: '$title, $subtitle',
                onTap: onTap,
                excludeSemantics: true,
                child: Row(
                  spacing: TcSpacing.s12 * scale,
                  children: [
                    Container(
                      width: _tileSize * scale,
                      height: _tileSize * scale,
                      clipBehavior: Clip.antiAlias,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? c.bgSurfaceRaised : c.bgBrandSubtle,
                        borderRadius: TcRadius.smAll,
                      ),
                      child: logo ??
                          TcIcon(icon!, size: _tileIcon, color: c.textBrand),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: t.labelMedium.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                          Text(
                            subtitle,
                            style: t.caption.copyWith(color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    _Radio(selected: selected),
                  ],
                ),
              ),
            ),
            if (trailing != null) ...[
              SizedBox(width: TcSpacing.s12 * scale),
              trailing!,
            ],
          ],
        ),
      ),
    );

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: TcRadius.mdAll,
        excludeFromSemantics: true,
        child: row,
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  static const double _size = TcSizes.icon;
  static const double _dot = TcSpacing.s8;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    return Container(
      width: _size * scale,
      height: _size * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? c.bgBrand : null,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? c.bgBrand : c.borderDefault,
          width: TcBorders.medium,
        ),
      ),
      child: selected
          ? Container(
              width: _dot * scale,
              height: _dot * scale,
              decoration: BoxDecoration(
                color: c.textOnBrand,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}

/// The red delete button at the end of the saved card's row.
class PaymentDeleteButton extends StatelessWidget {
  const PaymentDeleteButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    return MergeSemantics(
      child: Semantics(
        button: true,
        label: label,
        child: InkResponse(
          onTap: onPressed,
          radius: TcSizes.touchMin * scale / 2,
          child: SizedBox.square(
            dimension: TcSizes.touchMin * scale,
            child: Center(
              child: ExcludeSemantics(
                child: Container(
                  width: _tileSize * scale,
                  height: _tileSize * scale,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.bgDangerSubtle,
                    borderRadius: TcRadius.smAll,
                  ),
                  child: TcIcon(
                    AppIcons.trash,
                    size: _tileIcon,
                    color: c.textDanger,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "+ Add new Visa": a dashed outline, 48 high.
class PaymentAddCardButton extends StatelessWidget {
  const PaymentAddCardButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          borderRadius: TcRadius.mdAll,
          child: CustomPaint(
            painter: _DashedBorderPainter(
              color: c.borderDefault,
              radius: TcRadius.md * scale,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: TcSizes.touchMin * scale,
                minWidth: double.infinity,
              ),
              child: Center(
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: TcSpacing.s16 * scale,
                    vertical: TcSpacing.s8 * scale,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: TcSpacing.s4 * scale,
                    children: [
                      TcIcon(AppIcons.plus,
                          size: TcSizes.icon, color: c.textBrand),
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: context.tcText.caption.copyWith(
                            color: c.textBrand,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What to give to pay outside the app: rows of label and value, each with a
/// copy button, then how to use them. Sits under the Fawry row once Pay is
/// tapped, and under the InstaPay row while it is selected.
class PaymentTransferPanel extends StatelessWidget {
  const PaymentTransferPanel({
    super.key,
    required this.rows,
    required this.instructions,
  });

  /// Label and value of each row, in order.
  final List<(String, String)> rows;
  final String instructions;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    final divider = Divider(
      height: 0,
      thickness: TcBorders.regular,
      color: c.borderSubtle,
    );
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: TcSpacing.s16 * scale,
      ),
      decoration: BoxDecoration(
        color: c.bgSurfaceRaised,
        borderRadius: TcRadius.mdAll,
        border: Border.all(color: c.borderSubtle, width: TcBorders.regular),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (label, value) in rows) ...[
            _CopyRow(label: label, value: value),
            divider,
          ],
          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              vertical: TcSpacing.s12 * scale,
            ),
            child: Text(
              instructions,
              style: context.tcText.caption.copyWith(color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: TcSizes.touchMin * context.tcScale,
      ),
      child: Row(
        spacing: TcSpacing.s8 * context.tcScale,
        children: [
          // Label at the start, value at the end; the label can take up to
          // two fifths of the room and the value three fifths, so a long value wraps instead of running out of the
          // card (large text).
          Expanded(
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: TcSpacing.s8 * context.tcScale,
                children: [
                  Flexible(
                    flex: 2,
                    child: Text(
                      label,
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                  ),
                  Flexible(
                    flex: 3,
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: t.labelMedium.copyWith(color: c.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // The label is the button's name: "Payment code", "Amount".
          Semantics(
            button: true,
            label: '$label, $value',
            excludeSemantics: true,
            onTap: () => Clipboard.setData(ClipboardData(text: value)),
            child: InkResponse(
              onTap: () => Clipboard.setData(ClipboardData(text: value)),
              radius: TcSizes.touchMin * context.tcScale / 2,
              child: SizedBox.square(
                dimension: TcSizes.touchMin * context.tcScale,
                child: Center(
                  child: TcIcon(
                    AppIcons.copy,
                    size: TcSizes.icon,
                    color: c.textBrand,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  static const double _width = TcBorders.regular;
  static const double _dash = TcSpacing.s4;
  static const double _gap = TcSpacing.s4;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = _width / 2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
              inset, inset, size.width - _width, size.height - _width),
          Radius.circular(radius),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width;
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + _dash), paint);
        distance += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}
