import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// What the offer's status box says: the assistant accepts the client's price,
/// or has made a counteroffer that isn't agreed yet.
enum OfferStatusKind { acceptsPrice, counteroffer }

/// One assistant's offer on C23.
///
/// A raised card holding the assistant's avatar, name and rating, a status box,
/// the offer's actions and a link to the full profile. A counteroffer is
/// highlighted with a 2px warning border (and a warning-coloured status box),
/// so it never relies on colour alone: its label says "Counteroffer".
class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.initials,
    required this.name,
    required this.meta,
    required this.statusKind,
    required this.statusLabel,
    required this.statusValue,
    required this.actions,
    required this.viewProfileLabel,
    this.onViewProfile,
  });

  final String initials;
  final String name;

  /// Rating, reviews and distance, e.g. "4.8 · 126 reviews · 2 km".
  final String meta;
  final OfferStatusKind statusKind;
  final String statusLabel;
  final String statusValue;
  final List<OfferAction> actions;
  final String viewProfileLabel;
  final VoidCallback? onViewProfile;

  static const double _avatarSize = 56;
  static const double _starSize = 16;
  static const double _linkIconSize = 20;

  /// Figma gap between the name and the rating line.
  static const double _titleGap = 2;

  /// Figma gap between the card's rows (not on the 4-point grid).
  static const double _rowGap = 14;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final highlighted = statusKind == OfferStatusKind.counteroffer;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: '$name. $meta. $statusLabel. $statusValue',
      child: Container(
        // The sides don't grow with large text, which needs the width.
        padding: EdgeInsets.symmetric(
          horizontal: TcSpacing.s16 * math.min(1, scale),
          vertical: TcSpacing.s16 * scale,
        ),
        decoration: BoxDecoration(
          color: colors.bgSurfaceRaised,
          borderRadius: TcRadius.lgAll,
          border: Border.all(
            color: highlighted ? colors.textWarning : colors.borderSubtle,
            width: highlighted ? TcBorders.medium : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _rowGap * scale,
          children: [
            ExcludeSemantics(
              child: TcWordRow(
                gap: TcSpacing.s12 * scale,
                stackedGap: TcSpacing.s8 * scale,
                leading: Container(
                  width: _avatarSize * scale,
                  height: _avatarSize * scale,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.bgBrandSubtle,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initials,
                    style: text.titleMedium.copyWith(color: colors.textBrand),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: _titleGap * scale,
                  children: [
                    Text(
                      name,
                      style: text.titleMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    Row(
                      spacing: TcSpacing.s4 * scale,
                      children: [
                        TcIcon(
                          AppIcons.starFilled,
                          size: _starSize,
                          color: colors.textWarning,
                        ),
                        Expanded(
                          child: Text(
                            meta,
                            style: text.bodyMedium.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            _OfferStatusBox(
              kind: statusKind,
              label: statusLabel,
              value: statusValue,
            ),
            _OfferActions(actions: actions),
            TcButton(
              label: viewProfileLabel,
              variant: TcButtonVariant.tertiary,
              trailingIcon: AppIcons.chevronRight,
              trailingIconSize: _linkIconSize,
              contentGap: TcSpacing.s4,
              minHeight: TcSizes.touchMin,
              labelStyle: text.labelMedium,
              onPressed: onViewProfile ?? () {},
            ),
          ],
        ),
      ),
    );
  }
}

/// One action of an [OfferCard]: Accept is the primary, the rest are outlined.
class OfferAction {
  const OfferAction({
    required this.label,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;
}

class _OfferStatusBox extends StatelessWidget {
  const _OfferStatusBox({
    required this.kind,
    required this.label,
    required this.value,
  });

  final OfferStatusKind kind;
  final String label;
  final String value;

  static const double _labelGap = 2;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final accepts = kind == OfferStatusKind.acceptsPrice;
    final accent = accepts ? colors.textSuccess : colors.textWarning;

    return ExcludeSemantics(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: TcSpacing.s12 * math.min(1, scale),
          vertical: TcSpacing.s12 * scale,
        ),
        decoration: BoxDecoration(
          color: accepts ? colors.bgSuccessSubtle : colors.bgWarningSubtle,
          borderRadius: TcRadius.mdAll,
        ),
        child: TcWordRow(
          gap: TcSpacing.s12 * scale,
          stackedGap: TcSpacing.s8 * scale,
          leading: TcIcon(
            accepts ? AppIcons.check : AppIcons.users,
            color: accent,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _labelGap * scale,
            children: [
              Text(
                label,
                style: text.labelMedium.copyWith(color: accent),
              ),
              Text(
                value,
                style: text.titleMedium.copyWith(color: colors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The actions side by side, as designed. If a label would not fit on one
/// line (large text, long translation) they stack instead, so no label is
/// ever clipped or squeezed.
class _OfferActions extends StatelessWidget {
  const _OfferActions({required this.actions});

  final List<OfferAction> actions;

  /// Figma: the filled button is ~2.5% narrower than the outlined ones beside
  /// it (148 vs 152 wide in a two-up row), so it gets a slightly smaller share.
  static const int _primaryFlex = 975;
  static const int _secondaryFlex = 1000;

  int _flex(OfferAction action) =>
      action.primary ? _primaryFlex : _secondaryFlex;

  @override
  Widget build(BuildContext context) {
    final scale = context.tcScale;
    final gap = TcSpacing.s8 * scale;
    final style = context.tcText.labelLarge;
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final totalFlex = actions.fold<int>(0, (sum, a) => sum + _flex(a));

    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth - gap * (actions.length - 1);
        final fitsInRow = actions.every((action) {
          final painter = TextPainter(
            text: TextSpan(text: action.label, style: style),
            textDirection: direction,
            textScaler: textScaler,
            maxLines: 1,
          )..layout();
          final width = painter.width;
          painter.dispose();
          return width <= room * _flex(action) / totalFlex;
        });

        TcButton button(OfferAction action) => TcButton(
              label: action.label,
              variant: action.primary
                  ? TcButtonVariant.primary
                  : TcButtonVariant.secondary,
              // Labels sit edge to edge in the narrow three-up row, as designed.
              horizontalPadding: fitsInRow ? 0 : TcSpacing.s24,
              onPressed: action.onPressed,
            );

        if (fitsInRow) {
          return Row(
            spacing: gap,
            children: [
              for (final a in actions)
                Expanded(flex: _flex(a), child: button(a)),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [for (final a in actions) button(a)],
        );
      },
    );
  }
}
