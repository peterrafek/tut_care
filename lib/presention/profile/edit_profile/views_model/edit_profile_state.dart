import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../api/client/api_error.dart';

/// The two fields that can be filled by voice.
enum EditProfileField { name, area }

/// Where voice input is: not running, getting ready or listening.
enum EditProfileSpeechPhase { idle, preparing, listening }

/// What the screen tells the person when voice input fails. The texts are
/// the ones Request a person already uses.
enum EditProfileMessage {
  micPermissionDenied,
  speechUnavailable,
  speechLanguageUnavailable,
  speechNoMatch,
  speechError,
}

/// One-off results the view reacts to. Each is a new object, so the view can
/// tell a new one from an old one still in the state.
sealed class EditProfileEffect {
  const EditProfileEffect();
}

/// Recognised speech for [field]: its text before listening plus what has
/// been heard so far.
final class FieldTextEffect extends EditProfileEffect {
  const FieldTextEffect({required this.field, required this.text});

  final EditProfileField field;
  final String text;
}

final class MessageEffect extends EditProfileEffect {
  const MessageEffect(this.message);

  final EditProfileMessage message;
}

/// The server didn't save the name, so nothing was saved.
final class NotSavedEffect extends EditProfileEffect {
  const NotSavedEffect(this.error);

  final ApiError? error;
}

/// The profile was saved; go back.
final class SavedEffect extends EditProfileEffect {
  const SavedEffect();
}

class EditProfileState extends Equatable {
  const EditProfileState({
    this.photo,
    this.speechField,
    this.speechPhase = EditProfileSpeechPhase.idle,
    this.saving = false,
    this.effect,
  });

  /// The photo shown in the circle: the saved one, or a newly chosen one
  /// that is stored on Save.
  final Uint8List? photo;

  /// The field voice input is for; null while idle.
  final EditProfileField? speechField;
  final EditProfileSpeechPhase speechPhase;
  final bool saving;
  final EditProfileEffect? effect;

  bool isListening(EditProfileField field) =>
      speechField == field && speechPhase != EditProfileSpeechPhase.idle;

  EditProfileState copyWith({
    Uint8List? photo,
    EditProfileField? speechField,
    bool clearSpeechField = false,
    EditProfileSpeechPhase? speechPhase,
    bool? saving,
    EditProfileEffect? effect,
  }) {
    return EditProfileState(
      photo: photo ?? this.photo,
      speechField: clearSpeechField ? null : (speechField ?? this.speechField),
      speechPhase: speechPhase ?? this.speechPhase,
      saving: saving ?? this.saving,
      // An effect is delivered once.
      effect: effect,
    );
  }

  @override
  List<Object?> get props => [photo, speechField, speechPhase, saving, effect];
}
