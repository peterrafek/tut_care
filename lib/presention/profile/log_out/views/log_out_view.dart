import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../api/auth/auth_repository.dart';
import '../../../../core/accessibility/tc_focus_on_open.dart';
import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../views/back_to_profile.dart';

/// S11 · Log out (Profile → Log out).
///
/// A card centred on the `bg/overlay` scrim asks to confirm. Log out opens
/// the first screen with nothing to go back to; Cancel returns to Profile.
///
/// Log out calls `POST /auth/logout` and then clears the session and this
/// person's local data on the phone (name, requests, suggestions). The
/// device id and the language, accessibility and appearance settings stay.
class LogOutView extends StatefulWidget {
  const LogOutView({super.key, this.signOut});

  /// Signs out (server call, then this device); replaced in tests.
  final Future<void> Function()? signOut;

  @override
  State<LogOutView> createState() => _LogOutViewState();
}

class _LogOutViewState extends State<LogOutView> {
  bool _busy = false;

  /// Asks the server to end the session, then removes the tokens, the cached
  /// role and this person's data from the phone, even if the server could not
  /// be reached. The session listener then opens Welcome.
  Future<void> _logOut() async {
    if (_busy) return; // no double tap
    setState(() => _busy = true);
    await (widget.signOut ?? getIt<AuthRepository>().logout)();
    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route != null && route.isCurrent) {
      await Navigator.of(context).pushNamedAndRemoveUntil(
        RouteNames.welcome,
        (_) => false,
      );
    }
  }

  /// Figma: the card's distance from the screen sides, its corner radius
  /// and its padding.
  static const double _sideMargin = TcSpacing.s20;
  static const double _radius = TcRadius.xl;
  static const double _padding = TcSpacing.s24;

  /// Figma: space between the title, the message and the buttons.
  static const double _gap = TcSpacing.s16;

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    // The sides don't grow with large text, which needs the width.
    final side = math.min(1.0, scale);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The scrim is dark in both themes, so the bar icons are light.
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: colors.bgOverlay,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: colors.bgOverlay,
        // Figma centres the card on the whole screen; the same space above
        // and below keeps it centred and clear of the system bars.
        // Large text makes the card taller than the screen: it scrolls.
        body: LayoutBuilder(
          builder: (context, constraints) {
            final insets = MediaQuery.paddingOf(context);
            final vertical = math.max(insets.top, insets.bottom);
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: _sideMargin * side,
                vertical: vertical,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(0, constraints.maxHeight - 2 * vertical),
                ),
                child: Center(
                  child: ConstrainedBox(
                    // Doesn't stretch across a tablet.
                    constraints: const BoxConstraints(
                      maxWidth: TcSizes.contentMaxWidth,
                    ),
                    child: Semantics(
                      scopesRoute: true,
                      namesRoute: true,
                      explicitChildNodes: true,
                      label: LocaleKeys.logOutTitle.tr(),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.bgSurfaceRaised,
                          borderRadius: BorderRadius.circular(_radius * scale),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: _padding * side,
                            vertical: _padding * scale,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: _gap * scale,
                            children: [
                              TcFocusOnOpen(
                                child: TcWholeWords(
                                  child: Text(
                                    LocaleKeys.logOutTitle.tr(),
                                    style: text.titleLarge.copyWith(
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              TcWholeWords(
                                child: Text(
                                  LocaleKeys.logOutMessage.tr(),
                                  style: text.bodyLarge.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                              // Figma: the same red (#DC2626) in light and
                              // dark, with the dark-mode label colour; the
                              // dark `bg/danger` token is the lighter #F87171.
                              Theme(
                                data: Theme.of(context).copyWith(
                                  extensions: [
                                    colors.copyWith(
                                      bgDanger: const Color(0xFFDC2626),
                                    ),
                                    text,
                                  ],
                                ),
                                child: TcButton(
                                  label: LocaleKeys.logOutConfirm.tr(),
                                  variant: TcButtonVariant.danger,
                                  loading: _busy,
                                  onPressed: _logOut,
                                ),
                              ),
                              TcButton(
                                label: LocaleKeys.logOutCancel.tr(),
                                variant: TcButtonVariant.secondary,
                                onPressed:
                                    _busy ? null : () => backToProfile(context),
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
          },
        ),
      ),
    );
  }
}
