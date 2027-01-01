import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/store_links.dart';
import '../../../core/constans/app_icons.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';

/// Shown when `minAppVersion` is above the installed version. A hard block:
/// there is no way past it and no back button. The Update button appears
/// only when the store address is set (see [StoreLinks]).
class UpdateRequiredView extends StatelessWidget {
  const UpdateRequiredView({
    super.key,
    this.storeUrl,
    this.open = _openInStore,
  });

  /// The store page, or null while it is not set.
  final Uri? storeUrl;

  /// Opens [storeUrl]; replaced in tests.
  final Future<void> Function(Uri url) open;

  static const double _icon = 44;

  static Future<void> _openInStore(Uri url) =>
      launchUrl(url, mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final url = storeUrl;

    return PopScope(
      canPop: false,
      child: TcSystemUiRegion(
        child: Scaffold(
          backgroundColor: colors.bgCanvas,
          body: Column(
            children: [
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: TcStatusMessage(
                    icon: AppIcons.alertLarge,
                    iconSize: _icon,
                    iconColor: colors.textWarning,
                    circleColor: colors.bgWarningSubtle,
                    title: LocaleKeys.updateRequiredTitle.tr(),
                    message: LocaleKeys.updateRequiredMessage.tr(),
                    focusTitle: true,
                  ),
                ),
              ),
              if (url != null)
                TcStickyActions(
                  child: TcContentWidth(
                    child: TcButton(
                      label: LocaleKeys.updateRequiredAction.tr(),
                      onPressed: () => open(url),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
