import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/accessibility/tc_focus_on_open.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';

/// Share your location for this request (location permission explainer).
///
/// Content is centred in the space above the pinned actions; with large text
/// it scrolls instead of clipping.
class LocationPermissionView extends StatelessWidget {
  const LocationPermissionView({super.key});

  /// Asks for the location permission, then continues to C23 · Your request
  /// whatever the answer: a refusal doesn't block the request, the user can
  /// still type their address.
  Future<void> _allow(BuildContext context) async {
    await getIt<LocationService>().requestPermission();
    if (!context.mounted) return;
    Navigator.of(context).pushNamed(RouteNames.yourRequest);
  }

  /// Returns to C20 · Request a person, which has the address field and opens
  /// it when it gets `true`.
  void _typeAddress(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(true);
    } else {
      navigator.pushReplacementNamed(RouteNames.requestPerson);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: TcSpacing.s24 * scale,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: TcContentWidth(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const _LocationBadge(),
                              SizedBox(height: TcSpacing.s20 * scale),
                              TcFocusOnOpen(
                                child: Text(
                                  LocaleKeys.locationPermissionTitle.tr(),
                                  textAlign: TextAlign.center,
                                  style: text.titleLarge.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                              SizedBox(height: TcSpacing.s20 * scale),
                              Text(
                                LocaleKeys.locationPermissionDescription.tr(),
                                textAlign: TextAlign.center,
                                style: text.bodyLarge.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            TcStickyActions(
              child: TcContentWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: TcSpacing.s12 * scale,
                  children: [
                    TcButton(
                      label: LocaleKeys.locationPermissionAllow.tr(),
                      onPressed: () => _allow(context),
                    ),
                    TcButton(
                      label: LocaleKeys.locationPermissionTypeAddress.tr(),
                      variant: TcButtonVariant.tertiary,
                      onPressed: () => _typeAddress(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 96px circle (`bg/brand-subtle`) holding the map pin in `text/brand`.
class _LocationBadge extends StatelessWidget {
  const _LocationBadge();

  static const double _size = 96;
  static const double _iconSize = 44;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    return ExcludeSemantics(
      child: Center(
        child: Container(
          width: _size * scale,
          height: _size * scale,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.bgBrandSubtle,
            shape: BoxShape.circle,
          ),
          child: TcIcon(
            AppIcons.mapPinLarge,
            size: _iconSize,
            color: colors.textBrand,
          ),
        ),
      ),
    );
  }
}
