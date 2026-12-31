import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../api/subscription/local_subscription_backend.dart';
import '../../../core/accessibility/tc_focus_on_open.dart';
import '../../../core/billing/demo_store.dart';
import '../../../core/constans/app_icons.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/l10n/tc_digits.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../views/subscription_sheet.dart';
import '../views_model/subscription_plan.dart';
import 'demo_card_form.dart';
import 'demo_store_parts.dart';

/// Opens the DEMO of Google Play's payment sheet over the current screen.
/// True when the user "paid", false when they closed it.
///
/// Debug builds only: it throws in a release build, where Google Play shows
/// its own sheet.
Future<bool> showDemoPaymentSheet(
  BuildContext context,
  String productId,
) async {
  DemoStore.ensureAvailable();
  final offer = LocalSubscriptionBackend.offerOf(productId);
  if (offer == null) throw ArgumentError.value(productId, 'productId');
  final paid = await showSubscriptionSheet<bool>(
    context,
    builder: (_) => DemoPaymentSheet(
      plan: offer.plan,
      period: offer.period,
      priceEgp: offer.priceEgp,
    ),
  );
  return paid ?? false;
}

/// A stand-in for Google Play's payment sheet: the plan and its real price, a
/// sample Visa, "Add new Visa" (a second step in the same sheet) and
/// Subscribe. Nothing is charged and nothing typed is kept.
class DemoPaymentSheet extends StatefulWidget {
  const DemoPaymentSheet({
    super.key,
    required this.plan,
    required this.period,
    required this.priceEgp,
  });

  final SubscriptionPlan plan;
  final BillingPeriod period;
  final int priceEgp;

  /// How long the pretend payment takes.
  static const Duration payTime = Duration(milliseconds: 1200);

  /// Google's own help page: how to cancel a Google Play subscription.
  static final Uri cancelHelp = Uri.parse(
    'https://support.google.com/googleplay/answer/7018481',
  );

  @override
  State<DemoPaymentSheet> createState() => _DemoPaymentSheetState();
}

class _DemoPaymentSheetState extends State<DemoPaymentSheet> {
  bool _addingCard = false;
  Timer? _paying;

  void _subscribe() {
    if (_paying != null) return;
    setState(() {
      _paying = Timer(
        DemoPaymentSheet.payTime,
        () => Navigator.of(context).pop(true),
      );
    });
  }

  void _showCardForm(bool show) => setState(() => _addingCard = show);

  @override
  void dispose() {
    _paying?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!DemoStore.isAvailable) return const SizedBox.shrink();
    final paying = _paying != null;
    return PopScope(
      // Back from the card form returns to the payment. While "paying" the
      // sheet stays.
      canPop: !_addingCard && !paying,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _addingCard) _showCardForm(false);
      },
      child: _addingCard
          ? DemoCardForm(onDone: () => _showCardForm(false))
          : _Payment(
              plan: widget.plan,
              period: widget.period,
              priceEgp: widget.priceEgp,
              paying: paying,
              onAddCard: () => _showCardForm(true),
              onSubscribe: _subscribe,
            ),
    );
  }
}

class _Payment extends StatelessWidget {
  const _Payment({
    required this.plan,
    required this.period,
    required this.priceEgp,
    required this.paying,
    required this.onAddCard,
    required this.onSubscribe,
  });

  final SubscriptionPlan plan;
  final BillingPeriod period;
  final int priceEgp;
  final bool paying;
  final VoidCallback onAddCard;
  final VoidCallback onSubscribe;

  static const double _sectionGap = 18;
  static const double _tileGap = 14;
  static const double _planTile = 48;
  static const double _cardTile = 40;
  static const double _cardIcon = 18;

  static const double _chevron = 20;

  /// The Visa in the design. Sample data: there is no card.
  static const String _sampleCard = '4421';

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final small = text.caption.copyWith(
      color: colors.textSecondary,
      fontWeight: FontWeight.w400,
    );
    final strong = text.labelMedium.copyWith(color: colors.textPrimary);
    final price = switch (period) {
      BillingPeriod.weekly => LocaleKeys.subscriptionPriceWeekly,
      BillingPeriod.monthly => LocaleKeys.subscriptionPriceMonthly,
      BillingPeriod.yearly => LocaleKeys.subscriptionPriceYearly,
    }
        .tr(args: [context.localDigits('$priceEgp')]);

