import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../api/client/api_error.dart';
import '../../../../core/cache/profile_store.dart';
import '../../../../core/di/di.dart';
import '../../../../core/l10n/locale_keys.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../auth/auth_error_text.dart';
import '../../views/profile_avatar.dart';
import '../views_model/edit_profile_cubit.dart';
import '../views_model/edit_profile_intent.dart';
import '../views_model/edit_profile_state.dart';
import '../../views/back_to_profile.dart';

/// Edit profile (opened from Profile).
///
/// The photo with "Change photo", then Name, Mobile number and Home area
/// (Name and Home area take voice input), and Save changes pinned below.
/// Saving sends the name to the server, keeps the profile on the device and
/// returns to Profile; Save stays disabled until Name has text. The number is
/// the one used to sign in and can't be changed: the API has no way to.
class EditProfileView extends StatelessWidget {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EditProfileCubit>(
      create: (_) => getIt<EditProfileCubit>(),
      child: const _EditProfileBody(),
    );
  }
}

class _EditProfileBody extends StatefulWidget {
  const _EditProfileBody();

  @override
  State<_EditProfileBody> createState() => _EditProfileBodyState();
}

class _EditProfileBodyState extends State<_EditProfileBody> {
  /// Figma: the title sits a little lower than the shared app bar puts it.
  static const double _titleDrop = 3;

  /// Figma: space between the app bar and the photo (19 below the app
  /// bar's usual place).
  static const double _top = 16;

  /// Figma: photo → "Change photo" (a 48-high tap area) → first label.
  static const double _photoGap = 13;
  static const double _linkGap = 17;

  /// Figma: space between a field and the next label.
  static const double _fieldGap = 14;

  /// Figma: the fields are 82 high.
  static const double _fieldHeight = 82;

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _area = TextEditingController();
  final _nameKey = GlobalKey();
  bool _filled = false;

  /// Why the name wasn't saved.
  String? _nameError;

  EditProfileCubit get _cubit => context.read<EditProfileCubit>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    final store = getIt<ProfileStore>();
    _name.text = store.name ?? '';
    _phone.text = store.phone ?? '';
    _area.text = store.area ?? '';
    _name.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _area.dispose();
    super.dispose();
  }

  bool get _canSave => EditProfileCubit.canSave(name: _name.text);

  TextEditingController _controller(EditProfileField field) =>
      field == EditProfileField.name ? _name : _area;

  void _toggleSpeech(EditProfileField field) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    _cubit.doIntent(
      intent: ToggleSpeechIntent(
        field: field,
        currentText: _controller(field).text,
        languageCode: context.locale.languageCode,
      ),
    );
  }

  void _save() {
    FocusScope.of(context).unfocus();
    setState(() => _nameError = null);
    _cubit.doIntent(
      intent: SaveIntent(name: _name.text, area: _area.text),
    );
  }

  void _onEffect(BuildContext context, EditProfileState state) {
    switch (state.effect) {
      case FieldTextEffect(:final field, :final text):
        _controller(field).value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      case MessageEffect(:final message):
        _showMessage(context, message);
      case NotSavedEffect(:final error):
        _showNotSaved(context, error);
      case SavedEffect():
        Navigator.of(context).maybePop(true);
      case null:
        break;
    }
  }

  /// Under the name, with the same messages as when signing up.
  void _showNotSaved(BuildContext context, ApiError? error) {
    final offline = error?.kind == ApiErrorKind.network ||
        error?.kind == ApiErrorKind.timeout;
    setState(
      () => _nameError = offline
          ? authErrorText(context, error, AuthCall.requestCode)
          : LocaleKeys.authErrorNameNotSaved.tr(),
    );
    final field = _nameKey.currentContext;
    if (field != null) Scrollable.ensureVisible(field, alignment: .5);
  }

  void _showMessage(BuildContext context, EditProfileMessage message) {
    // The same messages as voice input on Request a person.
    final text = switch (message) {
      EditProfileMessage.micPermissionDenied =>
        LocaleKeys.requestPersonMicPermissionDenied,
      EditProfileMessage.speechUnavailable =>
        LocaleKeys.requestPersonSpeechUnavailable,
      EditProfileMessage.speechLanguageUnavailable =>
        LocaleKeys.requestPersonSpeechLanguageUnavailable,
      EditProfileMessage.speechNoMatch => LocaleKeys.requestPersonSpeechNoMatch,
      EditProfileMessage.speechError => LocaleKeys.requestPersonSpeechError,
    };
    final cubit = _cubit;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text.tr()),
          action: message == EditProfileMessage.micPermissionDenied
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
    final stopLabel = LocaleKeys.requestPersonStopVoiceInput.tr();

    return BlocConsumer<EditProfileCubit, EditProfileState>(
      listenWhen: (a, b) => b.effect != null && a.effect != b.effect,
      listener: _onEffect,
      builder: (context, state) {
        final name = _name.text.trim();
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
                      title: LocaleKeys.editProfileTitle.tr(),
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
                            Center(
                              child: ProfileAvatar(
                                initials:
                                    name.isEmpty ? '' : profileInitials(name),
                                photo: state.photo,
                              ),
                            ),
                            SizedBox(height: _photoGap * scale),
                            Center(
                              child: _ChangePhotoLink(
                                onTap: () =>
                                    _cubit.doIntent(intent: PickPhotoIntent()),
                              ),
                            ),
                            SizedBox(height: _linkGap * scale),
                            TcTextField(
                              key: _nameKey,
                              label: LocaleKeys.editProfileName.tr(),
                              errorText: _nameError,
                              controller: _name,
                              hint: LocaleKeys.yourNameFieldHint.tr(),
                              fieldMinHeight: _fieldHeight,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.name],
                              onMicTap: () =>
                                  _toggleSpeech(EditProfileField.name),
                              micSemanticLabel:
                                  state.isListening(EditProfileField.name)
                                      ? stopLabel
                                      : null,
                            ),
                            SizedBox(height: _fieldGap * scale),
                            TcTextField(
                              label: LocaleKeys.editProfileMobile.tr(),
                              controller: _phone,
                              enabled: false,
                              fieldMinHeight: _fieldHeight,
                              // The number reads left to right in Arabic too,
                              // at the field's start (the right).
                              textDirection: ui.TextDirection.ltr,
                              textAlign: context.isRtl
                                  ? TextAlign.right
                                  : TextAlign.left,
                            ),
                            SizedBox(height: _fieldGap * scale),
                            TcTextField(
                              label: LocaleKeys.editProfileHomeArea.tr(),
                              controller: _area,
                              fieldMinHeight: _fieldHeight,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [
                                AutofillHints.addressCityAndState,
                              ],
                              onMicTap: () =>
                                  _toggleSpeech(EditProfileField.area),
                              micSemanticLabel:
                                  state.isListening(EditProfileField.area)
                                      ? stopLabel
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
                        label: LocaleKeys.editProfileSave.tr(),
                        loading: state.saving,
                        onPressed: _canSave ? _save : null,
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

/// "Change photo": brand-coloured Label/Large with a 48-high tap area.
class _ChangePhotoLink extends StatelessWidget {
  const _ChangePhotoLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tcColors;
    final scale = context.tcScale;
    final label = LocaleKeys.editProfileChangePhoto.tr();

    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: TcRadius.mdAll,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: TcSizes.touchMin * scale,
                minWidth: TcSizes.touchMin * scale,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: TcSpacing.s8 * scale),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: context.tcText.labelLarge.copyWith(
                      color: c.textBrand,
                    ),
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
