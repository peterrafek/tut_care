import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../l10n/locale_keys.dart';
import 'speech_service.dart';

/// Voice input for one text field: what is heard is added to what the field
/// already says. Listeners are told when [isListening] changes.
class VoiceTyping extends ChangeNotifier {
  VoiceTyping(this._speech, this._field, {this.clean});

  final SpeechService _speech;
  final TextEditingController _field;

  /// Keeps only what belongs in the field, e.g. the digits of a number.
  final String Function(String heard)? clean;

  bool _listening = false;
  bool get isListening => _listening;

  /// Tells a running session from an older one whose late callbacks must be
  /// ignored.
  int _session = 0;
  bool _disposed = false;

  /// Starts listening in [languageCode], or stops when it is running. Calls
  /// [onFailure] when nothing can be or was heard.
  Future<void> toggle({
    required String languageCode,
    required void Function(SpeechFailure failure) onFailure,
  }) async {
    if (_listening) return stop();

    final session = ++_session;
    final before = _field.text.trim();
    var heardSomething = false;
    var heardOnlyOther = false;
    bool current() => session == _session && !_disposed;
    void fail(SpeechFailure failure) {
      _set(false);
      onFailure(failure);
    }

    _set(true);
    final notReady = await _speech.prepare();
    // Stopped, or the screen closed, while the phone asked for permission.
    if (!current() || !_listening) return;
    if (notReady != null) return fail(notReady);

    final notStarted = await _speech.start(
      languageCode: languageCode,
      onResult: (text, _) {
        if (!current()) return;
        final heard = (clean?.call(text) ?? text).trim();
        if (heard.isEmpty) {
          heardOnlyOther = text.isNotEmpty;
          return;
        }
        heardSomething = true;
        final all = before.isEmpty ? heard : '$before $heard';
        _field.value = TextEditingValue(
          text: all,
          selection: TextSelection.collapsed(offset: all.length),
        );
      },
      onError: (failure) {
        if (!current()) return;
        // "No match" after silence is only an error when nothing was heard.
        if (failure == SpeechFailure.noMatch && heardSomething) {
          _set(false);
        } else {
          fail(failure);
        }
      },
      onStopped: () {
        if (!current()) return;
        // Words where only digits belong: say that nothing was understood.
        if (_listening && heardOnlyOther && !heardSomething) {
          fail(SpeechFailure.noMatch);
        } else {
          _set(false);
        }
      },
    );
    if (current() && notStarted != null) fail(notStarted);
  }

  /// The final words can still arrive after this.
  Future<void> stop() async {
    if (!_listening) return;
    _set(false);
    await _speech.stop();
  }

  void _set(bool listening) {
    if (_disposed || _listening == listening) return;
    _listening = listening;
    notifyListeners();
  }

  @override
  void dispose() {
    if (_listening) _speech.cancel();
    _disposed = true;
    super.dispose();
  }
}

/// Says why voice input didn't work, with a way to Settings when the
/// microphone is refused. The same messages as on Request a person.
void showSpeechFailure(
  BuildContext context,
  SpeechFailure failure,
  SpeechService speech,
) {
  final text = switch (failure) {
    SpeechFailure.permissionDenied =>
      LocaleKeys.requestPersonMicPermissionDenied,
    SpeechFailure.unavailable => LocaleKeys.requestPersonSpeechUnavailable,
    SpeechFailure.languageUnavailable =>
      LocaleKeys.requestPersonSpeechLanguageUnavailable,
    SpeechFailure.noMatch => LocaleKeys.requestPersonSpeechNoMatch,
    SpeechFailure.error => LocaleKeys.requestPersonSpeechError,
  };
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text.tr()),
        action: failure == SpeechFailure.permissionDenied
            ? SnackBarAction(
                label: LocaleKeys.requestPersonSettings.tr(),
                onPressed: speech.openAppSettings,
              )
            : null,
      ),
    );
}
