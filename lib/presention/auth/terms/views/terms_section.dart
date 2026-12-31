import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/tc_digits.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../terms_data/terms_document.dart';
import 'legal_text.dart';

/// A section of the terms: its title row, and its text below it when open.
///
/// The whole row opens and closes it. To a screen reader the row is a button
/// that says whether it is expanded, and a heading to jump to.
class TermsSection extends StatefulWidget {
  const TermsSection({
    super.key,
    required this.title,
    required this.blocks,
    required this.open,
    required this.onTap,
  });

  final String title;

  /// Its text, or empty while it is being read from the app.
  final List<TermsBlock> blocks;
  final bool open;
  final VoidCallback onTap;

  @override
  State<TermsSection> createState() => _TermsSectionState();
}

class _TermsSectionState extends State<TermsSection>
    with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 200);

  /// Design: a row is 52 high, with 14 above and below its title. The Arabic
  /// token has a line 1 higher than the design, so it gets 1 less around it.
  static const double _rowHeight = 52;
  static const double _rowPadding = 14;
  static const double _rowPaddingArabic = 13;

  /// Design: the arrow ends 14 from the card's edge, the title starts at 16.
  static const double _arrowMargin = 14;

  /// Between bullets, as between the key points.
  static const double _bulletGap = 6;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
    value: widget.open ? 1 : 0,
  );
  late final Animation<double> _size = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  @override
  void didUpdateWidget(TermsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.open == widget.open) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = widget.open ? 1 : 0;
    } else if (widget.open) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _row(context),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => _controller.isDismissed
              ? const SizedBox.shrink()
              : ClipRect(
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    heightFactor: _size.value,
                    child: _text(context),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    // The sides don't grow with large text, which needs the width.
    final side = math.min(1.0, scale);
    // 16/24 SemiBold in English, 16/25 Medium in Arabic.
    final style = context.isArabic
        ? text.labelMedium.copyWith(fontWeight: FontWeight.w500)
        : text.bodyMedium.copyWith(fontWeight: FontWeight.w600);

    return MergeSemantics(
      child: Semantics(
        button: true,
        header: true,
        expanded: widget.open,
        child: InkWell(
          onTap: widget.onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: _rowHeight * scale),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: (context.isArabic ? _rowPaddingArabic : _rowPadding) *
                    scale,
              ),
              child: TcWordRow(
                gap: TcSpacing.s20 * side,
                padding: _arrowMargin * side,
                trailing: RotatedBox(
                  quarterTurns: widget.open ? 2 : 0,
                  child: TcIcon(
                    AppIcons.chevronDown,
                    color: colors.textSecondary,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: (TcSpacing.s16 - _arrowMargin) * side,
                  ),
                  child: Text(
                    widget.title,
                    style: style.copyWith(color: colors.textPrimary),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _text(BuildContext context) {
    final scale = context.tcScale;
    final side = TcSpacing.s16 * math.min(1.0, scale);
    final blocks = widget.blocks;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        side,
        0,
        side,
        TcSpacing.s16 * scale,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, block) in blocks.indexed)
            Padding(
              padding: EdgeInsetsDirectional.only(
                top: switch (i) {
                  0 => 0,
                  _ when block.bullet && blocks[i - 1].bullet =>
                    _bulletGap * scale,
                  _ => TcSpacing.s12 * scale,
                },
              ),
              child: LegalText(block),
            ),
        ],
      ),
    );
  }
}
