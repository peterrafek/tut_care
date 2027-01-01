import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Top card of C23: how many offers arrived so far.
///
/// `bg/brand-subtle` card with a 48px brand circle holding the "users" icon,
/// a title and a one-line message that wraps when there is no room.
class RequestSummaryCard extends StatelessWidget {
  const RequestSummaryCard({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  static const double _badgeSize = 48;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return MergeSemantics(
      child: Container(
        padding: EdgeInsets.symmetric(
          // The sides don't grow with large text, which needs the width.
          horizontal: TcSpacing.s16 * math.min(1, scale),
          vertical: TcSpacing.s16 * scale,
        ),
        decoration: BoxDecoration(
          color: colors.bgBrandSubtle,
          borderRadius: TcRadius.lgAll,
          border: Border.all(color: colors.bgBrandSubtle),
        ),
        child: TcWordRow(
          gap: TcSpacing.s12 * scale,
          leading: ExcludeSemantics(
            child: Container(
              width: _badgeSize * scale,
              height: _badgeSize * scale,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.bgBrand,
                shape: BoxShape.circle,
              ),
              child: TcIcon(AppIcons.users, color: colors.textOnBrand),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: text.titleMedium.copyWith(color: colors.textPrimary),
              ),
              Text(
                message,
                style: text.bodyMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
