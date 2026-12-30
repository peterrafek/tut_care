import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../counteroffer/views/counteroffer_sheet.dart';
import 'offer_card.dart';
import 'request_summary_card.dart';

/// C23 · Your request & offers.
///
/// Lists the offers assistants have made on the client's request. The cards
/// show the offer content from the design; real offers will come from the API.
class YourRequestView extends StatelessWidget {
  const YourRequestView({super.key});

  /// Returns to the C20 · Request a person already in the stack, closing
  /// anything above it, so what was typed there is kept. Without one
  /// underneath, C20 takes this screen's place.
  void _backToRequestPerson(BuildContext context) {
    final navigator = Navigator.of(context);
    var found = false;
    navigator.popUntil((route) {
      if (route.settings.name == RouteNames.requestPerson) found = true;
      return found || route.isFirst;
    });
    if (!found) navigator.pushReplacementNamed(RouteNames.requestPerson);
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
                              OfferCard(
                                initials:
                                    LocaleKeys.yourRequestOffer1Initials.tr(),
                                name: LocaleKeys.yourRequestOffer1Name.tr(),
                                meta: LocaleKeys.yourRequestOffer1Meta.tr(),
                                statusKind: OfferStatusKind.acceptsPrice,
                                statusLabel:
                                    LocaleKeys.yourRequestAcceptsYourPrice.tr(),
                                statusValue:
                                    LocaleKeys.yourRequestOffer1Price.tr(),
                                actions: [
                                  OfferAction(
                                    label:
                                        LocaleKeys.yourRequestOffer1Accept.tr(),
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
                                    onPressed: () {},
                                  ),
                                ],
                                viewProfileLabel:
                                    LocaleKeys.yourRequestViewProfile.tr(),
                                // C25 · Assistant profile.
                                onViewProfile: () => Navigator.of(
                                  context,
                                ).pushNamed(RouteNames.assistantProfile),
                              ),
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
                                    LocaleKeys.yourRequestOffer2Counter.tr(),
                                actions: [
                                  OfferAction(
                                    label:
                                        LocaleKeys.yourRequestOffer2Accept.tr(),
                                    primary: true,
                                    onPressed: () {},
                                  ),
                                  OfferAction(
                                    label: LocaleKeys.yourRequestCounter.tr(),
                                    // C26 · Counteroffer sheet. Sending it
                                    // needs the offers API, so the price it
                                    // returns isn't used yet.
                                    onPressed: () => showCounterofferSheet(
                                      context,
                                      args: CounterofferArgs.designSample(),
                                    ),
                                  ),
                                  OfferAction(
                                    label: LocaleKeys.yourRequestDecline.tr(),
                                    onPressed: () {},
                                  ),
                                ],
                                viewProfileLabel:
                                    LocaleKeys.yourRequestViewProfile.tr(),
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
                  onPressed: () => _backToRequestPerson(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
