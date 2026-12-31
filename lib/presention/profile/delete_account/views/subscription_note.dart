import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/billing/subscription_page.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Says that the subscription goes on, with a link to the store where it is
/// cancelled. The link is low, so the whole card opens it.
class SubscriptionNote extends StatelessWidget {
  const SubscriptionNote({super.key, this.storeProduct, this.enabled = true});

  /// The store's product for the subscription, when it is known.
  final String? storeProduct;
  final bool enabled;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = LocaleKeys.termsAddressCopied.tr();
    final address = await SubscriptionPage.address(productId: storeProduct);
    if (await SubscriptionPage.open(address)) return;
    // As for the addresses in the terms.
    await Clipboard.setData(ClipboardData(text: '$address'));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failed)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final store = SubscriptionPage.storeName;
    final style = context.tcText.bodyMedium.copyWith(
      color: colors.textPrimary,
    );

    return MergeSemantics(
      child: Semantics(
        link: true,
        child: Material(
          color: colors.bgBrandSubtle,
          borderRadius: TcRadius.lgAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? () => _open(context) : null,
            child: Padding(
              padding: EdgeInsets.symmetric(
                // The sides don't grow with large text, which needs the width.
                horizontal: TcSpacing.cardPadding * math.min(1, scale),
                vertical: TcSpacing.cardPadding * scale,
              ),
              child: TcWordRow(
                alignTop: true,
                gap: TcSpacing.s12 * scale,
                leading: TcIcon(AppIcons.creditCard, color: colors.textBrand),
                child: Text.rich(
                  TextSpan(
                    text: '${LocaleKeys.deleteAccountSubscription.tr(
                      args: [store],
                    )} ',
                    children: [
                      TextSpan(
                        text: LocaleKeys.deleteAccountOpenStore.tr(
                          args: [store],
                        ),
                        style: TextStyle(
                          color: colors.textBrand,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                          decorationColor: colors.textBrand,
                        ),
                      ),
                    ],
                  ),
                  style: style,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
