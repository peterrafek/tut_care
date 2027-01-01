import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../assistant_profile/views/profile_header.dart' show starsLabel;

/// The "Completed" pill: a shield, then the word, on `bg/success-subtle`.
class CompletedChip extends StatelessWidget {
  const CompletedChip({super.key, required this.label});

  final String label;

  /// Figma: 12 either side, 6 above and below the text (32 high in English),
  /// 8 between the icon and the word.
  static const double _iconSize = 16;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: TcSpacing.s12 * scale,
          vertical: 6 * scale,
        ),
        decoration: BoxDecoration(
          color: colors.bgSuccessSubtle,
          borderRadius: TcRadius.fullAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: TcSpacing.s8 * scale,
          children: [
            ExcludeSemantics(
              child: TcIcon(
                AppIcons.shieldCheck,
                size: _iconSize,
                color: colors.textSuccess,
              ),
            ),
            Flexible(
              child: TcWholeWords(
                child: Text(
                  label,
                  style: context.tcText.caption.copyWith(
                    color: colors.textSuccess,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The raised card with the agreed price and the time, a 1px line between.
class ServiceDetailsCard extends StatelessWidget {
  const ServiceDetailsCard({
    super.key,
    required this.priceLabel,
    required this.priceValue,
    required this.timeLabel,
    required this.timeValue,
    this.priceIcon = AppIcons.wallet,
    this.timeIcon = AppIcons.clock,
  });

  /// The icons of the two rows: a wallet and a clock on C30.
  final String priceIcon;
  final String timeIcon;

  final String priceLabel;
  final String priceValue;
  final String timeLabel;
  final String timeValue;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return Container(
      // The sides don't grow with large text, which needs the width.
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: TcSpacing.s16 * math.min(1, scale),
        vertical: TcSpacing.s16 * scale,
      ),
      decoration: BoxDecoration(
        color: colors.bgSurfaceRaised,
        borderRadius: TcRadius.lgAll,
        border: Border.all(color: colors.borderSubtle),
        boxShadow: TcShadows.elevation1(colors.shadow),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _DetailRow(
            icon: priceIcon,
            label: priceLabel,
            value: priceValue,
            valueStyle: text.titleMedium.copyWith(color: colors.textPrimary),
          ),
          SizedBox(height: TcSpacing.s8 * scale),
          Divider(height: 1, thickness: 1, color: colors.borderSubtle),
          SizedBox(height: TcSpacing.s8 * scale),
          _DetailRow(
            icon: timeIcon,
            label: timeLabel,
            value: timeValue,
            valueStyle: text.labelMedium.copyWith(color: colors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueStyle,
  });

  final String icon;
  final String label;
  final String value;
  final TextStyle valueStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return MergeSemantics(
      child: Padding(
        // Figma: 2 above and below the text, so the row is 32 and 28 high in
        // English and grows with Arabic's taller lines.
        padding: EdgeInsets.symmetric(vertical: 2 * scale),
        child: TcWordRow(
          gap: TcSpacing.s12 * scale,
          stackedGap: TcSpacing.s4 * scale,
          whenStacked: TcWordRowTrailing.belowEnd,
          // The value takes the room it needs, up to two thirds of the row,
          // so a short label never wraps.
          maxTrailingShare: 2 / 3,
          leading: ExcludeSemantics(
            child: TcIcon(icon, size: 20, color: colors.textSecondary),
          ),
          trailing: Text(value, textAlign: TextAlign.end, style: valueStyle),
          child: Text(
            label,
            style: context.tcText.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Five stars to choose from, starting at [rating], with the choice in words
/// below.
///
/// The design only has the words for [rating] ([valueLabel]); any other
/// choice reads "3 out of 5 stars". It stays on the screen: nothing sends a
/// rating yet.
class RatingStars extends StatefulWidget {
  const RatingStars({
    super.key,
    required this.rating,
    required this.valueLabel,
  });

  final int rating;
  final String valueLabel;

  /// Figma: 34px stars in 48px targets with 12 between, centred.
  static const double _star = 34;
  static const int count = 5;

  @override
  State<RatingStars> createState() => _RatingStarsState();
}

class _RatingStarsState extends State<RatingStars> {
  late int _rating = widget.rating;

  void _choose(int stars) => setState(() => _rating = stars);

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    const count = RatingStars.count;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      // Figma: 19 between the stars and the rating in words.
      spacing: 19 * scale,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            // 12 between the targets, less on a narrow screen so all five
            // keep their 48. Larger than fits, they shrink together.
            final target =
                math.min(TcSizes.touchMin * scale, box.maxWidth / count);
            final gap = ((box.maxWidth - count * target) / (count - 1))
                .clamp(0.0, TcSpacing.s12 * scale);
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: gap,
              children: [
                for (var stars = 1; stars <= count; stars++)
                  // One of five choices: "4 out of 5 stars, selected".
                  Semantics(
                    button: true,
                    inMutuallyExclusiveGroup: true,
                    selected: stars == _rating,
                    label: starsLabel(context, stars),
                    onTap: () => _choose(stars),
                    child: ExcludeSemantics(
                      child: InkResponse(
                        onTap: () => _choose(stars),
                        radius: target / 2,
                        child: SizedBox.square(
                          dimension: target,
                          child: Center(
                            child: TcIcon(
                              stars <= _rating
                                  ? AppIcons.starFilled
                                  : AppIcons.star,
                              size: RatingStars._star *
                                  target /
                                  (TcSizes.touchMin * scale),
                              color: stars <= _rating
                                  ? colors.textWarning
                                  : colors.textDisabled,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        TcWholeWords(
          child: Text(
            _rating == widget.rating
                ? widget.valueLabel
                : starsLabel(context, _rating),
            textAlign: TextAlign.center,
            style: context.tcText.labelMedium.copyWith(color: colors.textBrand),
          ),
        ),
      ],
    );
  }
}
