import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../api/subscription/subscription_plan.dart' show PlanId;

import '../../../core/accessibility/tc_focus_on_open.dart';
import '../../../core/constans/app_icons.dart';
import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../api/subscription/subscription_repository.dart';
import '../../../core/accessibility/app_preferences.dart';
import '../../../core/accessibility/app_preferences_cubit.dart';
import '../../../core/cache/ai_settings_store.dart';
import '../../../core/cache/profile_store.dart';
import '../../../core/di/di.dart';
import '../../../core/router/route_names.dart';
import '../../home/views/client_nav_items.dart';
import '../appearance/views/appearance_view.dart';
import 'profile_avatar.dart';
import 'profile_section.dart';

/// Client Profile (the Profile tab).
///
/// The person's name, number and Edit profile, then Preferences, AI Settings
/// and Account as grouped rows, and Log out. The page scrolls; the bottom bar
/// stays, with Profile selected.
///
/// Until the account comes from the API it shows the design's sample person.
/// The rows open settings screens that aren't built yet, so they do nothing
/// for now. Only "Read answers aloud" works (on this screen).
class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  /// Figma: space above the header, below the status bar.
  static const double _top = 19;

  /// Figma: space between the header and Edit profile.
  static const double _headerGap = 14;

  /// Figma: space above a section label and between the label and its rows.
  static const double _firstSectionGap = 14;
  static const double _sectionGap = 15;
  static const double _labelGap = 14;

  /// Figma: space between the last card and Log out.
  static const double _logOutGap = 15;

  /// What Edit profile saved; the design's sample until then.
  final ProfileStore _store = getIt<ProfileStore>();

  /// The assistant, speaking speed and read aloud chosen in AI Settings.
  final AiSettingsStore _ai = getIt<AiSettingsStore>();

  void _openAiSettings() =>
      Navigator.of(context).pushNamed(RouteNames.aiSettings);

  /// Unicode left-to-right isolate, so the number keeps its order in Arabic.
  static String _isolateLtr(String value) =>
      '${Unicode.LRI}$value${Unicode.PDI}';

  /// The name of the plan the user is on, for the Subscription row.
  String _currentPlanName() {
    final repository = getIt<SubscriptionRepository>();
    return repository.initial.plan(repository.currentPlan).nameKey.tr();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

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
                child: SingleChildScrollView(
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
                        ListenableBuilder(
                          listenable: _store,
                          builder: (context, _) {
                            final name = _store.name;
                            final phone = _store.phone;
                            return _Header(
                              name: name ?? LocaleKeys.profileName.tr(),
                              initials: name == null
                                  ? LocaleKeys.profileInitials.tr()
                                  : profileInitials(name),
                              phone: _isolateLtr(
                                phone == null
                                    ? LocaleKeys.profilePhone.tr()
                                    : maskPhone(phone),
                              ),
                              photo: _store.photo,
                            );
                          },
                        ),
                        SizedBox(height: _headerGap * scale),
                        TcButton(
                          label: LocaleKeys.profileEditProfile.tr(),
                          variant: TcButtonVariant.secondary,
                          icon: AppIcons.user,
                          onPressed: () => Navigator.of(
                            context,
                          ).pushNamed(RouteNames.editProfile),
                        ),
                        ProfileSection(
                          label: LocaleKeys.profilePreferences.tr(),
                          gap: _firstSectionGap,
                          labelGap: _labelGap,
                          rows: [
                            TcListRow(
                              title: LocaleKeys.profileAccessibility.tr(),
                              subtitle:
                                  LocaleKeys.profileAccessibilitySubtitle.tr(),
                              leadingIcon: AppIcons.eye,
                              onTap: () => Navigator.of(
                                context,
                              ).pushNamed(RouteNames.accessibility),
                            ),
                            BlocBuilder<AppPreferencesCubit, AppPreferences>(
                              buildWhen: (a, b) =>
                                  a.themePreference != b.themePreference,
                              builder: (context, prefs) => TcListRow(
                                title: LocaleKeys.profileAppearance.tr(),
                                leadingIcon: AppIcons.moon,
                                trailing: TcListRowTrailing.value,
                                // The current choice ("System" by default).
                                value: AppearanceView.label(
                                  prefs.themePreference,
                                ),
                                onTap: () => Navigator.of(
                                  context,
                                ).pushNamed(RouteNames.appearance),
                              ),
                            ),
                            TcListRow(
                              title: LocaleKeys.profileLanguage.tr(),
                              leadingIcon: AppIcons.globe,
                              trailing: TcListRowTrailing.value,
                              // The current language, in its own language.
                              value: AppLanguage.fromLocale(context.locale)
                                  .nameKey
                                  .tr(),
                              onTap: () => Navigator.of(context)
                                  .pushNamed(RouteNames.language),
                            ),
                            TcListRow(
                              title: LocaleKeys.profileNotifications.tr(),
                              leadingIcon: AppIcons.bell,
                              onTap: () => Navigator.of(
                                context,
                              ).pushNamed(RouteNames.notificationSettings),
                            ),
                          ],
                        ),
                        ListenableBuilder(
                          listenable: _ai,
                          builder: (context, _) => ProfileSection(
                            label: LocaleKeys.profileAiSettings.tr(),
                            gap: _sectionGap,
                            labelGap: _labelGap,
                            rows: [
                              TcListRow(
                                title: LocaleKeys.profileAssistant.tr(),
                                leadingIcon: AppIcons.volume,
                                trailing: TcListRowTrailing.value,
                                value: _ai.assistant.nameKey.tr(),
                                onTap: _openAiSettings,
                              ),
                              TcListRow(
                                title: LocaleKeys.profileSpeakingSpeed.tr(),
                                leadingIcon: AppIcons.sliders,
                                trailing: TcListRowTrailing.value,
                                value: _isolateLtr(_ai.speedLabel),
                                onTap: _openAiSettings,
                              ),
                              TcListRow(
                                title: LocaleKeys.profileReadAloud.tr(),
                                leadingIcon: AppIcons.volume,
                                trailing: TcListRowTrailing.toggle,
                                toggleValue: _ai.readAloud,
                                onToggle: _ai.setReadAloud,
                              ),
                            ],
                          ),
                        ),
                        ProfileSection(
                          label: LocaleKeys.profileAccount.tr(),
                          gap: _sectionGap,
                          labelGap: _labelGap,
                          rows: [
                            TcListRow(
                              title: LocaleKeys.profilePrivacy.tr(),
                              leadingIcon: AppIcons.lock,
                              onTap: () => Navigator.of(
                                context,
                              ).pushNamed(RouteNames.privacy),
                            ),
                            TcListRow(
                              title: LocaleKeys.profileSubscription.tr(),
                              subtitle: LocaleKeys.profileSubscriptionSubtitle
                                  .tr(args: [_currentPlanName()]),
                              leadingIcon: AppIcons.star,
                              // Subscribers see their subscription; Free users
                              // go straight to the plans.
                              onTap: () => Navigator.of(context).pushNamed(
                                getIt<SubscriptionRepository>().currentPlan ==
                                        PlanId.free
                                    ? RouteNames.subscription
                                    : RouteNames.subscribed,
                              ),
                            ),
                            TcListRow(
                              title: LocaleKeys.profileHelp.tr(),
                              subtitle: LocaleKeys.profileHelpSubtitle.tr(),
                              leadingIcon: AppIcons.help,
                              onTap: () => Navigator.of(
                                context,
                              ).pushNamed(RouteNames.helpSupport),
                            ),
                            TcListRow(
                              title: LocaleKeys.profileTerms.tr(),
                              leadingIcon: AppIcons.file,
                              onTap: () => Navigator.of(
                                context,
                              ).pushNamed(RouteNames.terms),
                            ),
                          ],
                        ),
                        ProfileSection(
                          gap: _logOutGap,
                          labelGap: 0,
                          rows: [
                            TcListRow(
                              title: LocaleKeys.profileLogOut.tr(),
                              leadingIcon: AppIcons.logOut,
                              trailing: TcListRowTrailing.none,
                              onTap: () => Navigator.of(
                                context,
                              ).pushNamed(RouteNames.logOut),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            TcBottomNav(
              items: clientNavItems(),
              currentIndex: ClientNavTab.profile,
              onTap: (index) => openClientTab(
                context,
                current: ClientNavTab.profile,
                target: index,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The avatar with initials, the name and the number.
class _Header extends StatelessWidget {
  const _Header({
    required this.name,
    required this.initials,
    required this.phone,
    this.photo,
  });

  final String name;
  final String initials;
  final String phone;
  final Uint8List? photo;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final t = context.tcText;
    final scale = context.tcScale;

    return TcWordRow(
      gap: TcSpacing.s16 * scale,
      leading: ProfileAvatar(initials: initials, photo: photo),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2 * scale,
        children: [
          TcFocusOnOpen(
            child: Text(
              name,
              style: t.titleLarge.copyWith(color: c.textPrimary),
            ),
          ),
          Text(phone, style: t.bodyMedium.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}
