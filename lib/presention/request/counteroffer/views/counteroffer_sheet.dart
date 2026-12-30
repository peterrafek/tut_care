import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/l10n/tc_digits.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../request_person/views/request_person_cards.dart';
import '../views_model/counteroffer_cubit.dart';
import '../views_model/counteroffer_intent.dart';
import '../views_model/counteroffer_state.dart';

/// What the counteroffer sheet needs to know about the offer it answers.
class CounterofferArgs {
  const CounterofferArgs({
    required this.counterpartName,
    required this.askedPrice,
    required this.yourPrice,
  });

  /// The offer shown on C23: Kareem asked for 100 EGP after a first offer of
  /// 80 EGP. The values are the design's sample content until offers come
  /// from the API.
  factory CounterofferArgs.designSample() => CounterofferArgs(
        counterpartName: LocaleKeys.yourRequestOffer2FirstName.tr(),
        askedPrice: 100,
        yourPrice: 80,
      );

  /// First name of the assistant who made the offer.
  final String counterpartName;

  /// What the assistant asks for, in EGP.
  final int askedPrice;

  /// What the client offered, in EGP.
  final int yourPrice;

  /// The sheet starts halfway between the two prices (90 for 80 and 100).
  int get initialPrice => ((askedPrice + yourPrice) / 2).round();
}

/// Opens C26 · Counteroffer sheet (client) over the current screen.
///
/// Completes with the new price when the client sends the counteroffer, and
/// with null when they cancel or dismiss the sheet.
Future<int?> showCounterofferSheet(
  BuildContext context, {
  required CounterofferArgs args,
}) {
  final colors = context.tcColors;
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    // The sheet paints its own background from the current theme, so it
    // follows a light/dark switch while it is open.
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: colors.bgOverlay.withValues(alpha: CounterofferSheet.scrim),
    // Doesn't stretch across a tablet.
    constraints: const BoxConstraints(maxWidth: TcSizes.contentMaxWidth),
    builder: (sheetContext) => ConstrainedBox(
      // Never taller than the space under the status bar, so a tall sheet
      // (large text) scrolls instead of covering it. The sheet itself runs
      // to the bottom edge of the screen.
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(sheetContext).height -
            MediaQuery.paddingOf(sheetContext).top,
      ),
      child: CounterofferSheet(args: args),
    ),
  );
}

/// C26 · Counteroffer sheet (client).
///
/// Opened from the Counter button of an offer on C23. The client sets a new
/// price in 1 EGP steps and sends it, or cancels.
class CounterofferSheet extends StatelessWidget {
  const CounterofferSheet({super.key, required this.args});

  final CounterofferArgs args;

  /// How much of `color/bg/overlay` darkens the screen behind the sheet.
  static const double scrim = 0.72;

  static const double _handleWidth = 40;
  static const double _handleHeight = 5;

  /// Figma: space above the handle and below the last button.
  static const double _topPadding = 12;
  static const double _bottomPadding = 32;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CounterofferCubit>(
      create: (_) => CounterofferCubit(args.initialPrice),
      child: BlocBuilder<CounterofferCubit, CounterofferState>(
        builder: (context, state) => _content(context, state),
      ),
    );
  }

  Widget _content(BuildContext context, CounterofferState state) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final cubit = context.read<CounterofferCubit>();

    String money(int amount) => LocaleKeys.counterofferPrice.tr(
          args: [context.localDigits('$amount')],
        );

    final title = LocaleKeys.counterofferTitle.tr(args: [args.counterpartName]);
    final newPrice = money(state.price);

    return TcSystemUiRegion(
      // The navigation bar continues the sheet.
      navigationBarColor: colors.bgSurfaceRaised,
      child: Material(
        color: colors.bgSurfaceRaised,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(TcRadius.lg),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.fromSTEB(
              TcSpacing.s24 * scale,
              _topPadding * scale,
              TcSpacing.s24 * scale,
              _bottomPadding * scale,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: TcSpacing.s16 * scale,
              children: [
                ExcludeSemantics(
                  child: Center(
                    child: Container(
                      width: _handleWidth * scale,
                      height: _handleHeight * scale,
                      decoration: BoxDecoration(
                        color: colors.borderDefault,
                        borderRadius: TcRadius.fullAll,
                      ),
                    ),
                  ),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: text.titleLarge.copyWith(color: colors.textPrimary),
                  ),
                ),
                Text(
                  LocaleKeys.counterofferSummary.tr(
                    args: [
                      args.counterpartName,
                      money(args.askedPrice),
                      money(args.yourPrice),
                    ],
                  ),
                  style: text.bodyLarge.copyWith(color: colors.textSecondary),
                ),
                RequestPriceCard(
                  price: newPrice,
                  caption: LocaleKeys.counterofferNewOfferCaption.tr(),
                  decreaseLabel: LocaleKeys.requestPersonDecreaseOffer.tr(),
                  increaseLabel: LocaleKeys.requestPersonIncreaseOffer.tr(),
                  onDecrease: state.price > 0
                      ? () =>
                          cubit.doIntent(intent: DecreaseCounterofferIntent())
                      : null,
                  onIncrease: () =>
                      cubit.doIntent(intent: IncreaseCounterofferIntent()),
                ),
                TcBanner(
                  title: LocaleKeys.counterofferBannerTitle.tr(),
                  message: LocaleKeys.counterofferBannerMessage.tr(
                    args: [args.counterpartName],
                  ),
                ),
                TcButton(
                  label: LocaleKeys.counterofferSend.tr(args: [newPrice]),
                  // Sending needs the offers API; for now the new price is handed
                  // back to whoever opened the sheet.
                  onPressed: () => Navigator.of(context).pop(state.price),
                ),
                TcButton(
                  label: LocaleKeys.counterofferCancel.tr(),
                  variant: TcButtonVariant.tertiary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
