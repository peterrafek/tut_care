import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/di.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../views_model/live_assist_cubit.dart';
import '../views_model/live_assist_intent.dart';
import '../views_model/live_assist_state.dart';
import 'live_colors.dart';
import 'live_controls.dart';

/// Live Assist: the back camera over the whole screen, with Back and the
/// flashlight at the top and End, Pause and Ask at the bottom.
///
/// Open it with `openLiveAssist`.
class LiveAssistView extends StatelessWidget {
  const LiveAssistView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LiveAssistCubit>(
      create: (_) =>
          getIt<LiveAssistCubit>()..doIntent(intent: StartLiveIntent()),
      child: const _LiveAssistBody(),
    );
  }
}

class _LiveAssistBody extends StatefulWidget {
  const _LiveAssistBody();

  @override
  State<_LiveAssistBody> createState() => _LiveAssistBodyState();
}

class _LiveAssistBodyState extends State<_LiveAssistBody> {
  final _controlsKey = GlobalKey();
  late final AppLifecycleListener _lifecycle;
  late final LiveAssistCubit _cubit = context.read<LiveAssistCubit>();

  /// The status last told to the user.
  LiveStatus _status = LiveStatus.starting;

  bool _openedSettings = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _cubit.doIntent(intent: AppHiddenIntent()),
      onResume: _onShown,
    );
    // The camera also runs behind the phone's navigation bar.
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

  /// Back from Settings without the camera: the tap there closed the message,
  /// and it still holds.
  Future<void> _onShown() async {
    await _cubit.doIntent(intent: AppShownIntent());
    if (!mounted || !_openedSettings) return;
    _openedSettings = false;
    if (_cubit.state.error case final error?) _showError(error);
  }

  void _openSettings() {
    _openedSettings = true;
    _cubit.doIntent(intent: OpenSettingsIntent());
  }

  void _end() => _cubit.doIntent(intent: EndLiveIntent());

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

  void _onStatus(BuildContext context, LiveAssistState now) {
    final before = _status;
    _status = now.status;
    switch (now.status) {
      case LiveStatus.live:
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        _announce(
          before == LiveStatus.paused
              ? LocaleKeys.liveAssistResumed
              : LocaleKeys.liveAssistStarted,
        );
      case LiveStatus.paused:
        _announce(LocaleKeys.liveAssistPaused);
      case LiveStatus.ended:
        ScaffoldMessenger.of(context).removeCurrentSnackBar();
        // Assertive, so that the screen underneath doesn't talk over it.
        if (before == LiveStatus.live || before == LiveStatus.paused) {
          _announce(
            LocaleKeys.liveAssistEnded,
            assertiveness: Assertiveness.assertive,
          );
        }
        // Not when the phone's own back has already closed the screen.
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          Navigator.of(context).pop();
        }
      case LiveStatus.error:
        _showError(now.error!);
      case LiveStatus.starting:
        // Trying again.
        ScaffoldMessenger.of(context).removeCurrentSnackBar();
    }
  }

  /// Stays until the camera works: its button is the only way to get there.
  void _showError(LiveError error) => switch (error) {
        LiveError.cameraDenied => _show(
            LocaleKeys.cameraDenied,
            action: LocaleKeys.requestPersonSettings,
            onAction: _openSettings,
          ),
        LiveError.cameraUnavailable => _show(
            LocaleKeys.cameraUnavailable,
            action: LocaleKeys.endTripRetry,
            onAction: () => _cubit.doIntent(intent: RetryCameraIntent()),
          ),
      };

  /// Then back to the camera's message, if that is what it replaced.
  Future<void> _showAskUnavailable() async {
    final reason = await _show(LocaleKeys.liveAssistAskUnavailable).closed;
    if (!mounted || reason == SnackBarClosedReason.remove) return;
    if (_cubit.state.error case final error?) _showError(error);
  }

  /// A message above the buttons, never over them. Screen readers read it out
  /// when it appears.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> _show(
    String key, {
    String? action,
    VoidCallback? onAction,
  }) {
    final box = _controlsKey.currentContext?.findRenderObject() as RenderBox?;
    final messenger = ScaffoldMessenger.of(context)..removeCurrentSnackBar();
    return messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(
          TcSpacing.screenMargin,
          0,
          TcSpacing.screenMargin,
          box?.size.height ?? 0,
        ),
        content: Text(key.tr()),
        persist: action != null,
        dismissDirection:
            action == null ? DismissDirection.down : DismissDirection.none,
        action: action == null
            ? null
            : SnackBarAction(
                label: action.tr(),
                onPressed: onAction!,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = LiveColors.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<LiveAssistCubit, LiveAssistState>(
          listenWhen: (before, now) => before.status != now.status,
          listener: _onStatus,
        ),
        BlocListener<LiveAssistCubit, LiveAssistState>(
          listenWhen: (before, now) => before.askRefusals != now.askRefusals,
          listener: (_, _) => _showAskUnavailable(),
        ),
      ],
      child: PopScope(
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) _end();
        },
        child: TcSystemUiRegion(
          navigationBarColor: Colors.transparent,
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: LocaleKeys.navLive.tr(),
            child: Scaffold(
              backgroundColor: colors.backdrop,
              body: BlocBuilder<LiveAssistCubit, LiveAssistState>(
                builder: (context, state) => Stack(
                  fit: StackFit.expand,
                  children: [
                    if (state.cameraOpen)
                      ExcludeSemantics(child: _cubit.camera.buildPreview()),
                    const LiveGradients(),
                    PositionedDirectional(
                      top: 0,
                      start: 0,
                      end: 0,
                      child: LiveTopControls(
                        hasTorch: state.hasTorch,
                        torchOn: state.torchOn,
                        onBack: _end,
                        onTorch: () =>
                            _cubit.doIntent(intent: ToggleTorchIntent()),
                      ),
                    ),
                    PositionedDirectional(
                      bottom: 0,
                      start: 0,
                      end: 0,
                      child: LiveBottomControls(
                        key: _controlsKey,
                        status: state.status,
                        onEnd: _end,
                        onPause: () =>
                            _cubit.doIntent(intent: TogglePauseIntent()),
                        onAsk: () => _cubit.doIntent(
                          intent: AskIntent(
                            languageCode: context.locale.languageCode,
                          ),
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
    );
  }
}
