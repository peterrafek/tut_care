import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// One assistant: radio, name and voice at the start (tapping chooses it),
/// and a separate round play button at the end.
///
/// Selected = 3px `border/strong`, tinted fill and a checked radio, as on the
/// shared selectable card.
class AssistantCard extends StatelessWidget {
  const AssistantCard({
    super.key,
    required this.name,
    required this.voice,
    required this.playLabel,
    required this.selected,
    required this.semanticHint,
    required this.onSelect,
    required this.onPlay,
  });

  final String name;
  final String voice;

  /// What a screen reader calls the play button.
  final String playLabel;
  final bool selected;
  final String semanticHint;
  final VoidCallback onSelect;
  final VoidCallback onPlay;

  static const double _radio = 28;
  static const double _radioCheck = 18;
  static const double playSize = 56;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    final vertical = TcSpacing.s12 * scale;

    final choice = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        TcSpacing.s16 * scale,
        vertical,
        TcSpacing.s12 * scale,
        vertical,
      ),
      child: Row(
        spacing: TcSpacing.s12 * scale,
        children: [
          Container(
            width: _radio * scale,
            height: _radio * scale,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? c.bgBrand : null,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? c.borderStrong : c.borderDefault,
                width: TcBorders.medium,
              ),
            ),
            child: selected
                ? TcIcon(
                    AppIcons.check,
                    size: _radioCheck,
                    color: c.textOnBrand,
                  )
                : null,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2 * scale,
              children: [
                Text(
                  name,
                  style: t.labelLarge.copyWith(color: c.textPrimary),
                ),
                Text(
                  voice,
                  style: t.bodyMedium.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: selected ? c.bgBrandSubtle : c.bgSurfaceRaised,
        borderRadius: TcRadius.lgAll,
        border: Border.all(
          color: selected ? c.borderStrong : c.borderDefault,
          width: selected ? TcBorders.focus : TcBorders.regular,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                checked: selected,
                inMutuallyExclusiveGroup: true,
                hint: semanticHint,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: onSelect,
                    borderRadius: TcRadius.lgAll,
                    child: choice,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              end: TcSpacing.s16 * scale,
              top: vertical,
              bottom: vertical,
            ),
            child: Semantics(
              button: true,
              label: playLabel,
              onTap: onPlay,
              excludeSemantics: true,
              child: Material(
                color: c.bgCanvas,
                shape: CircleBorder(
                  side: BorderSide(
                    color: c.borderDefault,
                    width: TcBorders.regular,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onPlay,
                  child: SizedBox.square(
                    dimension: playSize * scale,
                    child: Center(
                      child: TcIcon(AppIcons.play, color: c.textBrand),
                    ),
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
