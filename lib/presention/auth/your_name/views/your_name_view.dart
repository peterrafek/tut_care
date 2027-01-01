import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../api/client/api_error.dart';
import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/speech/speech_service.dart';
import '../../../../core/speech/voice_typing.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../auth_error_text.dart';
import '../views_model/your_name_cubit.dart';

/// C07 · Your name (Figma node 377:52090).
class YourNameView extends StatelessWidget {
  const YourNameView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => getIt<YourNameCubit>(),
        child: const _YourNameBody(),
      );
}

class _YourNameBody extends StatefulWidget {
  const _YourNameBody();

  @override
  State<_YourNameBody> createState() => _YourNameBodyState();
}

class _YourNameBodyState extends State<_YourNameBody> {
  final _controller = TextEditingController();
  final _errorFocus = FocusNode();
  final _speech = getIt<SpeechService>();
  late final _voice = VoiceTyping(_speech, _controller)..addListener(_onVoice);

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
    _errorFocus.dispose();
    super.dispose();
  }

  void _save() {
    _voice.stop();
    context.read<YourNameCubit>().doIntent(
          intent: SaveNameIntent(_controller.text),
        );
  }

  void _skip() => context.read<YourNameCubit>().doIntent(
        intent: const SkipNameIntent(),
      );

  void _onState(BuildContext context, YourNameState state) {
    if (state.status == YourNameStatus.done) {
      _goHome(context);
    } else if (state.status == YourNameStatus.failed) {
      SemanticsService.sendAnnouncement(
        View.of(context),
        _errorText(context, state),
        Directionality.of(context),
      );
      _errorFocus.requestFocus();
    }
  }

  String _errorText(BuildContext context, YourNameState state) {
    final kind = state.error?.kind;
    return kind == ApiErrorKind.network || kind == ApiErrorKind.timeout
        ? authErrorText(context, state.error, AuthCall.requestCode)
        : LocaleKeys.authErrorNameNotSaved.tr();
  }

  /// Figma: the field box on this screen is 82px tall ("Filled" state).
  static const double _fieldMinHeight = 82;

  /// Back, when there is a screen to return to.
  void _goBack(BuildContext context) {
    // Signing in cleared the screens before this one: nothing to go back to.
    Navigator.of(context).maybePop();
  }

  /// Opens C10 · Client home and clears sign-up from the back stack.
  void _goHome(BuildContext context) {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(RouteNames.home, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tcColors;
    final text = context.tcText;
    final scale = context.tcScale;
    final state = context.watch<YourNameCubit>().state;
    final saving = state.status == YourNameStatus.saving;

    // The design pins the actions below the content. With the keyboard open
    // they scroll with it instead, so short screens keep the field in view.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final actions = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: TcSpacing.s12 * scale,
      children: [
        TcButton(
          label: LocaleKeys.yourNameGoToHome.tr(),
          loading: saving,
          onPressed: _save,
        ),
        TcButton(
          label: LocaleKeys.yourNameSkip.tr(),
          variant: TcButtonVariant.tertiary,
          onPressed: saving ? null : _skip,
        ),
      ],
    );

    return BlocListener<YourNameCubit, YourNameState>(
      listener: _onState,
      child: TcSystemUiRegion(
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
                        title: LocaleKeys.yourNameAppBarTitle.tr(),
                        onBack: () => _goBack(context),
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
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: TcSpacing.s16 * scale,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    LocaleKeys.yourNameTitle.tr(),
                                    style: text.titleLarge.copyWith(
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  LocaleKeys.yourNameDescription.tr(),
                                  style: text.bodyLarge.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                                TcTextField(
                                  controller: _controller,
                                  enabled: !saving,
                                  onSubmitted: (_) => _save(),
                                  label: LocaleKeys.yourNameFieldLabel.tr(),
                                  hint: LocaleKeys.yourNameFieldHint.tr(),
                                  fieldMinHeight: _fieldMinHeight,
                                  keyboardType: TextInputType.name,
                                  textInputAction: TextInputAction.done,
                                  textCapitalization: TextCapitalization.words,
                                  autofillHints: const [AutofillHints.name],
                                  onMicTap: _toggleVoice,
                                  micSemanticLabel: _voice.isListening
                                      ? LocaleKeys.requestPersonStopVoiceInput
                                          .tr()
                                      : null,
                                ),
                                if (state.status == YourNameStatus.failed)
                                  Focus(
                                    focusNode: _errorFocus,
                                    child: Semantics(
                                      liveRegion: true,
                                      child: TcBanner(
                                        type: TcBannerType.error,
                                        title: LocaleKeys.authErrorTitle.tr(),
                                        message: _errorText(context, state),
                                      ),
                                    ),
                                  ),
                                if (keyboardOpen) actions,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!keyboardOpen)
                TcStickyActions(child: TcContentWidth(child: actions)),
            ],
          ),
        ),
      ),
    );
  }
}
