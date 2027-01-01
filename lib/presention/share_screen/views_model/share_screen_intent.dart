sealed class ShareScreenIntent {}

/// The screen opened.
class StartShareIntent extends ShareScreenIntent {}

/// The Pause / Resume button.
class TogglePauseShareIntent extends ShareScreenIntent {}

class ToggleShareTorchIntent extends ShareScreenIntent {}

/// The Ask button.
class AskAboutScreenIntent extends ShareScreenIntent {
  AskAboutScreenIntent({required this.languageCode});

  final String languageCode;
}

/// End, Back, or the phone's own back.
class EndShareIntent extends ShareScreenIntent {}

/// The app left the screen, or came back to it.
class ShareHiddenIntent extends ShareScreenIntent {}

class ShareShownIntent extends ShareScreenIntent {}
