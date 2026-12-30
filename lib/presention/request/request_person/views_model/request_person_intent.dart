import 'request_person_state.dart';

sealed class RequestPersonIntent {}

/// (+) on the offer: +1 EGP.
class IncreasePriceIntent extends RequestPersonIntent {}

/// (−) on the offer: −1 EGP, never below 0.
class DecreasePriceIntent extends RequestPersonIntent {}

/// Start voice input for [target]; or stop it when it is already running.
class ToggleSpeechIntent extends RequestPersonIntent {
  ToggleSpeechIntent({
    required this.target,
    required this.currentText,
    required this.languageCode,
  });

  final SpeechTarget target;

  /// What the field holds now; the recognised words are added after it.
  final String currentText;

  /// `en` or `ar`: the app language, which is the recognition language.
  final String languageCode;
}

/// "Use my current location".
class UseCurrentLocationIntent extends RequestPersonIntent {
  UseCurrentLocationIntent({required this.languageCode});

  final String languageCode;
}

/// "Send request": continues to C08 the first time, to C23 afterwards.
class SendRequestIntent extends RequestPersonIntent {}

enum SettingsKind { app, location }

/// Open the system settings where a refused permission or a switched-off
/// service can be fixed.
class OpenSettingsIntent extends RequestPersonIntent {
  OpenSettingsIntent(this.kind);

  final SettingsKind kind;
}
