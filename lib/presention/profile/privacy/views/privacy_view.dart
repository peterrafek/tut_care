import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constans/app_icons.dart';
import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/permissions/permission_status_service.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../views/profile_section.dart';
import '../../views/back_to_profile.dart';

/// Privacy & permissions (Profile → Privacy & permissions).
///
/// Permissions shows how Location, Camera, Microphone and Notifications are
/// set on the phone; tapping one opens the app's page in phone Settings, and
/// the values refresh on return. Delete account is pinned at the bottom
/// and opens its own screen.
class PrivacyView extends StatefulWidget {
  const PrivacyView({super.key});

  @override
  State<PrivacyView> createState() => _PrivacyViewState();
}

class _PrivacyViewState extends State<PrivacyView> with WidgetsBindingObserver {
  /// Figma: the title sits a little lower than the shared app bar puts it.
  static const double _titleDrop = 3;

  /// Figma: space between the app bar and "Permissions" (19 below the app
  /// bar's usual place), and the section gaps as on Profile.
  static const double _top = 16;
  static const double _labelGap = 14;

  /// Figma: Delete account sits near the bottom edge.
  static const double _bottom = 24;

  final PermissionStatusService _permissions = getIt<PermissionStatusService>();

  /// Null until read (the row then shows no value).
  Map<AppPermission, AppPermissionState>? _states;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from phone Settings: show what changed.
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final states = {
      for (final p in AppPermission.values) p: await _permissions.status(p),
    };
    if (mounted) setState(() => _states = states);
  }

  String? _value(AppPermission permission) => switch (_states?[permission]) {
        AppPermissionState.whileUsing => LocaleKeys.privacyWhileUsing.tr(),
        AppPermissionState.allowed => LocaleKeys.privacyAllowed.tr(),
        AppPermissionState.notAllowed => LocaleKeys.privacyNotAllowed.tr(),
        null => null,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    TcListRow permission(AppPermission p, String title, String icon) =>
        TcListRow(
          title: title,
          leadingIcon: icon,
          trailing: TcListRowTrailing.value,
          value: _value(p),
          onTap: _permissions.openSettings,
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
                  title: LocaleKeys.privacyTitle.tr(),
                  onBack: () => backToProfile(context),
                ),
              ),
              Expanded(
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
                        ProfileSection(
                          label: LocaleKeys.privacyPermissions.tr(),
                          gap: 0,
                          labelGap: _labelGap,
                          rows: [
                            permission(
                              AppPermission.location,
                              LocaleKeys.privacyLocation.tr(),
                              AppIcons.mapPin,
                            ),
                            permission(
                              AppPermission.camera,
                              LocaleKeys.privacyCamera.tr(),
                              AppIcons.camera,
                            ),
                            permission(
                              AppPermission.microphone,
                              LocaleKeys.privacyMicrophone.tr(),
                              AppIcons.mic,
                            ),
                            permission(
                              AppPermission.notifications,
                              LocaleKeys.privacyNotifications.tr(),
                              AppIcons.bell,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Pinned at the bottom, apart from the permissions.
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  TcSpacing.s24 * scale,
                  TcSpacing.s16 * scale,
                  TcSpacing.s24 * scale,
                  _bottom * scale,
                ),
                child: TcContentWidth(
                  child: ProfileSection(
                    gap: 0,
                    labelGap: 0,
                    rows: [
                      TcListRow(
                        title: LocaleKeys.privacyDeleteAccount.tr(),
                        leadingIcon: AppIcons.cross,
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed(RouteNames.deleteAccount),
                      ),
                    ],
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