    return SubscriptionSheet(
      children: [
        const DemoStoreHeader(),
        // Nothing else can be tapped while the pretend payment runs.
        AbsorbPointer(
          absorbing: paying,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DemoStoreSection(
                top: _sectionGap,
                bottom: _sectionGap,
                children: [
                  Row(
                    spacing: _tileGap * scale,
                    children: [
                      const DemoStoreTile(
                        icon: AppIcons.sparkle,
                        size: _planTile,
                        iconSize: TcSizes.icon,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TcFocusOnOpen(
                              child: Text(
                                LocaleKeys.demoStorePlanTitle.tr(
                                  args: [plan.nameKey.tr()],
                                ),
                                style: text.titleMedium.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(LocaleKeys.demoStoreApp.tr(), style: small),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: _sectionGap * scale),
                  MergeSemantics(
                    // The price moves under "Starting today" when large text
                    // leaves no room beside it.
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: TcSpacing.s16 * scale,
                      children: [
                        Text(LocaleKeys.demoStoreStarts.tr(), style: strong),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(price, style: strong),
                            Text(LocaleKeys.demoStoreTax.tr(), style: small),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: TcSpacing.s8 * scale),
                  Text(LocaleKeys.demoStoreCancelAnytime.tr(), style: small),
                ],
              ),
              const DemoStoreLine(),
              DemoStoreSection(
                top: _sectionGap,
                bottom: _tileGap,
                children: [
                  Row(
                    spacing: _tileGap * scale,
                    children: [
                      const DemoStoreTile(
                        icon: AppIcons.creditCard,
                        size: _cardTile,
                        iconSize: _cardIcon,
                      ),
                      Expanded(
                        child: Text(
                          LocaleKeys.demoStoreCard.tr(
                            args: [context.localDigits(_sampleCard)],
                          ),
                          style: strong,
                        ),
                      ),
                      TcIcon(
                        AppIcons.chevronRight,
                        size: _chevron,
                        color: colors.textPrimary,
                        matchTextDirection: true,
                      ),
                    ],
                  ),
                  SizedBox(height: TcSpacing.s16 * scale),
                  DemoAddCardButton(onPressed: onAddCard),
                ],
              ),
              const DemoStoreLine(),
              _ChargeNote(period: period, priceEgp: priceEgp, style: small),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: SubscriptionSheet.margin * scale,
          ),
          child: TcButton(
            label: LocaleKeys.checkoutSubscribe.tr(),
            labelStyle: text.labelMedium,
            loading: paying,
            onPressed: onSubscribe,
          ),
        ),
      ],
    );
  }
}

/// "You'll be charged … Learn how to cancel". The whole note opens Google's
/// help page: the words alone would be too small to tap.
class _ChargeNote extends StatelessWidget {
  const _ChargeNote({
    required this.period,
    required this.priceEgp,
    required this.style,
  });

  final BillingPeriod period;
  final int priceEgp;
  final TextStyle style;

  static const double _top = 15;
  static const double _bottom = 13;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final every = switch (period) {
      BillingPeriod.weekly => LocaleKeys.demoStoreEveryWeek,
      BillingPeriod.monthly => LocaleKeys.demoStoreEveryMonth,
      BillingPeriod.yearly => LocaleKeys.demoStoreEveryYear,
    };

    return MergeSemantics(
      child: Semantics(
        link: true,
        child: InkWell(
          onTap: () => launchUrl(
            DemoPaymentSheet.cancelHelp,
            mode: LaunchMode.externalApplication,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              SubscriptionSheet.margin * scale,
              _top * scale,
              SubscriptionSheet.margin * scale,
              _bottom * scale,
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: LocaleKeys.demoStoreCharge.tr(
                      args: [context.localDigits('$priceEgp'), every.tr()],
                    ),
                  ),
                  const TextSpan(text: ' '),
                  TextSpan(
                    text: LocaleKeys.demoStoreLearnToCancel.tr(),
                    style: TextStyle(
                      color: colors.bgBrand,
                      decoration: TextDecoration.underline,
                      decorationColor: colors.bgBrand,
                    ),
                  ),
                ],
              ),
              style: style,
            ),
          ),
        ),
      ),
    );
  }
}
