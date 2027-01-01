import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/accessibility/tc_focus_on_open.dart';
import '../../../core/cache/profile_store.dart';
import '../../../core/availability/bookings_feature.dart';
import '../../../core/constans/app_icons.dart';
import '../../../core/di/di.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/l10n/optional_text.dart';
import '../../../core/l10n/person_name.dart';
import '../../../core/live_assist/live_assist_feature.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import 'client_nav_items.dart';
import 'home_cards.dart';

/// C10 · Home (client).
///
/// A greeting with the notifications bell, the Size Control and three big
/// actions: Request a Person, Ask AI Live and Share Screen. The bottom bar
/// has Home selected.
///
/// The cards share the height between the Size Control and the bottom bar
/// equally, and the page scrolls when text or button size makes them need
/// more. It greets the signed-in person by their first name.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  /// Figma: space between the header, the Size Control and the cards.
  static const double _gap = TcSpacing.s16;

  /// Figma: space between two cards.
  static const double _cardGap = TcSpacing.s32;

  /// Figma: space above the header, below the status bar.
  static const double _top = TcSpacing.s20;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;
    final profile = getIt<ProfileStore>();

    return TcSystemUiRegion(
      // The phone's navigation bar continues the bottom nav.
      navigationBarColor: colors.bgSurfaceRaised,
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = math.min(
                      constraints.maxWidth - TcSpacing.s24 * 2 * scale,
                      TcSizes.contentMaxWidth * scale,
                    );
                    final cards = HomeCardLayout.of(
                      context,
                      width: width,
                      titles: [
                        LocaleKeys.homeRequestPerson.tr(),
                        LocaleKeys.homeAskAi.tr(),
                        LocaleKeys.homeShareScreen.tr(),
                      ],
                    );
                    return SingleChildScrollView(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        TcSpacing.s24 * scale,
                        _top * scale,
                        TcSpacing.s24 * scale,
                        TcSpacing.s24 * scale,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight -
                              (_top + TcSpacing.s24) * scale,
                        ),
                        child: IntrinsicHeight(
                          child: TcContentWidth(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ListenableBuilder(
                                  listenable: profile,
                                  builder: (context, _) => _Header(
                                    width: width,
                                    name: firstNameOf(profile.name),
                                  ),
                                ),
                                SizedBox(height: _gap * scale),
                                TcSizeControl(width: width),
                                SizedBox(height: _gap * scale),
                                Expanded(
                                  child: HomeActionCard(
                                    icon: AppIcons.users,
                                    title: LocaleKeys.homeRequestPerson.tr(),
                                    style: HomeCardStyle.outlined,
                                    layout: cards,
                                    // C20 · Request a person.
                                    onTap: () => openBookings(
                                      context,
                                      RouteNames.requestPerson,
                                    ),
                                  ),
                                ),
                                SizedBox(height: _cardGap * scale),
                                Expanded(
                                  child: HomeActionCard(
                                    icon: AppIcons.camera,
                                    title: LocaleKeys.homeAskAi.tr(),
                                    style: HomeCardStyle.filled,
                                    layout: cards,
                                    onTap: () => openLiveAssist(context),
                                  ),
                                ),
                                SizedBox(height: _cardGap * scale),
                                Expanded(
                                  child: HomeActionCard(
                                    icon: AppIcons.screenShare,
                                    title: LocaleKeys.homeShareScreen.tr(),
                                    style: HomeCardStyle.filled,
                                    layout: cards,
                                    onTap: () => openShareScreen(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            TcBottomNav(
              items: clientNavItems(),
              currentIndex: ClientNavTab.home,
              onTap: (index) => openClientTab(
                context,
                current: ClientNavTab.home,
                target: index,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Hi Mona", or "Hi" without a name, the question under it and the notifications bell.
///
/// With large text the bell goes above the text when a word no longer fits
/// beside it.
class _Header extends StatelessWidget {
  const _Header({required this.width, required this.name});

  final double width;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;
    final size = TcSizes.touchPrimary * scale;

    final greeting = textWithOptional(LocaleKeys.homeGreeting, name);
    final question = LocaleKeys.homeSubtitle.tr();
    final longestWord = math.max(
      measureText(context, greeting, t.titleLarge).word,
      measureText(context, question, t.bodyLarge).word,
    );
    final stacked = longestWord > width - TcSpacing.s16 * scale - size;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TcFocusOnOpen(
          child: TcWholeWords(
            child: Text(
              greeting,
              style: t.titleLarge.copyWith(color: c.textPrimary),
            ),
          ),
        ),
        TcWholeWords(
          child: Text(
            question,
            style: t.bodyLarge.copyWith(color: c.textSecondary),
          ),
        ),
      ],
    );
    void openNotifications() => openBookings(context, RouteNames.notifications);
    final bell = Semantics(
      button: true,
      label: LocaleKeys.notificationsAppBarTitle.tr(),
      onTap: openNotifications,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          shape: CircleBorder(
            side: BorderSide(
              color: c.borderDefault,
              width: TcBorders.regular,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: openNotifications,
            child: SizedBox(
              width: size,
              height: size,
              child: Center(
                child: TcIcon(AppIcons.bell, color: c.textBrand),
              ),
            ),
          ),
        ),
      ),
    );

    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: TcSpacing.s8 * scale,
        children: [
          Align(alignment: AlignmentDirectional.centerEnd, child: bell),
          text,
        ],
      );
    }
    return Row(
      spacing: TcSpacing.s16 * scale,
      children: [Expanded(child: text), bell],
    );
  }
}
