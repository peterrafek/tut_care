import 'edit_profile_state.dart';

sealed class EditProfileIntent {}

/// The mic on Name or Home area: start listening, or stop when it already
/// listens.
class ToggleSpeechIntent extends EditProfileIntent {
  ToggleSpeechIntent({
    required this.field,
    required this.currentText,
    required this.languageCode,
  });

  final EditProfileField field;

  /// What the field holds now; the recognised words are added after it.
  final String currentText;

  /// `en` or `ar`: the app language, which is the recognition language.
  final String languageCode;
}

/// "Change photo".
class PickPhotoIntent extends EditProfileIntent {}

/// "Save changes".
class SaveIntent extends EditProfileIntent {
  SaveIntent({required this.name, required this.phone, required this.area});

  final String name;
  final String phone;
  final String area;
}

/// The Settings action on the microphone-permission message.
class OpenSettingsIntent extends EditProfileIntent {}
