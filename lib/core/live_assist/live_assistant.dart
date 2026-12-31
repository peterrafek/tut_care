import 'package:injectable/injectable.dart';

/// Answers questions about what the camera sees, behind an interface so the
/// AI can be connected later without changing the screen.
abstract interface class LiveAssistant {
  /// Whether questions can be asked. While false the microphone must stay
  /// closed.
  bool get isAvailable;

  /// Listens to a question in [languageCode] (`en` / `ar`) and answers it.
  /// This is where the microphone permission is asked for, never earlier.
  Future<void> ask({required String languageCode});
}

/// Until the AI is connected: nothing can be asked.
@LazySingleton(as: LiveAssistant)
class UnavailableLiveAssistant implements LiveAssistant {
  const UnavailableLiveAssistant();

  @override
  bool get isAvailable => false;

  @override
  Future<void> ask({required String languageCode}) =>
      throw UnsupportedError('No AI is connected.');
}
