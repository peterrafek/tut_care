import 'dart:ui' show PathMetric;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../views/subscription_sheet.dart';

// The pieces of the demo payment sheet. Debug builds only (see `DemoStore`).

/// "Google Play" on top of the demo sheet, with a back arrow on the second
/// step, and the line under it.
class DemoStoreHeader extends StatelessWidget {
  const DemoStoreHeader({super.key, this.onBack});

  final VoidCallback? onBack;

  static const double _height = 52;
  static const double _backHeight = 56;

  /// The arrow's 48 box starts here, so the arrow itself sits on the margin.
  static const double _backStart = 10;
  static const double _backGap = 2;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final back = onBack;
    final slot = TcSizes.touchMin * scale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (back == null ? _height : _backHeight) * scale,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: back == null
                  ? SubscriptionSheet.side(context)
                  : _backStart * scale,
              end: SubscriptionSheet.side(context),
            ),
            child: Row(
              spacing: _backGap * scale,
              children: [
                if (back != null)
                  MergeSemantics(
                    child: Semantics(
                      label: LocaleKeys.commonBack.tr(),
                      child: IconButton(
                        onPressed: back,
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints.tight(Size.square(slot)),
                        style: const ButtonStyle(
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: TcIcon(
                          AppIcons.chevronLeft,
                          color: colors.textPrimary,
                          matchTextDirection: true,
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: Text(
                    LocaleKeys.demoStoreName.tr(),
                    style: context.tcText.bodyMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const DemoStoreLine(),
      ],
    );
  }
}

/// A 1px line from edge to edge.
class DemoStoreLine extends StatelessWidget {
  const DemoStoreLine({super.key});

  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, thickness: 1, color: context.tcColors.borderSubtle);
}

/// A block of the sheet between two lines, inside the side margins.
class DemoStoreSection extends StatelessWidget {
  const DemoStoreSection({
    super.key,
    required this.top,
    required this.bottom,
    required this.children,
  });

  final double top;
  final double bottom;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        SubscriptionSheet.side(context),
        top * scale,
        SubscriptionSheet.side(context),
        bottom * scale,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// An icon on a `bg/brand-subtle` rounded square.
class DemoStoreTile extends StatelessWidget {
  const DemoStoreTile({
    super.key,
    required this.icon,
    required this.size,
    required this.iconSize,
  });

  final String icon;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    return Container(
      width: size * scale,
      height: size * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.bgBrandSubtle,
        borderRadius: TcRadius.mdAll,
      ),
      child: TcIcon(icon, size: iconSize, color: colors.bgBrand),
    );
  }
}

/// "+ Add new Visa" in a dashed outline.
class DemoAddCardButton extends StatelessWidget {
  const DemoAddCardButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final label = LocaleKeys.addCardTitle.tr();
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: CustomPaint(
        painter: _DashedOutline(color: colors.bgBrand),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            borderRadius: TcRadius.mdAll,
            child: Container(
              constraints: BoxConstraints(minHeight: TcSizes.touchMin * scale),
              alignment: Alignment.center,
              padding: EdgeInsets.all(TcSpacing.s8 * scale),
              child: Text(
                '+ $label',
                textAlign: TextAlign.center,
                style: context.tcText.labelMedium.copyWith(
                  color: colors.bgBrand,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedOutline extends CustomPainter {
  const _DashedOutline({required this.color});

  final Color color;

  static const double _width = 1;
  static const double _dash = 3;
  static const double _gap = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(
        TcRadius.mdAll.toRRect((Offset.zero & size).deflate(_width / 2)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width;
    for (final PathMetric metric in outline.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _dash + _gap) {
        canvas.drawPath(metric.extractPath(at, at + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedOutline old) => old.color != color;
}
