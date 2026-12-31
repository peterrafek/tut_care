import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/live_assist/live_assist_feature.dart';
import '../../../core/router/route_names.dart';
import '../../../core/widgets/widgets.dart';
import 'back_to_home.dart';

/// Positions in the client bottom bar: Live, Bookings, Home, Smart Scan,
/// Profile (Figma, Profile frames). Arabic mirrors it.
abstract final class ClientNavTab {
  static const int live = 0;
  static const int bookings = 1;
  static const int home = 2;
  static const int smartScan = 3;
  static const int profile = 4;
}

/// The five tabs of the client bottom bar, in reading order.
List<TcNavItem> clientNavItems() => [
      TcNavItem(icon: AppIcons.camera, label: LocaleKeys.navLive.tr()),
      TcNavItem(icon: AppIcons.calendar, label: LocaleKeys.navBookings.tr()),
      TcNavItem(icon: AppIcons.home, label: LocaleKeys.navHome.tr()),
      TcNavItem(icon: AppIcons.scanText, label: LocaleKeys.navSmartScan.tr()),
      TcNavItem(icon: AppIcons.user, label: LocaleKeys.navProfile.tr()),
    ];

/// Opens [target] from the tab bar of the screen showing [current].
///
/// Home stays at the bottom of the stack: other tabs open on top of it and
/// replace each other, and Home returns to it. Live opens on top of any tab,
/// so that leaving it returns there.
void openClientTab(
  BuildContext context, {
  required int current,
  required int target,
}) {
  if (target == current) return;
  if (target == ClientNavTab.home) {
    backToHome(context);
    return;
  }
  if (target == ClientNavTab.live) {
    openLiveAssist(context);
    return;
  }
  final navigator = Navigator.of(context);
  final route = switch (target) {
    ClientNavTab.profile => RouteNames.profile,
    ClientNavTab.bookings => RouteNames.bookings,
    ClientNavTab.smartScan => RouteNames.smartScan,
    _ => null,
  };
  if (route == null) return;
  if (current == ClientNavTab.home) {
    navigator.pushNamed(route);
  } else {
    navigator.pushReplacementNamed(route);
  }
}
