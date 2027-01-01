import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../api/client/api_result.dart';
import '../../../../api/user/user_repository.dart';
import '../../../../core/cache/profile_store.dart';
import '../../../../core/media/photo_picker.dart';
import '../../../../core/speech/speech_service.dart';
import 'edit_profile_intent.dart';
import 'edit_profile_state.dart';

/// State and actions of Edit profile: voice input for Name and Home area,
/// choosing a photo and saving.
///
/// The name is saved on the server (`PATCH /users/me`), and only then here.
/// The area and the photo stay on this device: the API has no place for them.
@injectable
class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit(this._speech, this._photos, this._store, this._users)
      : super(EditProfileState(photo: _store.photo));

  final SpeechService _speech;
  final PhotoPicker _photos;
  final ProfileStore _store;
  final UserRepository _users;

  /// Tells a running voice session from an older one whose late callbacks
  /// must be ignored.
  int _speechSession = 0;

  static bool canSave({required String name}) => name.trim().isNotEmpty;

  Future<void> doIntent({required EditProfileIntent intent}) async {
    switch (intent) {
      case ToggleSpeechIntent():
        await _toggleSpeech(intent);
      case PickPhotoIntent():
        final photo = await _photos.pick();
        if (photo != null && !isClosed) emit(state.copyWith(photo: photo));
      case SaveIntent():
        await _save(intent);
      case OpenSettingsIntent():
        await _speech.openAppSettings();
    }
  }

  Future<void> _save(SaveIntent intent) async {
    if (state.saving || !canSave(name: intent.name)) return;
    if (state.speechPhase != EditProfileSpeechPhase.idle) await _stopSpeech();
    emit(state.copyWith(saving: true));
    final name = intent.name.trim();
    if (name != _store.name) {
      final result = await _users.updateName(name);
      if (result case Failure(:final responseException)) {
        if (isClosed) return;
        // Never pretend it was saved.
        emit(
          state.copyWith(
            saving: false,
            effect: NotSavedEffect(responseException.error),
          ),
        );
        return;
      }
    }
    await _store.save(
      name: name,
      area: intent.area.trim(),
      photo: state.photo,
    );
    if (isClosed) return;
    emit(state.copyWith(saving: false, effect: const SavedEffect()));
  }

  // ── Voice input ─────────────────────────────────────────────

  Future<void> _toggleSpeech(ToggleSpeechIntent intent) async {
    if (state.speechPhase != EditProfileSpeechPhase.idle) {
      final sameField = state.speechField == intent.field;
      await _stopSpeech();
      if (sameField) return;
    }

    final session = ++_speechSession;
    var heardSomething = false;
    emit(
      state.copyWith(
        speechField: intent.field,
        speechPhase: EditProfileSpeechPhase.preparing,
      ),
    );

    final notReady = await _speech.prepare();
    if (session != _speechSession || isClosed) return;
    if (notReady != null) return _fail(notReady);

    emit(state.copyWith(speechPhase: EditProfileSpeechPhase.listening));
    final notStarted = await _speech.start(
      languageCode: intent.languageCode,
      onResult: (text, isFinal) {
        if (session != _speechSession || isClosed || text.isEmpty) return;
        heardSomething = true;
        final base = intent.currentText.trim();
        emit(
          state.copyWith(
            effect: FieldTextEffect(
              field: intent.field,
              text: base.isEmpty ? text : '$base $text',
            ),
          ),
        );
      },
      onError: (failure) {
        if (session != _speechSession || isClosed) return;
        // "No match" after silence is only an error when nothing was heard.
        if (failure == SpeechFailure.noMatch && heardSomething) {
          _end();
        } else {
          _fail(failure);
        }
      },
      onStopped: () {
        if (session != _speechSession || isClosed) return;
        _end();
      },
    );
    if (session != _speechSession || isClosed) return;
    if (notStarted != null) _fail(notStarted);
  }

  Future<void> _stopSpeech() async {
    // Keep the session: the final words can still arrive after stop().
    await _speech.stop();
    _end();
  }

  void _end() {
    if (state.speechPhase == EditProfileSpeechPhase.idle) return;
    emit(
      state.copyWith(
        speechPhase: EditProfileSpeechPhase.idle,
        clearSpeechField: true,
      ),
    );
  }

  void _fail(SpeechFailure failure) {
    emit(
      state.copyWith(
        speechPhase: EditProfileSpeechPhase.idle,
        clearSpeechField: true,
        effect: MessageEffect(switch (failure) {
          SpeechFailure.permissionDenied =>
            EditProfileMessage.micPermissionDenied,
          SpeechFailure.unavailable => EditProfileMessage.speechUnavailable,
          SpeechFailure.languageUnavailable =>
            EditProfileMessage.speechLanguageUnavailable,
          SpeechFailure.noMatch => EditProfileMessage.speechNoMatch,
          SpeechFailure.error => EditProfileMessage.speechError,
        }),
      ),
    );
  }

  @override
  Future<void> close() async {
    if (state.speechPhase != EditProfileSpeechPhase.idle) {
      await _speech.cancel();
    }
    return super.close();
  }
}
