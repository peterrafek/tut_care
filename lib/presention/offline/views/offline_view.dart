import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/global_cubit/global_cubit.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/router/launch_destination.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';

/// "You're offline": shown when there is no connection.
///
/// There is no app bar: a warning circle with a crossed-out Wi-Fi icon, a
/// title and a line of explanation sit centred above the Try again button
/// pinned below. The draft request is kept on the phone.
///
/// Try again runs the launch check again. While it runs the button shows its
/// loading state and "Checking your connection" is announced; if the phone
/// is still offline that is announced too.
class OfflineView extends StatefulWidget {
  const OfflineView({super.key, this.retry});

  /// The launch check; defaults to the app's [GlobalCubit].
  final Future<LaunchDestination> Function()? retry;

  @override
  State<OfflineView> createState() => _OfflineViewState();
}

class _OfflineViewState extends State<OfflineView> {
  /// Figma: the 44 icon in the 96 circle.
  static const double _icon = 44;

  bool _checking = false;

  void _announce(String text) => SemanticsService.sendAnnouncement(
        View.of(context),
        text,
        Directionality.of(context),
      );

  Future<LaunchDestination> _check() {
    final custom = widget.retry;
    if (custom != null) return custom();
    return context.read<GlobalCubit>().retryLaunch();
  }

  Future<void> _tryAgain() async {
    if (_checking) return;
    setState(() => _checking = true);
    _announce(LocaleKeys.offlineChecking.tr());
    LaunchDestination destination;
    try {
      destination = await _check();
    } on Object {
      destination = LaunchDestination.offline;
    }
    if (!mounted) return;
    if (destination.route == RouteNames.offline) {
      setState(() => _checking = false);
      _announce(LocaleKeys.offlineStillOffline.tr());
      return;
    }
    await Navigator.of(context).pushNamedAndRemoveUntil(
      destination.route,
      (_) => false,
      arguments: destination.arguments,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;

    return TcSystemUiRegion(
      child: Scaffold(
        backgroundColor: colors.bgCanvas,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: TcStatusMessage(
                  icon: AppIcons.wifiOffLarge,
                  iconSize: _icon,
                  iconColor: colors.textWarning,
                  circleColor: colors.bgWarningSubtle,
                  title: LocaleKeys.offlineTitle.tr(),
                  message: LocaleKeys.offlineMessage.tr(),
                  focusTitle: true,
                ),
              ),
            ),
            TcStickyActions(
              child: TcContentWidth(
                child: TcButton(
                  label: LocaleKeys.offlineTryAgain.tr(),
                  loading: _checking,
                  onPressed: _tryAgain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
