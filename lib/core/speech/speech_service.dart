/// Why speech recognition could not start or stopped.
enum SpeechFailure {
  /// The microphone / speech permission was refused.
  permissionDenied,

  /// Recognition isn't available on this device (no recognition service).
  unavailable,

  /// The device has no recognition for the requested language.
  languageUnavailable,

  /// Nothing was recognised (silence, or speech that couldn't be matched).
  noMatch,

  /// Any other recognition error (network, audio, service busy…).
  error,
}

/// Speech-to-text, behind an interface so screens can be tested without a
/// microphone. The real implementation is `SpeechToTextService`.
abstract interface class SpeechService {
  /// Prepares recognition, asking for the microphone permission the first
  /// time. Returns null when ready, otherwise the reason it isn't.
  Future<SpeechFailure?> prepare();

  /// Starts listening in [languageCode] (`en` / `ar`). Recognised words
  /// arrive through [onResult] — interim results first, then a final one.
  /// Returns null when listening started, otherwise the reason it didn't.
  ///
  /// [onStopped] is called when listening ends by itself (silence, timeout).
  /// [onError] is called when it fails after it started.
  Future<SpeechFailure?> start({
    required String languageCode,
    required void Function(String text, bool isFinal) onResult,
    required void Function(SpeechFailure failure) onError,
    required void Function() onStopped,
  });

  /// Stops listening and delivers the final result.
  Future<void> stop();

  /// Stops listening and discards the result.
  Future<void> cancel();

  /// Opens the app's system settings, where the permission can be granted.
  Future<void> openAppSettings();
}
