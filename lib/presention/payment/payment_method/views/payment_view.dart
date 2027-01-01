import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/constans/app_images.dart';
import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/l10n/tc_digits.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../add_card/views/add_card_sheet.dart';
import '../../payment_data/payment_amount_format.dart';
import '../../payment_data/payment_models.dart';
import '../../payment_data/payment_route_args.dart';
import '../../remove_card/views/remove_card_sheet.dart';
import '../views_model/payment_cubit.dart';
import '../views_model/payment_intent.dart';
import '../views_model/payment_method.dart';
import '../views_model/payment_state.dart';
import 'debug_payment_switch.dart';
import 'payment_parts.dart';

/// "Payment": choose how to pay for the trip, then pay.
///
/// The total, the "Online payment" group (the saved cards, add a card,
/// InstaPay, Fawry) and "Cash", with the Pay button pinned below. Exactly one
/// method is selected; the first saved card is selected to begin with.
///
/// What happens next:
/// - Pay (or Done after the Fawry code, or "I sent" for InstaPay) makes the
///   payment through the `PaymentService`; while it runs the button is off.
///   Success replaces this screen with "All done", so Back never returns
///   here after paying. Failure opens "Payment failed" on top of this screen.
/// - "Payment failed" closes again and tells this screen what to do (try
///   again, pay in cash, choose another method); the selection is kept.
/// - "+ Add new Visa" opens the Add new Visa sheet; the card it returns is
///   added as a row and selected. The trash on a row opens Remove card.
///
/// The fare, the cards and paying come from the `PaymentService` (a mock
/// until the API exists).
class PaymentView extends StatelessWidget {
  const PaymentView({super.key, this.args = const PaymentArgs()});

  final PaymentArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PaymentCubit>()
        ..doIntent(
          intent: StartPaymentIntent(
            amount: args.amount,
            afterFailure: args.afterFailure,
            cash: args.cash,
          ),
        ),
      child: const _PaymentBody(),
    );
  }
}

class _PaymentBody extends StatelessWidget {
  const _PaymentBody();

  /// Figma: space between the stacked groups.
  static const double _groupGap = TcSpacing.s16;

  /// Figma: space between a heading and its rows, and between rows.
  static const double _tightGap = TcSpacing.s8;

  /// How the client tried to pay, as words, for "Payment failed".
  String _methodLabel(BuildContext context, PaymentState state) {
    switch (state.selected) {
      case PaymentMethod.visa:
        return LocaleKeys.paymentFailedMethodCard.tr(
          args: [context.localDigits(state.selectedCard?.last4 ?? '')],
        );
      case PaymentMethod.instaPay:
        return LocaleKeys.paymentInstaPayTitle.tr();
      case PaymentMethod.fawry:
        return LocaleKeys.paymentFawryTitle.tr();
      case PaymentMethod.cash:
        return LocaleKeys.paymentCashTitle.tr();
    }
  }

