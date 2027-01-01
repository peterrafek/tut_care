import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';

/// One line of a card: the text and whether the plan includes it. A line that
/// isn't included shows an X and is read as the text alone (the text itself
/// says "not included").
class PlanCardLine {
  const PlanCardLine(this.text, {this.included = true});

  final String text;
  final bool included;
}

/// One plan: name (with the Most popular badge), tagline, price, features and
/// button.
///
/// Figma: a card with 20px padding, 12px between its parts, a 1.5px
/// `border/default` outline, radius lg. The recommended plan is highlighted
/// as the selected cards are: 3px `border/strong` on `bg/brand-subtle`.
/// A plan that can't be bought on the chosen period is dimmed (disabled
/// text, `border/subtle`) and its button is disabled.
///
/// Reads as: name, tagline, price, each feature, button.
class PlanCard extends StatelessWidget {
  const PlanCard({
    super.key,
    required this.name,
    required this.tagline,
    required this.price,
    required this.features,
    required this.buttonLabel,
    required this.onPressed,
    this.priceSemanticLabel,
    this.badge,
    this.highlighted = false,
    this.enabled = true,
  });

  final String name;

  /// Under the name: "Regular daily use".
  final String tagline;
  final String price;

  /// Spoken instead of [price] (e.g. when the price is a dash).
  final String? priceSemanticLabel;
  final List<PlanCardLine> features;
  final String buttonLabel;

  /// Null disables the button.
  final VoidCallback? onPressed;

  /// The "Most popular" badge, shown next to the name.
  final String? badge;
  final bool highlighted;

  /// False dims the card and its button.
  final bool enabled;

  static const double _titleRowMin = 28;
  static const double _featureIcon = 20;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;

    final primary = enabled ? c.textPrimary : c.textDisabled;
    final emphasised = highlighted && enabled;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          // The sides don't grow with large text, which needs the width.
          horizontal: TcSpacing.s20 * math.min(1, scale),
          vertical: TcSpacing.s20 * scale,
        ),
        decoration: BoxDecoration(
          // A dimmed card keeps the plain surface so its disabled button
          // (bg/disabled) still shows as a button.
          color: emphasised ? c.bgBrandSubtle : c.bgSurfaceRaised,
          borderRadius: TcRadius.lgAll,
          border: Border.all(
            color: !enabled
                ? c.borderSubtle
                : emphasised
                    ? c.borderStrong
                    : c.borderDefault,
            width: emphasised ? TcBorders.focus : TcBorders.regular,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: TcSpacing.s12 * scale,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: _titleRowMin * scale),
              child: _TitleRow(
                name: name,
                style: t.titleMedium.copyWith(color: primary),
                badge: badge,
              ),
            ),
            Text(
              tagline,
              style: t.bodyMedium.copyWith(
                color: enabled ? c.textSecondary : c.textDisabled,
              ),
            ),
            Semantics(
              label: priceSemanticLabel,
              excludeSemantics: priceSemanticLabel != null,
              child: TcWholeWords(
                child: Text(
                  price,
                  style: t.titleLarge.copyWith(color: primary),
                ),
              ),
            ),
            for (final feature in features)
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: 24 * scale),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: TcSpacing.s8 * math.min(1, scale),
                  children: [
                    // Centred on the first line of text.
                    ExcludeSemantics(
                      child: SizedBox(
                        height: 24 * scale,
                        child: Center(
                          child: TcIcon(
                            feature.included
                                ? AppIcons.check
                                : AppIcons.closeSmall,
                            size: _featureIcon,
                            color: !enabled
                                ? c.textDisabled
                                : feature.included
                                    ? c.textSuccess
                                    : c.textDanger,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: TcWholeWords(
                        child: Text(
                          feature.text,
                          style: t.bodyMedium.copyWith(color: primary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(height: TcSpacing.s8 * scale),
            TcButton(
              label: buttonLabel,
              variant: highlighted
                  ? TcButtonVariant.primary
                  : TcButtonVariant.secondary,
              // 16 instead of 24 either side, so the longer Arabic labels
              // fit on one line in every card.
              horizontalPadding: TcSpacing.s16,
              onPressed: enabled ? onPressed : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// The name with the badge next to it, or under it once a word of either
/// doesn't fit in its half.
class _TitleRow extends StatelessWidget {
  const _TitleRow({
    required this.name,
    required this.style,
    required this.badge,
  });

  final String name;
  final TextStyle style;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    final gap = TcSpacing.s8 * scale;
    final title = Text(name, style: style);
    final label = badge;
    if (label == null) return TcWholeWords(child: title);

    return LayoutBuilder(
      builder: (context, constraints) {
        final half = (constraints.maxWidth - gap) / 2;
        final fits = measureText(context, name, style).word <= half &&
            _Badge.minWidth(context, label) <= half;
        if (!fits) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: TcSpacing.s4 * scale,
            children: [
              TcWholeWords(child: title),
              _Badge(label: label),
            ],
          );
        }
        return Row(
          spacing: gap,
          children: [
            Expanded(child: title),
            Flexible(child: _Badge(label: label)),
          ],
        );
      },
    );
  }
}

/// "Most popular": a `bg/brand` pill, 12px either side, 4px above and below
/// the Caption text (28 high in English).
class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  /// With its longest word whole.
  static double minWidth(BuildContext context, String label) =>
      measureText(context, label, context.tcText.caption).word +
      2 * TcSpacing.s12 * context.tcScale;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;

    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: TcSpacing.s12 * scale,
        vertical: TcSpacing.s4 * scale,
      ),
      decoration: BoxDecoration(
        color: c.bgBrand,
        borderRadius: TcRadius.fullAll,
      ),
      child: TcWholeWords(
        child: Text(
          label,
          style: context.tcText.caption.copyWith(color: c.textOnBrand),
        ),
      ),
    );
  }
}
