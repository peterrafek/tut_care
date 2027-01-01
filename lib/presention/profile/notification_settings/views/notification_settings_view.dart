import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/cache/notification_settings_store.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../views/profile_section.dart';
import '../../views/back_to_profile.dart';

/// Notification settings (Profile → Notifications).
///
/// Bookings (offers, booking updates, reminders), Other (news & offers) and
/// How (sound, vibration) as switches, saved on the device.
class NotificationSettingsView extends StatelessWidget {
  const NotificationSettingsView({super.key});

  /// Figma: the title sits a little lower than the shared app bar puts it.
  static const double _titleDrop = 3;

  /// Figma: space between the app bar and "Bookings" (19 below the app
  /// bar's usual place).
  static const double _top = 16;

  /// Figma: the section gaps, as on Profile.
  static const double _sectionGap = 15;
  static const double _labelGap = 14;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final store = getIt<NotificationSettingsStore>();

    TcListRow toggle({
      required String title,
      String? subtitle,
      required String icon,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) =>
        TcListRow(
          title: title,
          subtitle: subtitle,
          leadingIcon: icon,
          trailing: TcListRowTrailing.toggle,
          toggleValue: value,
          onToggle: onChanged,
        );

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.only(top: _titleDrop * scale),
                child: TcAppBar(
                  title: LocaleKeys.notificationSettingsTitle.tr(),
                  onBack: () => backToProfile(context),
                ),
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: store,
                  builder: (context, _) => SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      TcSpacing.s24 * scale,
                      _top * scale,
                      TcSpacing.s24 * scale,
                      TcSpacing.s24 * scale,
                    ),
                    child: TcContentWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ProfileSection(
                            label: LocaleKeys.notificationSettingsBookings.tr(),
                            gap: 0,
                            labelGap: _labelGap,
                            rows: [
                              toggle(
                                title:
                                    LocaleKeys.notificationSettingsOffers.tr(),
                                icon: AppIcons.users,
                                value: store.offers,
                                onChanged: store.setOffers,
                              ),
                              toggle(
                                title: LocaleKeys
                                    .notificationSettingsBookingUpdates
                                    .tr(),
                                subtitle: LocaleKeys
                                    .notificationSettingsBookingUpdatesSubtitle
                                    .tr(),
                                icon: AppIcons.calendar,
                                value: store.bookingUpdates,
                                onChanged: store.setBookingUpdates,
                              ),
                              toggle(
                                title: LocaleKeys.notificationSettingsReminders
                                    .tr(),
                                subtitle: LocaleKeys
                                    .notificationSettingsRemindersSubtitle
                                    .tr(),
                                icon: AppIcons.clock,
                                value: store.reminders,
                                onChanged: store.setReminders,
                              ),
                            ],
                          ),
                          ProfileSection(
                            label: LocaleKeys.notificationSettingsOther.tr(),
                            gap: _sectionGap,
                            labelGap: _labelGap,
                            rows: [
                              toggle(
                                title: LocaleKeys.notificationSettingsNews.tr(),
                                icon: AppIcons.bell,
                                value: store.news,
                                onChanged: store.setNews,
                              ),
                            ],
                          ),
                          ProfileSection(
                            label: LocaleKeys.notificationSettingsHow.tr(),
                            gap: _sectionGap,
                            labelGap: _labelGap,
                            rows: [
                              toggle(
                                title:
                                    LocaleKeys.notificationSettingsSound.tr(),
                                icon: AppIcons.volume,
                                value: store.sound,
                                onChanged: store.setSound,
                              ),
                              toggle(
                                title: LocaleKeys.notificationSettingsVibration
                                    .tr(),
                                icon: AppIcons.bell,
                                value: store.vibration,
                                onChanged: store.setVibration,
                              ),
                            ],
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
      ),
    );
  }
}
