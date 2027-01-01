import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constans/app_icons.dart';
import '../../../core/di/di.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../home/views/back_to_home.dart';
import '../../live_assist/views/live_controls.dart';
import '../../live_assist/views_model/live_assist_state.dart';
import '../views_model/share_screen_cubit.dart';
import '../views_model/share_screen_intent.dart';
import '../views_model/share_screen_state.dart';

/// Share Screen: Live Assist's controls around a screen-sharing sign, on a
/// dark background in both themes.
///
/// Open it with `openShareScreen`.
class ShareScreenView extends StatelessWidget {
  const ShareScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ShareScreenCubit>(
      create: (_) =>
          getIt<ShareScreenCubit>()..doIntent(intent: StartShareIntent()),
      child: const _ShareScreenBody(),
    );
  }
}

class _ShareScreenBody extends StatefulWidget {
  const _ShareScreenBody();

  @override
  State<_ShareScreenBody> createState() => _ShareScreenBodyState();
}

class _ShareScreenBodyState extends State<_ShareScreenBody> {
  final _controlsKey = GlobalKey();
  late final AppLifecycleListener _lifecycle;
  late final ShareScreenCubit _cubit = context.read<ShareScreenCubit>();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _cubit.doIntent(intent: ShareHiddenIntent()),
      onShow: () => _cubit.doIntent(intent: ShareShownIntent()),
    );
    // The background also runs behind the phone's navigation bar.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    // How the other screens are shown.
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }

  void _end() => _cubit.doIntent(intent: EndShareIntent());

  void _announce(
    String key, {
    Assertiveness assertiveness = Assertiveness.polite,
  }) =>
      SemanticsService.sendAnnouncement(
        View.of(context),
        key.tr(),
        Directionality.of(context),
        assertiveness: assertiveness,
      );

  void _onStatus(BuildContext context, ShareScreenState now) {
    switch (now.status) {
      case LiveStatus.live:
        _announce(LocaleKeys.liveAssistResumed);
      case LiveStatus.paused:
        _announce(LocaleKeys.liveAssistPaused);
      case LiveStatus.ended:
        ScaffoldMessenger.of(context).removeCurrentSnackBar();
        // Assertive, so that Home doesn't talk over it.
        _announce(
          LocaleKeys.liveAssistEnded,
          assertiveness: Assertiveness.assertive,
        );
        // Not when the phone's own back has already closed the screen.
        if (ModalRoute.of(context)?.isCurrent ?? false) backToHome(context);
      case LiveStatus.starting || LiveStatus.error:
        break;
    }
  }

  /// Above the buttons, never over them. Screen readers read it out when it
  /// appears.
  void _showAskUnavailable() {
    final box = _controlsKey.currentContext?.findRenderObject() as RenderBox?;
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(
            TcSpacing.screenMargin,
            0,
            TcSpacing.screenMargin,
            box?.size.height ?? 0,
          ),
          content: Text(LocaleKeys.liveAssistAskUnavailable.tr()),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ShareScreenCubit, ShareScreenState>(
          listenWhen: (before, now) => before.status != now.status,
          listener: _onStatus,
        ),
        BlocListener<ShareScreenCubit, ShareScreenState>(
          listenWhen: (before, now) => before.askRefusals != now.askRefusals,
          listener: (_, _) => _showAskUnavailable(),
        ),
      ],
      child: PopScope(
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) _end();
        },
        child: TcSystemUiRegion(
          // Dark in both themes, so the phone's own icons are always light.
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: Colors.transparent,
            ),
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: LocaleKeys.homeShareScreen.tr(),
              child: Scaffold(
                backgroundColor: TcColors.dark.bgOverlay,
                body: BlocBuilder<ShareScreenCubit, ShareScreenState>(
                  builder: (context, state) => Column(
                    children: [
                      LiveTopControls(
                        hasTorch: state.hasTorch,
                        torchOn: state.torchOn,
                        onBack: _end,
                        onTorch: () =>
                            _cubit.doIntent(intent: ToggleShareTorchIntent()),
                      ),
                      const Expanded(child: _SharingSign()),
                      LiveBottomControls(
                        key: _controlsKey,
                        status: state.status,
                        askColor: TcColors.dark.bgSurfaceRaised,
                        onEnd: _end,
                        onPause: () =>
                            _cubit.doIntent(intent: TogglePauseShareIntent()),
                        onAsk: () => _cubit.doIntent(
                          intent: AskAboutScreenIntent(
                            languageCode: context.locale.languageCode,
                          ),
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
    );
  }
}

/// The large screen with an arrow. Decorative: the screen's name says the same.
class _SharingSign extends StatelessWidget {
  const _SharingSign();

  static const double _size = 104;

  /// Design: a little above the middle between the two rows of buttons.
  static const Alignment _place = Alignment(0, -.119);

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: TcSpacing.s16),
      child: Align(
        alignment: _place,
        // Smaller only where the buttons leave too little room.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: TcIcon(
            AppIcons.screenSharing,
            size: _size,
            color: dark ? c.bgBrand : c.bgAccent,
            matchTextDirection: true,
          ),
        ),
      ),
    );
  }
}
