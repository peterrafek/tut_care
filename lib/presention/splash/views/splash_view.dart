import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import '../../../core/constans/app_images.dart';
import '../../../core/global_cubit/global_cubit.dart';
import '../../../core/global_cubit/global_state.dart';
import '../../../core/l10n/locale_keys.dart';
import '../../../core/theme/theme.dart';

/// C01 · Splash (Figma node 377:51836).
///
/// The Tut Care logo on `bg/canvas`. It's shown only while the session
/// loads: where to go next (onboarding/sign-in or the role's Home for
/// returning users) is decided by [GlobalCubit]; this view just waits for
/// that decision and then replaces itself.
///
/// Dev & a11y notes: shown < 1.5 s · announce "Tut Care, loading" to screen
/// readers · no animation (so nothing to disable for Reduce motion).
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  /// Figma: 200 × 200 logo.
  static const double _logoSize = 200;

  /// Figma places the logo 294.5px from the top of the 797px-tall content
  /// area (below the status bar), i.e. 4px above its centre. As an
  /// Alignment: 2 × 294.5 / (797 − 200) − 1 ≈ −0.0134. Being proportional,
  /// it keeps the same position on taller and shorter phones.
  static const Alignment _logoAlignment = Alignment(0, -0.0134);

  /// Dev-only: `flutter run --dart-define=TC_HOLD_SPLASH=true` keeps this
  /// screen up for design review instead of moving on after loading.
  /// Defaults to false, so normal and release builds are unaffected.
  static const bool _holdForPreview = bool.fromEnvironment('TC_HOLD_SPLASH');

  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // This screen now replaces the native launch screen.
      FlutterNativeSplash.remove();
      _announceLoading();
      // The session may have finished loading before this screen appeared.
      _goToNextScreenIfReady();
    });
  }

  /// Screen readers don't read a screen's content on their own, so the
  /// "Tut Care, loading" message from the design is announced explicitly.
  void _announceLoading() {
    SemanticsService.sendAnnouncement(
      View.of(context),
      LocaleKeys.splashSemanticLabel.tr(),
      Directionality.of(context),
    );
  }

  void _goToNextScreenIfReady() {
    if (!mounted || _hasNavigated || _holdForPreview) return;
    final cubit = context.read<GlobalCubit>();
    final nextRoute = cubit.redirectedScreen;
    if (nextRoute == null) return;
    _hasNavigated = true;
    Navigator.of(context).pushReplacementNamed(
      nextRoute,
      arguments: cubit.redirectedArguments,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<GlobalCubit, GlobalState>(
      listenWhen: (previous, current) => current is LoadedRedirectedScreen,
      listener: (context, state) => _goToNextScreenIfReady(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        // System bars blend into the canvas, as in the Figma frame.
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: colors.bgCanvas,
          systemNavigationBarIconBrightness:
              isDark ? Brightness.light : Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: colors.bgCanvas,
          // The Figma content area runs from below the status bar to the
          // bottom edge, so only the top inset is excluded.
          body: SafeArea(
            bottom: false,
            child: Align(
              alignment: _logoAlignment,
              child: Semantics(
                label: LocaleKeys.splashSemanticLabel.tr(),
                image: true,
                child: Image.asset(
                  AppImages.tutCareLogo,
                  width: _logoSize,
                  height: _logoSize,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