  Future<void> _onOutcome(BuildContext context, PaymentState state) async {
    final cubit = context.read<PaymentCubit>();
    final navigator = Navigator.of(context);
    final amount = state.amount;
    final label = _methodLabel(context, state);
    await cubit.doIntent(intent: OutcomeHandledIntent());
    if (state.outcome == PaymentOutcome.success) {
      // Replaces this screen: Back from "All done" can't return to Payment.
      await navigator.pushReplacementNamed(
        RouteNames.paymentDone,
        arguments: PaymentDoneArgs(
          amount: amount,
          methodLabel: label,
          paidAt: DateTime.now(),
        ),
      );
      return;
    }
    final choice = await navigator.pushNamed<PaymentFailedChoice>(
      RouteNames.paymentFailed,
      arguments: PaymentFailedArgs(
        amount: amount,
        methodLabel: label,
        fromPayment: true,
      ),
    );
    if (cubit.isClosed) return;
    switch (choice) {
      case PaymentFailedChoice.tryAgain:
        break; // Same method still selected.
      case PaymentFailedChoice.payCash:
        await cubit.doIntent(
          intent: SelectPaymentMethodIntent(method: PaymentMethod.cash),
        );
      case PaymentFailedChoice.chooseAnother:
        await cubit.doIntent(intent: PaymentFailedEntryIntent());
      case null:
        break; // Back: the screen as it was.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final cubit = context.read<PaymentCubit>();

    void select(PaymentMethod method) =>
        cubit.doIntent(intent: SelectPaymentMethodIntent(method: method));

    return BlocListener<PaymentCubit, PaymentState>(
      listenWhen: (previous, current) =>
          current.outcome != null && previous.outcome != current.outcome,
      listener: _onOutcome,
      child: TcSystemUiRegion(
        child: Scaffold(
          backgroundColor: colors.bgCanvas,
          body: Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      TcAppBar(title: LocaleKeys.paymentAppBarTitle.tr()),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            TcSpacing.s24 * scale,
                            TcSpacing.s8 * scale,
                            TcSpacing.s24 * scale,
                            TcSpacing.s24 * scale,
                          ),
                          child: TcContentWidth(
                            child: BlocBuilder<PaymentCubit, PaymentState>(
                              builder: (context, state) =>
                                  _content(context, state, cubit, select),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              TcStickyActions(
                child: TcContentWidth(
                  child: BlocBuilder<PaymentCubit, PaymentState>(
                    builder: (context, state) =>
                        _actions(context, state, cubit),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    PaymentState state,
    PaymentCubit cubit,
    void Function(PaymentMethod) select,
  ) {
    final scale = context.tcScale;
    final amountDigits = state.amount.digits(context);
    final currency = LocaleKeys.paymentCurrency.tr();
    final amountText = state.amount.text(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.failureShown) ...[
          TcBanner(
            type: TcBannerType.error,
            title: LocaleKeys.paymentFailedTitle.tr(),
            message: LocaleKeys.paymentFailedMessage.tr(),
          ),
          SizedBox(height: _groupGap * scale),
        ],
        PaymentTotalCard(
          label: LocaleKeys.paymentTotalLabel.tr(),
          amount: amountDigits,
          currency: currency,
          chip: LocaleKeys.paymentTripFare.tr(),
        ),
        SizedBox(height: _groupGap * scale),
        PaymentSectionLabel(LocaleKeys.paymentOnlineSection.tr()),
        SizedBox(height: _tightGap * scale),
        for (final card in state.cards) ...[
          PaymentMethodTile(
            icon: AppIcons.creditCard,
            title: LocaleKeys.paymentCardTitle.tr(
              args: [context.localDigits(card.last4)],
            ),
            subtitle: LocaleKeys.paymentVisaSubtitle.tr(),
            selected: state.selected == PaymentMethod.visa &&
                state.selectedCardId == card.id,
            onTap: () =>
                cubit.doIntent(intent: SelectCardIntent(cardId: card.id)),
            trailing: PaymentDeleteButton(
              label: LocaleKeys.paymentDeleteCardNamed.tr(
                args: [context.localDigits(card.last4)],
              ),
              onPressed: () => _removeCard(context, cubit, card),
            ),
          ),
          SizedBox(height: _tightGap * scale),
        ],
        PaymentAddCardButton(
          label: LocaleKeys.paymentAddVisa.tr(),
          onPressed: () => _addCard(context, cubit),
        ),
        SizedBox(height: _tightGap * scale),
        PaymentMethodTile(
          logo: Image.asset(
            AppImages.instaPayLogo,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
          title: LocaleKeys.paymentInstaPayTitle.tr(),
          subtitle: LocaleKeys.paymentInstaPaySubtitle.tr(),
          selected: state.selected == PaymentMethod.instaPay,
          onTap: () => select(PaymentMethod.instaPay),
        ),
        if (state.selected == PaymentMethod.instaPay) ...[
          SizedBox(height: _tightGap * scale),
          PaymentTransferPanel(
            // No API yet: the design's placeholders.
            rows: [
              (
                LocaleKeys.paymentInstaPayBankLabel.tr(),
                LocaleKeys.paymentInstaPayBankValue.tr(),
              ),
              (
                LocaleKeys.paymentInstaPayAccountNameLabel.tr(),
                LocaleKeys.paymentInstaPayAccountNameValue.tr(),
              ),
              (
                LocaleKeys.paymentInstaPayAccountNumberLabel.tr(),
                LocaleKeys.paymentInstaPayAccountNumberValue.tr(),
              ),
              (
                LocaleKeys.paymentInstaPayAddressLabel.tr(),
                LocaleKeys.paymentInstaPayAddressValue.tr(),
              ),
              (LocaleKeys.paymentFawryAmountLabel.tr(), amountText),
            ],
            instructions: LocaleKeys.paymentInstaPayInstructions.tr(),
          ),
        ],
        SizedBox(height: _tightGap * scale),
        PaymentMethodTile(
          logo: Image.asset(
            AppImages.fawryLogo,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
          title: LocaleKeys.paymentFawryTitle.tr(),
          subtitle: LocaleKeys.paymentFawrySubtitle.tr(),
          selected: state.selected == PaymentMethod.fawry,
          onTap: () => select(PaymentMethod.fawry),
        ),
        if (state.fawryCodeShown) ...[
          SizedBox(height: _tightGap * scale),
          PaymentTransferPanel(
            // No API yet: the design's placeholders.
            rows: [
              (
                LocaleKeys.paymentFawryCodeLabel.tr(),
                LocaleKeys.paymentFawryCodeValue.tr(),
              ),
              (LocaleKeys.paymentFawryAmountLabel.tr(), amountText),
            ],
            instructions: LocaleKeys.paymentFawryInstructions.tr(),
          ),
        ],
        SizedBox(height: _groupGap * scale),
        PaymentSectionLabel(LocaleKeys.paymentCashSection.tr()),
        SizedBox(height: _tightGap * scale),
        PaymentMethodTile(
          icon: AppIcons.banknote,
          title: LocaleKeys.paymentCashTitle.tr(),
          subtitle: LocaleKeys.paymentCashSubtitle.tr(),
          selected: state.selected == PaymentMethod.cash,
          onTap: () => select(PaymentMethod.cash),
        ),
        // Debug builds only.
        if (kDebugMode) ...[
          SizedBox(height: _groupGap * scale),
          const DebugPaymentSwitch(),
        ],
      ],
    );
  }

  Widget _actions(
      BuildContext context, PaymentState state, PaymentCubit cubit) {
    final scale = context.tcScale;
    final amountDigits = state.amount.digits(context);
    final currency = LocaleKeys.paymentCurrency.tr();
    final label = state.fawryCodeShown
        ? LocaleKeys.paymentDone.tr()
        : state.selected == PaymentMethod.instaPay
            ? LocaleKeys.paymentSent.tr(args: [amountDigits, currency])
            : LocaleKeys.paymentPay.tr(args: [amountDigits, currency]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: TcSpacing.s8 * scale,
      children: [
        // Off while a payment is being made, so it can't be tapped twice.
        TcButton(
          label: label,
          onPressed: state.processing
              ? null
              : () => cubit.doIntent(intent: PayIntent()),
        ),
        Text(
          LocaleKeys.paymentSecuredBy.tr(),
          textAlign: TextAlign.center,
          style: context.tcText.caption.copyWith(
            color: context.tcColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Future<void> _addCard(BuildContext context, PaymentCubit cubit) async {
    final last4 = await showAddCardSheet(context);
    if (last4 == null || cubit.isClosed) return;
    await cubit.doIntent(intent: AddCardIntent(last4: last4));
  }

  Future<void> _removeCard(
    BuildContext context,
    PaymentCubit cubit,
    SavedCard card,
  ) async {
    final confirmed = await showRemoveCardSheet(context, card: card);
    if (confirmed != true || cubit.isClosed) return;
    await cubit.doIntent(intent: RemoveCardIntent(cardId: card.id));
  }
}
