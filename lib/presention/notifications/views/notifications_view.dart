import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/locale_keys.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../views_model/notification_item.dart';

/// Notifications.
///
/// A list of what happened on the client's requests and bookings, one List
/// Row each, edge to edge with a 1px `border/subtle` line under every row.
///
/// Until notifications come from the API, [items] defaults to the design's
/// sample.
class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key, this.items});

  final List<NotificationItem>? items;

  /// Figma: space between the app bar and the first row.
  static const double _top = TcSpacing.s8;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final items = this.items ?? NotificationItem.designSample();

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              TcAppBar(title: LocaleKeys.notificationsAppBarTitle.tr()),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(top: _top * scale),
                  child: TcContentWidth(
                    child: Column(
                      children: [
                        for (final item in items)
                          Container(
                            // A Container, unlike a DecoratedBox, keeps the row
                            // clear of the border.
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: colors.borderSubtle),
                              ),
                            ),
                            child: TcListRow(
                              leadingIcon: item.icon,
                              title: item.title,
                              subtitle: item.meta,
                              // Only "Service complete" has a screen designed so far.
                              onTap: () {
                                final route = item.route;
                                if (route != null) {
                                  Navigator.of(context).pushNamed(route);
                                }
                              },
                            ),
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
    );
  }
}
