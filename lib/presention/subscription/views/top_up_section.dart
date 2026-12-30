import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/locale_keys.dart';
import '../../../core/l10n/tc_digits.dart';
import '../../../core/theme/theme.dart';
import '../views_model/subscription_plan.dart';

/// The top-up packs under the plans: a title and one row per pack, the pack
/// on the start side and its price on the end side. Packs are bought when a
/// paid plan runs out; UI only, nothing is bought from here.
///
/// Each row is one focusable element: "50 images, 35 EGP".
class TopUpSection extends StatelessWidget {
  const TopUpSection({super.key, this.packs = SubscriptionCatalogue.topUps});

  final List<TopUpPack> packs;

  static String packLabel(BuildContext context, TopUpPack pack) {
    final key = switch (pack.kind) {
      TopUpKind.images => LocaleKeys.subscriptionTopUpImages,
      TopUpKind.speech => LocaleKeys.subscriptionTopUpSpeech,
    };
    return key.tr(args: [context.localDigits('${pack.amount}')]);
  }

  static String priceLabel(BuildContext context, TopUpPack pack) =>
      LocaleKeys.subscriptionTopUpPrice
          .tr(args: [context.localDigits('${pack.priceEgp}')]);

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Container(
        padding: EdgeInsets.all(TcSpacing.s20 * scale),
        decoration: BoxDecoration(
          color: c.bgSurfaceRaised,
          borderRadius: TcRadius.lgAll,
          border: Border.all(color: c.borderDefault, width: TcBorders.regular),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: TcSpacing.s12 * scale,
          children: [
            Semantics(
              header: true,
              child: Text(
                LocaleKeys.subscriptionTopUpTitle.tr(),
                style: t.titleMedium.copyWith(color: c.textPrimary),
              ),
            ),
            for (final pack in packs)
              MergeSemantics(
                child: Semantics(
                  label:
                      '${packLabel(context, pack)}, ${priceLabel(context, pack)}',
                  child: ExcludeSemantics(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: 24 * scale),
                      child: Row(
                        spacing: TcSpacing.s12 * scale,
                        children: [
                          Expanded(
                            child: Text(
                              packLabel(context, pack),
                              style: t.bodyMedium.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            priceLabel(context, pack),
                            style: t.labelMedium.copyWith(color: c.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
