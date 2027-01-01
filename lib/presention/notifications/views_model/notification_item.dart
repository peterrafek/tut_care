import 'package:easy_localization/easy_localization.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/router/route_names.dart';

/// One row of the notifications list: an icon, what happened and when, as
/// display text in the app language.
class NotificationItem {
  const NotificationItem({
    required this.icon,
    required this.title,
    required this.meta,
    required this.route,
  });

  /// The design's notifications, until they come from the API.
  static List<NotificationItem> designSample() => [
        NotificationItem(
          icon: AppIcons.users,
          title: LocaleKeys.notificationsItem1Title.tr(),
          meta: LocaleKeys.notificationsItem1Meta.tr(),
          route: RouteNames.yourRequest,
        ),
        NotificationItem(
          icon: AppIcons.check,
          title: LocaleKeys.notificationsItem2Title.tr(),
          meta: LocaleKeys.notificationsItem2Meta.tr(),
          route: RouteNames.yourRequest,
        ),
        NotificationItem(
          icon: AppIcons.calendar,
          title: LocaleKeys.notificationsItem3Title.tr(),
          meta: LocaleKeys.notificationsItem3Meta.tr(),
          route: RouteNames.bookingStatus,
        ),
        NotificationItem(
          icon: AppIcons.check,
          title: LocaleKeys.notificationsItem4Title.tr(),
          meta: LocaleKeys.notificationsItem4Meta.tr(),
          route: RouteNames.serviceComplete,
        ),
      ];

  /// Asset from `AppIcons`.
  final String icon;
  final String title;

  /// Details and how long ago, e.g. "100 EGP · 2 min ago".
  final String meta;

  /// The screen the notification opens.
  final String route;
}
