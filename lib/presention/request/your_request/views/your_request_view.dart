import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/availability/not_available.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/l10n/tc_digits.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../counteroffer/views/counteroffer_sheet.dart';
import '../../request_navigation.dart';
import 'offer_card.dart';
import 'request_summary_card.dart';

/// C23 · Your request & offers.
///
/// Lists the offers assistants have made on the client's request. The cards
/// show the offer content from the design; real offers will come from the API.
///
/// Until then the answers stay on this screen: a declined offer goes away
/// (after the last one, No one is available takes this screen's place) and a
/// counteroffer shows the new price.
class YourRequestView extends StatefulWidget {
  const YourRequestView({super.key});

  @override
  State<YourRequestView> createState() => _YourRequestViewState();
}

enum _Offer { peter, kareem }

class _YourRequestViewState extends State<YourRequestView> {
  final Set<_Offer> _offers = {..._Offer.values};
  CounterofferArgs _counter = CounterofferArgs.designSample();

  void _decline(_Offer offer) {
    setState(() => _offers.remove(offer));
    if (_offers.isEmpty) {
      Navigator.of(context).pushReplacementNamed(RouteNames.noOneAvailable);
    }
  }

  Future<void> _sendCounteroffer() async {
    final price = await showCounterofferSheet(context, args: _counter);
    if (price == null || !mounted) return;
    setState(
      () => _counter = CounterofferArgs(
        counterpartName: _counter.counterpartName,
        askedPrice: _counter.askedPrice,
        yourPrice: price,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    TcAppBar(title: LocaleKeys.yourRequestAppBarTitle.tr()),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          TcSpacing.s24 * scale,
                          TcSpacing.s16 * scale,
                          TcSpacing.s24 * scale,
                          TcSpacing.s24 * scale,
                        ),
                        child: TcContentWidth(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: TcSpacing.s16 * scale,
                            children: [
                              RequestSummaryCard(
                                title: LocaleKeys.yourRequestSummaryTitle.tr(),
                                message:
                                    LocaleKeys.yourRequestSummaryMessage.tr(),
                              ),
                              if (_offers.contains(_Offer.peter))
                                OfferCard(
                                  initials:
                                      LocaleKeys.yourRequestOffer1Initials.tr(),
                                  name: LocaleKeys.yourRequestOffer1Name.tr(),
                                  meta: LocaleKeys.yourRequestOffer1Meta.tr(),
                                  statusKind: OfferStatusKind.acceptsPrice,
                                  statusLabel: LocaleKeys
                                      .yourRequestAcceptsYourPrice
                                      .tr(),
                                  statusValue:
                                      LocaleKeys.yourRequestOffer1Price.tr(),
                                  actions: [
                                    OfferAction(
                                      label: LocaleKeys.yourRequestOffer1Accept
                                          .tr(),
                                      primary: true,
                                      // Accepting the offer opens C28 · Booking
                                      // confirmed & status. Sending the
                                      // acceptance needs the offers API.
                                      onPressed: () => Navigator.of(
                                        context,
                                      ).pushNamed(RouteNames.bookingStatus),
                                    ),
                                    OfferAction(
                                      label: LocaleKeys.yourRequestDecline.tr(),
                                      onPressed: () => _decline(_Offer.peter),
                                    ),
                                  ],
                                  viewProfileLabel:
                                      LocaleKeys.yourRequestViewProfile.tr(),
                                  // C25 · Assistant profile.
                                  onViewProfile: () => Navigator.of(
                                    context,
                                  ).pushNamed(RouteNames.assistantProfile),
                                ),
                              if (_offers.contains(_Offer.kareem))
                                OfferCard(
                                  initials:
                                      LocaleKeys.yourRequestOffer2Initials.tr(),
                                  name: LocaleKeys.yourRequestOffer2Name.tr(),
                                  meta: LocaleKeys.yourRequestOffer2Meta.tr(),
                                  statusKind: OfferStatusKind.counteroffer,
                                  statusLabel: LocaleKeys
                                      .yourRequestCounterofferNotAgreed
                                      .tr(),
                                  statusValue:
                                      LocaleKeys.yourRequestOffer2Counter.tr(
                                    args: [
                                      context
                                          .localDigits('${_counter.yourPrice}')
                                    ],
                                  ),
                                  actions: [
                                    OfferAction(
                                      label: LocaleKeys.yourRequestOffer2Accept
                                          .tr(),
                                      primary: true,
                                      // The sample booking is Peter's.
                                      onPressed: () =>
                                          showNotAvailable(context),
                                    ),
                                    OfferAction(
                                      label: LocaleKeys.yourRequestCounter.tr(),
                                      // C26 · Counteroffer sheet.
                                      onPressed: _sendCounteroffer,
                                    ),
                                    OfferAction(
                                      label: LocaleKeys.yourRequestDecline.tr(),
                                      onPressed: () => _decline(_Offer.kareem),
                                    ),
                                  ],
                                  viewProfileLabel:
                                      LocaleKeys.yourRequestViewProfile.tr(),
                                  // The sample profile is Peter's.
                                  onViewProfile: () =>
                                      showNotAvailable(context),
                                ),
                            ],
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
                child: TcButton(
                  label: LocaleKeys.yourRequestCancelRequest.tr(),
                  variant: TcButtonVariant.tertiary,
                  // Back to C20. There's no confirmation step (none is
                  // designed) and nothing to cancel until requests reach
                  // the API.
                  onPressed: () => backToRequestPerson(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
