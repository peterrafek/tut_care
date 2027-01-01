import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/availability/not_available.dart';
import '../../../../core/constans/app_icons.dart';
import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/speech/speech_service.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../views/back_to_profile.dart';
import '../../views/profile_section.dart';
import '../views_model/help_support_cubit.dart';
import '../views_model/help_support_intent.dart';
import '../views_model/help_support_state.dart';

/// Help & support (Profile → Help & support).
///
/// FAQ, Contact support, Complaints & suggestions and Report a safety
/// concern as one card of rows, then "Send a suggestion" (typed or
/// dictated) with Send pinned below. Send stays disabled until the message
/// has text. Nobody receives suggestions yet (there is no support API), so a
/// release build says that it isn't available and keeps the text; debug keeps
/// the suggestion on the device and returns to Profile. The rows' screens
/// aren't designed yet, and the rows say so.
class HelpSupportView extends StatelessWidget {
  const HelpSupportView({super.key});

  /// Lets a test check what a release build does.
  @visibleForTesting
  static bool simulateRelease = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HelpSupportCubit>(
      create: (_) => getIt<HelpSupportCubit>(),
      child: const _HelpSupportBody(),
    );
  }
}

class _HelpSupportBody extends StatefulWidget {
  const _HelpSupportBody();

  @override
  State<_HelpSupportBody> createState() => _HelpSupportBodyState();
}

class _HelpSupportBodyState extends State<_HelpSupportBody> {
  /// Figma: the title sits a little lower than the shared app bar puts it.
  static const double _titleDrop = 3;

  /// Figma: space between the app bar and the card, as on the other
  /// Profile settings screens.
  static const double _top = 16;

  /// Figma: space between the card and "Send a suggestion".
  static const double _fieldGap = 14;

  final _message = TextEditingController();

  HelpSupportCubit get _cubit => context.read<HelpSupportCubit>();

  @override
  void initState() {
    super.initState();
    _message.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  void _toggleSpeech() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    _cubit.doIntent(
      intent: ToggleSpeechIntent(
        currentText: _message.text,
        languageCode: context.locale.languageCode,
      ),
    );
  }

  void _send() {
    FocusScope.of(context).unfocus();
    if (kReleaseMode || HelpSupportView.simulateRelease) {
      return showNotAvailable(context);
    }
    _cubit.doIntent(intent: SendIntent(_message.text));
  }

  void _onEffect(BuildContext context, HelpSupportState state) {
    switch (state.effect) {
      case SuggestionTextEffect(:final text):
        _message.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      case SpeechFailedEffect(:final failure):
        _showSpeechFailure(context, failure);
      case SentEffect():
        _message.clear();
        backToProfile(context);
      case null:
        break;
    }
  }

  void _showSpeechFailure(BuildContext context, SpeechFailure failure) {
    // The same messages as voice input on Request a person.
    final text = switch (failure) {
      SpeechFailure.permissionDenied =>
        LocaleKeys.requestPersonMicPermissionDenied,
      SpeechFailure.unavailable => LocaleKeys.requestPersonSpeechUnavailable,
      SpeechFailure.languageUnavailable =>
        LocaleKeys.requestPersonSpeechLanguageUnavailable,
      SpeechFailure.noMatch => LocaleKeys.requestPersonSpeechNoMatch,
      SpeechFailure.error => LocaleKeys.requestPersonSpeechError,
    };
    final cubit = _cubit;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text.tr()),
          action: failure == SpeechFailure.permissionDenied
              ? SnackBarAction(
                  label: LocaleKeys.requestPersonSettings.tr(),
                  onPressed: () => cubit.doIntent(intent: OpenSettingsIntent()),
                )
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final scale = context.tcScale;

    TcListRow row(String title, String icon, {String? subtitle}) => TcListRow(
          title: title,
          subtitle: subtitle,
          leadingIcon: icon,
          onTap: () => showNotAvailable(context),
        );

    return BlocConsumer<HelpSupportCubit, HelpSupportState>(
      listenWhen: (a, b) => b.effect != null && a.effect != b.effect,
      listener: _onEffect,
      builder: (context, state) {
        return TcSystemUiRegion(
          child: Scaffold(
            backgroundColor: colors.bgCanvas,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: _titleDrop * scale),
                    child: TcAppBar(
                      title: LocaleKeys.helpSupportTitle.tr(),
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
                              gap: 0,
                              labelGap: 0,
                              rows: [
                                row(
                                  LocaleKeys.helpSupportFaq.tr(),
                                  AppIcons.help,
                                ),
                                row(
                                  LocaleKeys.helpSupportContact.tr(),
                                  AppIcons.message,
                                  subtitle: LocaleKeys
                                      .helpSupportContactSubtitle
                                      .tr(),
                                ),
                                row(
                                  LocaleKeys.helpSupportComplaints.tr(),
                                  AppIcons.info,
                                  subtitle: LocaleKeys
                                      .helpSupportComplaintsSubtitle
                                      .tr(),
                                ),
                                row(
                                  LocaleKeys.helpSupportSafety.tr(),
                                  AppIcons.shieldCheck,
                                  subtitle:
                                      LocaleKeys.helpSupportSafetySubtitle.tr(),
                                ),
                              ],
                            ),
                            SizedBox(height: _fieldGap * scale),
                            TcTextField(
                              label: LocaleKeys.helpSupportSuggestionLabel.tr(),
                              hint: LocaleKeys.helpSupportSuggestionHint.tr(),
                              controller: _message,
                              // Grows with a longer message.
                              maxLines: null,
                              keyboardType: TextInputType.multiline,
                              textCapitalization: TextCapitalization.sentences,
                              onMicTap: _toggleSpeech,
                              micSemanticLabel: state.isListening
                                  ? LocaleKeys.requestPersonStopVoiceInput.tr()
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  TcStickyActions(
                    child: TcContentWidth(
                      child: TcButton(
                        label: LocaleKeys.helpSupportSend.tr(),
                        onPressed: HelpSupportCubit.canSend(_message.text) &&
                                !state.sending
                            ? _send
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
