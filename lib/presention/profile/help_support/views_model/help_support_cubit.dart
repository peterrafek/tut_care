import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/cache/suggestion_store.dart';
import '../../../../core/speech/speech_service.dart';
import 'help_support_intent.dart';
import 'help_support_state.dart';

/// State and actions of Help & support: voice input for the suggestion and
/// sending it (kept on the device until a support API exists).
@injectable
class HelpSupportCubit extends Cubit<HelpSupportState> {
  HelpSupportCubit(this._speech, this._store) : super(const HelpSupportState());

  final SpeechService _speech;
  final SuggestionStore _store;

  /// Tells a running voice session from an older one whose late callbacks
  /// must be ignored.
  int _speechSession = 0;

  /// Send is offered only when the message has text.
  static bool canSend(String text) => text.trim().isNotEmpty;

  Future<void> doIntent({required HelpSupportIntent intent}) async {
    switch (intent) {
      case ToggleSpeechIntent():
        await _toggleSpeech(intent);
      case SendIntent():
        await _send(intent.text);
      case OpenSettingsIntent():
        await _speech.openAppSettings();
    }
  }

  Future<void> _send(String text) async {
    if (state.sending || !canSend(text)) return;
    if (state.isListening) await _stopSpeech();
    emit(state.copyWith(sending: true));
    await _store.add(text);
    if (isClosed) return;
    emit(state.copyWith(sending: false, effect: const SentEffect()));
  }

  // ── Voice input ─────────────────────────────────────────────

  Future<void> _toggleSpeech(ToggleSpeechIntent intent) async {
    if (state.isListening) return _stopSpeech();

    final session = ++_speechSession;
    var heardSomething = false;
    emit(state.copyWith(speechPhase: HelpSupportSpeechPhase.preparing));

    final notReady = await _speech.prepare();
    if (session != _speechSession || isClosed) return;
    if (notReady != null) return _fail(notReady);

    emit(state.copyWith(speechPhase: HelpSupportSpeechPhase.listening));
    final notStarted = await _speech.start(
      languageCode: intent.languageCode,
      onResult: (text, isFinal) {
        if (session != _speechSession || isClosed || text.isEmpty) return;
        heardSomething = true;
        final base = intent.currentText.trim();
        emit(
          state.copyWith(
            effect: SuggestionTextEffect(base.isEmpty ? text : '$base $text'),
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
    if (!state.isListening) return;
    emit(state.copyWith(speechPhase: HelpSupportSpeechPhase.idle));
  }

  void _fail(SpeechFailure failure) {
    emit(
      state.copyWith(
        speechPhase: HelpSupportSpeechPhase.idle,
        effect: SpeechFailedEffect(failure),
      ),
    );
  }

  @override
  Future<void> close() async {
    if (state.isListening) await _speech.cancel();
    return super.close();
  }
}
