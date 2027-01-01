import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/availability/not_available.dart';
import '../../../../core/di/di.dart';
import '../../../../core/l10n/app_language.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/phone/phone_number.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/speech/speech_service.dart';
import '../../../../core/speech/voice_typing.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../auth_error_text.dart';
import '../../verification_code/views_model/verification_cubit.dart';
import '../views_model/phone_cubit.dart';

/// C05 · Phone number (Figma node 377:51984).
///
/// Dev & a11y notes: number keypad, autofill from SIM where available. The
/// same screen signs in returning users, so there is no separate "login".
class PhoneView extends StatelessWidget {
  const PhoneView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<PhoneCubit>(),
        child: const _PhoneBody(),
      );
}

class _PhoneBody extends StatefulWidget {
  const _PhoneBody();

  @override
  State<_PhoneBody> createState() => _PhoneBodyState();
}

class _PhoneBodyState extends State<_PhoneBody> {
  final _controller = TextEditingController();
  final _fieldFocus = FocusNode();
  final _errorFocus = FocusNode();
  final _speech = getIt<SpeechService>();

  /// Only digits belong in the number.
  late final _voice = VoiceTyping(
    _speech,
    _controller,
    clean: (heard) => heard.replaceAll(RegExp('[^0-9٠-٩+]'), ''),
  )..addListener(_onVoice);

  void _onVoice() => setState(() {});

  void _toggleVoice() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    _voice.toggle(
      languageCode: context.locale.languageCode,
      onFailure: (failure) {
        if (mounted) showSpeechFailure(context, failure, _speech);
      },
    );
  }

  @override
  void dispose() {
    _voice.dispose();
    _controller.dispose();
    _fieldFocus.dispose();
    _errorFocus.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    _voice.stop();
    context.read<PhoneCubit>().doIntent(
          intent: SubmitPhoneIntent(
            input: _controller.text,
            language: AppLanguage.fromLocale(context.locale).code,
          ),
        );
  }

  String? _fieldError(PhoneState state) => switch (state.fieldIssue) {
        PhoneFieldIssue.empty => LocaleKeys.phoneErrorEmpty.tr(),
        PhoneFieldIssue.invalid => LocaleKeys.phoneErrorInvalid.tr(),
        null => null,
      };

  String? _apiError(BuildContext context, PhoneState state) {
    if (state.status != PhoneStatus.failed) return null;
    if (state.termsUnavailable) {
      return LocaleKeys.authErrorTermsUnavailable.tr();
    }
    return authErrorText(context, state.error, AuthCall.requestCode);
  }

  void _onState(BuildContext context, PhoneState state) {
    if (state.status == PhoneStatus.sent) {
      final phone = state.phone!;
      SemanticsService.sendAnnouncement(
        View.of(context),
        LocaleKeys.verificationCodeSent.tr(args: [PhoneNumber.mask(phone)]),
        Directionality.of(context),
      );
      Navigator.of(context).pushNamed(
        RouteNames.verificationCode,
        arguments: VerificationArgs(
          phone: phone,
          challenge: state.challenge!,
          sentAt: state.sentAt!,
          language: AppLanguage.fromLocale(context.locale).code,
        ),
      );
      return;
    }
    final message = _fieldError(state) ?? _apiError(context, state);
    if (message == null) return;
    // Say what is wrong, and move focus to it.
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
    if (state.fieldIssue != null) {
      _fieldFocus.requestFocus();
    } else {
      _errorFocus.requestFocus();
    }
  }

  /// Figma: the field box on this screen is 82px tall ("Filled" state).
  static const double _fieldMinHeight = 82;

  /// Back returns to C04 · Role, also when this screen has nothing to pop to
  /// (opened directly, or after logging out).
  void _goBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(RouteNames.role);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final state = context.watch<PhoneCubit>().state;
    final apiError = _apiError(context, state);

    return BlocListener<PhoneCubit, PhoneState>(
      listener: _onState,
      child: TcSystemUiRegion(
        child: Scaffold(
          backgroundColor: colors.bgCanvas,
          body: Column(
            children: [
              SafeArea(
                  bottom: false,
                  child: TcAppBar(
                    title: LocaleKeys.phoneAppBarTitle.tr(),
                    onBack: () => _goBack(context),
                  )),
              Expanded(
                child: TcPinnedActions(
                  content: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      TcSpacing.s24 * scale,
                      TcSpacing.s16 * scale,
                      TcSpacing.s24 * scale,
                      TcSpacing.s24 * scale,
                    ),
                    child: TcContentWidth(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: TcSpacing.s16 * scale,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              LocaleKeys.phoneTitle.tr(),
                              style: text.titleLarge.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            LocaleKeys.phoneDescription.tr(),
                            style: text.bodyLarge.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          TcTextField(
                            label: LocaleKeys.phoneFieldLabel.tr(),
                            controller: _controller,
                            focusNode: _fieldFocus,
                            errorText: _fieldError(state),
                            textDirection: ui.TextDirection.ltr,
                            onSubmitted: (_) => _submit(context),
                            fieldMinHeight: _fieldMinHeight,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [
                              AutofillHints.telephoneNumber,
                            ],
                            onMicTap: _toggleVoice,
                            micSemanticLabel: _voice.isListening
                                ? LocaleKeys.requestPersonStopVoiceInput.tr()
                                : null,
                          ),
                          if (apiError != null)
                            Focus(
                              focusNode: _errorFocus,
                              child: Semantics(
                                liveRegion: true,
                                child: TcBanner(
                                  type: TcBannerType.error,
                                  title: LocaleKeys.authErrorTitle.tr(),
                                  message: apiError,
                                ),
                              ),
                            ),
                          Text(
                            LocaleKeys.phoneTermsNotice.tr(),
                            style: text.bodyMedium.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          TcButton(
                            label: LocaleKeys.phoneReadTerms.tr(),
                            variant: TcButtonVariant.tertiary,
                            minHeight: TcSizes.touchMin,
                            onPressed: () => Navigator.of(
                              context,
                            ).pushNamed(RouteNames.terms),
                          ),
                        ],
                      ),
                    ),
                  ),
                  actions: TcStickyActions(
                    child: TcContentWidth(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: TcSpacing.s12 * scale,
                        children: [
                          TcButton(
                            label: LocaleKeys.phoneSendCode.tr(),
                            loading: state.sending,
                            // Sends the code, then opens C06 · Verification code.
                            onPressed: () => _submit(context),
                          ),
                          TcButton(
                            label: LocaleKeys.phoneUseEmail.tr(),
                            variant: TcButtonVariant.tertiary,
                            // There is no sign-in by email: no screen in the
                            // design and nothing in the API.
                            onPressed: () => showNotAvailable(context),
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
