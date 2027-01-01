import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../api/auth/auth_repository.dart';
import '../../../../api/config/config_repository.dart';
import '../../../../core/cache/local_user_data.dart';
import '../../../../core/cache/profile_store.dart';
import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/l10n/tc_digits.dart';
import '../../../../core/phone/phone_number.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../auth_error_text.dart';
import '../views_model/verification_cubit.dart';
import 'verification_code_field.dart';

/// C06 · Verification code (Figma node 377:52030).
///
/// Dev & a11y notes: one field with 6 visual boxes (single TextField,
/// autofillHints: oneTimeCode). The resend wait and the code's life come
/// from the server (`resendAfter`, `expiresIn`) and are worked out from the
/// clock, so they stay right after the app was in the background. A wrong
/// code, an expired code, a 429 and a lost connection each get a message,
/// announced and focused; the countdown itself is not announced.
class VerificationCodeView extends StatefulWidget {
  const VerificationCodeView({super.key, required this.args, this.now});

  final VerificationArgs args;

  /// The clock; replaced in tests.
  final DateTime Function()? now;

  @override
  State<VerificationCodeView> createState() => _VerificationCodeViewState();
}

class _VerificationCodeViewState extends State<VerificationCodeView>
    with WidgetsBindingObserver {
  late final VerificationCubit _cubit;
  final _code = TextEditingController();
  final _errorFocus = FocusNode();
  Timer? _ticker;
  bool _expiredAnnounced = false;

  DateTime _now() => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _cubit = VerificationCubit(
      args: widget.args,
      auth: getIt<AuthRepository>(),
      config: getIt<ConfigRepository>(),
      userData: getIt<LocalUserData>(),
      profile: getIt<ProfileStore>(),
      now: widget.now,
    );
    WidgetsBinding.instance.addObserver(this);
    // The clock is read at every tick, so a tick missed in the background
    // costs nothing.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _code.dispose();
    _errorFocus.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() {
    if (!mounted) return;
    final expiresAt = _cubit.state.expiresAt;
    if (!_expiredAnnounced &&
        expiresAt != null &&
        !_now().isBefore(expiresAt)) {
      _expiredAnnounced = true;
      _announce(LocaleKeys.verificationCodeExpired.tr());
    }
    setState(() {});
  }

  void _announce(String text) => SemanticsService.sendAnnouncement(
        View.of(context),
        text,
        Directionality.of(context),
      );

  /// Back and "Change number" return to C05 · Phone number.
  void _goBack() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(RouteNames.phone);
    }
  }

  void _verify() => _cubit.doIntent(intent: VerifyCodeIntent(_code.text));

  String? _errorText(VerificationState state) {
    final until = state.lockedUntil;
    if (until != null && _now().isBefore(until)) {
      return LocaleKeys.authErrorRateLimited.tr(
        args: [context.localDigits(formatWait(until.difference(_now())))],
      );
    }
    if (state.status != VerificationStatus.failed) return null;
    if (state.incomplete) return LocaleKeys.verificationIncomplete.tr();
    return authErrorText(context, state.error, state.failedCall);
  }

  void _onState(BuildContext context, VerificationState state) {
    final previous = _lastState;
    _lastState = state;
    if (state.status == VerificationStatus.signedIn) {
      final destination = state.destination!;
      Navigator.of(context).pushNamedAndRemoveUntil(
        destination.route,
        (_) => false,
        arguments: destination.arguments,
      );
      return;
    }
    if (previous != null && state.sentCount > previous.sentCount) {
      // A new code was sent: say so, and start from an empty field.
      _code.clear();
      _expiredAnnounced = false;
      _announce(
        LocaleKeys.verificationCodeSent.tr(
          args: [PhoneNumber.mask(widget.args.phone)],
        ),
      );
      return;
    }
    final message = _errorText(state);
    if (message != null && state.status == VerificationStatus.failed) {
      _announce(message);
      _errorFocus.requestFocus();
    }
  }

  VerificationState? _lastState;

  /// Unicode left-to-right isolate, so the number keeps its order in Arabic.
  static String _isolateLtr(String value) =>
      '${Unicode.LRI}$value${Unicode.PDI}';

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<VerificationCubit, VerificationState>(
        listener: _onState,
        builder: (context, state) {
          final now = _now();
          final error = _errorText(state);
          final locked =
              state.lockedUntil != null && now.isBefore(state.lockedUntil!);
          final expired =
              state.expiresAt != null && !now.isBefore(state.expiresAt!);
          final resendIn = state.resendAt.difference(now);
          final canResend = !locked && resendIn <= Duration.zero;

          return TcSystemUiRegion(
            child: Scaffold(
              backgroundColor: colors.bgCanvas,
              body: Column(
                children: [
                  Expanded(
                    child: SafeArea(
                      bottom: false,
                      child: Column(
                        children: [
                          TcAppBar(
                            title: LocaleKeys.verificationAppBarTitle.tr(),
                            onBack: _goBack,
                          ),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                TcSpacing.s24 * scale,
                                TcSpacing.s16 * scale,
                                TcSpacing.s24 * scale,
                                TcSpacing.s24 * scale,
                              ),
                              child: TcContentWidth(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: TcSpacing.s16 * scale,
                                  children: [
                                    Text(
                                      LocaleKeys.verificationCodeSentTo.tr(
                                        args: [
                                          _isolateLtr(
                                            PhoneNumber.mask(widget.args.phone),
                                          ),
                                        ],
                                      ),
                                      style: context.tcText.bodyLarge.copyWith(
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                    VerificationCodeField(
                                      semanticLabel: LocaleKeys
                                          .verificationCodeFieldLabel
                                          .tr(),
                                      controller: _code,
                                      enabled: !state.busy,
                                      hasError: error != null,
                                      onSubmitted: (_) => _verify(),
                                    ),
                                    if (error != null)
                                      Focus(
                                        focusNode: _errorFocus,
                                        child: Semantics(
                                          liveRegion: true,
                                          child: TcBanner(
                                            type: TcBannerType.error,
                                            title:
                                                LocaleKeys.authErrorTitle.tr(),
                                            message: error,
                                          ),
                                        ),
                                      )
                                    else if (expired)
                                      TcBanner(
                                        type: TcBannerType.error,
                                        title: LocaleKeys.authErrorTitle.tr(),
                                        message: LocaleKeys
                                            .verificationCodeExpired
                                            .tr(),
                                      )
                                    else
                                      TcBanner(
                                        title: LocaleKeys
                                            .verificationBannerTitle
                                            .tr(),
                                        message: LocaleKeys
                                            .verificationBannerMessage
                                            .tr(),
                                      ),
                                    _ResendButton(
                                      canResend: canResend,
                                      loading: state.status ==
                                          VerificationStatus.resending,
                                      remaining: resendIn,
                                      onPressed: () => _cubit.doIntent(
                                        intent: const ResendCodeIntent(),
                                      ),
                                    ),
                                    TcButton(
                                      label: LocaleKeys.verificationChangeNumber
                                          .tr(),
                                      variant: TcButtonVariant.tertiary,
                                      onPressed: _goBack,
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
                  TcStickyActions(
                    child: TcContentWidth(
                      child: TcButton(
                        label: LocaleKeys.verificationVerify.tr(),
                        loading: state.status == VerificationStatus.verifying,
                        onPressed: locked ? null : _verify,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// "Resend code", or "Resend code in 0:42" while the server asks to wait.
/// A screen reader hears a steady label, not a number that changes every
/// second.
class _ResendButton extends StatelessWidget {
  const _ResendButton({
    required this.canResend,
    required this.loading,
    required this.remaining,
    required this.onPressed,
  });

  final bool canResend;
  final bool loading;
  final Duration remaining;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (canResend) {
      return TcButton(
        label: LocaleKeys.verificationResendCode.tr(),
        variant: TcButtonVariant.tertiary,
        loading: loading,
        onPressed: onPressed,
      );
    }
    final wait = remaining.isNegative ? Duration.zero : remaining;
    return Semantics(
      button: true,
      enabled: false,
      label: LocaleKeys.verificationResendNotYet.tr(),
      excludeSemantics: true,
      child: TcButton(
        label: LocaleKeys.verificationResendIn.tr(
          args: [context.localDigits(formatWait(wait))],
        ),
        variant: TcButtonVariant.tertiary,
        onPressed: null,
      ),
    );
  }
}
