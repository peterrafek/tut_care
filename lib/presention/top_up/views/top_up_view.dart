import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/subscription/subscription_plan.dart';
import '../../../api/subscription/subscription_repository.dart';
import '../../../core/di/di.dart';
import '../../../core/l10n/count_text.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/l10n/tc_digits.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../checkout/views/checkout_parts.dart';
import '../../checkout/views_model/checkout_state.dart';
import '../views_model/top_up_cubit.dart';
import '../views_model/top_up_intent.dart';
import '../views_model/top_up_state.dart';

/// "Add extra balance": the four top-up packs, bought through Google Play.
///
/// A Free user can't top up: the screen says so and offers the plans. The
/// extra balance is used only after the plan's own limit and is valid for
/// three months; the backend credits it after it verified the purchase.
class TopUpView extends StatelessWidget {
  const TopUpView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TopUpCubit(getIt<SubscriptionRepository>()),
      child: const _Body(),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  static String _packLabel(BuildContext context, TopUpPack pack) =>
      switch (pack.kind) {
        TopUpKind.images => countText(context, CountUnit.image, pack.amount),
        TopUpKind.speech => LocaleKeys.subscriptionTopUpSpeech
            .tr(args: [context.localDigits('${pack.amount}')]),
      };

  static String _price(BuildContext context, TopUpPack pack) =>
      LocaleKeys.subscriptionTopUpPrice
          .tr(args: [context.localDigits('${pack.priceEgp}')]);

  Widget? _notice(BuildContext context, TopUpState state) {
    switch (state.status) {
      case PurchaseStatus.idle:
        return null;
      case PurchaseStatus.confirming:
        return CheckoutNotice(
          kind: CheckoutNoticeKind.info,
          message: LocaleKeys.checkoutConfirming.tr(),
        );
      case PurchaseStatus.pending:
        return CheckoutNotice(
          kind: CheckoutNoticeKind.info,
          message: LocaleKeys.checkoutPending.tr(),
        );
      case PurchaseStatus.failed:
        return CheckoutNotice(
          kind: CheckoutNoticeKind.error,
          message: LocaleKeys.checkoutFailed.tr(),
        );
      case PurchaseStatus.subscribed:
        final extra = state.balance;
        if (extra == null) return null;
        final parts = [
          if (extra.images > 0)
            countText(context, CountUnit.image, extra.images),
          if (extra.speechMinutes > 0)
            countText(context, CountUnit.minute, extra.speechMinutes),
        ];
        return CheckoutNotice(
          kind: CheckoutNoticeKind.success,
          message: LocaleKeys.mySubscriptionExtraBalance.tr(
            args: [
              parts.join(' + '),
              context.localDigits(
                DateFormat.yMMMMd(context.locale.toString())
                    .format(extra.validUntil),
              ),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: c.bgCanvas,
        body: BlocBuilder<TopUpCubit, TopUpState>(
          builder: (context, state) {
            final notice = _notice(context, state);
            return Column(
              children: [
                Expanded(
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        TcAppBar(title: LocaleKeys.topUpTitle.tr()),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsetsDirectional.fromSTEB(
                              TcSpacing.s24 * scale,
                              TcSpacing.s8 * scale,
                              TcSpacing.s24 * scale,
                              TcSpacing.s24 * scale,
                            ),
                            child: TcContentWidth(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: TcSpacing.s16 * scale,
                                children: [
                                  if (!state.canTopUp)
                                    Semantics(
                                      liveRegion: true,
                                      child: Text(
                                        LocaleKeys.topUpFreePrompt.tr(),
                                        style: t.bodyLarge
                                            .copyWith(color: c.textPrimary),
                                      ),
                                    )
                                  else ...[
                                    // ignore: use_null_aware_elements
                                    if (notice != null) notice,
                                    for (final pack in state.packs)
                                      _PackTile(
                                        label: _packLabel(context, pack),
                                        price: _price(context, pack),
                                        enabled: !state.busy,
                                        onTap: () =>
                                            context.read<TopUpCubit>().doIntent(
                                                  intent: BuyTopUpIntent(pack),
                                                ),
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!state.canTopUp)
                  TcStickyActions(
                    child: TcContentWidth(
                      child: TcButton(
                        label: LocaleKeys.topUpSeePlans.tr(),
                        onPressed: () => Navigator.of(context)
                            .pushNamed(RouteNames.subscription),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// One pack: its size at the start, its price at the end. One tap target,
/// read as "50 images, 35 EGP".
class _PackTile extends StatelessWidget {
  const _PackTile({
    required this.label,
    required this.price,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String price;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    return Semantics(
      button: true,
      enabled: enabled,
      label: '$label, $price',
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: Material(
        color: c.bgSurfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: TcRadius.mdAll,
          side: BorderSide(color: c.borderDefault, width: TcBorders.regular),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: TcRadius.mdAll,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: TcSizes.listRowMin * scale,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: TcSpacing.s16 * scale,
                vertical: TcSpacing.s12 * scale,
              ),
              child: Row(
                spacing: TcSpacing.s16 * scale,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: t.labelLarge.copyWith(color: c.textPrimary),
                    ),
                  ),
                  Text(
                    price,
                    style: t.labelLarge.copyWith(color: c.textBrand),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
