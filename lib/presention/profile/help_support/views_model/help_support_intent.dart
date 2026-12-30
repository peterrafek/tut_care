sealed class HelpSupportIntent {}

/// The mic on the suggestion field: start listening, or stop when it
/// already listens.
class ToggleSpeechIntent extends HelpSupportIntent {
  ToggleSpeechIntent({required this.currentText, required this.languageCode});

  /// What the field holds now; the recognised words are added after it.
  final String currentText;

  /// The app language, which is the recognition language.
  final String languageCode;
}

/// "Send".
class SendIntent extends HelpSupportIntent {
  SendIntent(this.text);

  final String text;
}

/// The Settings action on the microphone-permission message.
class OpenSettingsIntent extends HelpSupportIntent {}
