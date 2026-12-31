sealed class LiveAssistIntent {}

/// The screen opened: open the camera.
class StartLiveIntent extends LiveAssistIntent {}

/// The Pause / Resume button.
class TogglePauseIntent extends LiveAssistIntent {}

class ToggleTorchIntent extends LiveAssistIntent {}

/// The Ask button.
class AskIntent extends LiveAssistIntent {
  AskIntent({required this.languageCode});

  final String languageCode;
}

/// End, Back, or the phone's own back.
class EndLiveIntent extends LiveAssistIntent {}

/// The app left the screen, or came back to it.
class AppHiddenIntent extends LiveAssistIntent {}

class AppShownIntent extends LiveAssistIntent {}

/// "Try again" after the camera didn't open.
class RetryCameraIntent extends LiveAssistIntent {}

/// "Settings" on the camera permission message.
class OpenSettingsIntent extends LiveAssistIntent {}
