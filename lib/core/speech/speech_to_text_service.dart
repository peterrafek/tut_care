import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'speech_service.dart';

/// [SpeechService] backed by the platform recognisers (Android
/// `SpeechRecognizer`, iOS `SFSpeechRecognizer`) through `speech_to_text`.
@LazySingleton(as: SpeechService)
class SpeechToTextService implements SpeechService {
  SpeechToTextService() : _speech = SpeechToText();

  final SpeechToText _speech;
  bool _initialized = false;
  _Session? _session;

  static const Duration _listenFor = Duration(seconds: 60);
  static const Duration _pauseFor = Duration(seconds: 4);

  @override
  Future<SpeechFailure?> prepare() async {
    if (!_initialized) {
      _initialized = await _speech.initialize(
        onError: _onError,
        onStatus: _onStatus,
      );
    }
    if (_initialized) return null;
    // initialize() fails when the permission is refused or when the device
    // has no recognition service.
    return await _speech.hasPermission
        ? SpeechFailure.unavailable
        : SpeechFailure.permissionDenied;
  }

  @override
  Future<SpeechFailure?> start({
    required String languageCode,
    required void Function(String text, bool isFinal) onResult,
    required void Function(SpeechFailure failure) onError,
    required void Function() onStopped,
  }) async {
    final localeId = await _localeFor(languageCode);
    if (localeId == null) return SpeechFailure.languageUnavailable;

    _session = _Session(onResult, onError, onStopped);
    try {
      await _speech.listen(
        onResult: (result) =>
            _session?.onResult(result.recognizedWords, result.finalResult),
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
          localeId: localeId,
          listenFor: _listenFor,
          pauseFor: _pauseFor,
        ),
      );
    } catch (_) {
      _session = null;
      return SpeechFailure.error;
    }
    return null;
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() async {
    _session = null;
    await _speech.cancel();
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  /// The recogniser's id for [languageCode], e.g. `ar_EG` for `ar`.
  Future<String?> _localeFor(String languageCode) async {
    final locales = await _speech.locales();
    for (final locale in locales) {
      final id = locale.localeId.toLowerCase().replaceAll('-', '_');
      if (id == languageCode || id.startsWith('${languageCode}_')) {
        return locale.localeId;
      }
    }
    return null;
  }

  void _onStatus(String status) {
    if (status == SpeechToText.doneStatus ||
        status == SpeechToText.notListeningStatus) {
      _session?.onStopped();
    }
  }

  void _onError(SpeechRecognitionError error) {
    final failure = switch (error.errorMsg) {
      'error_permission' => SpeechFailure.permissionDenied,
      'error_no_match' || 'error_speech_timeout' => SpeechFailure.noMatch,
      'error_language_not_supported' ||
      'error_language_unavailable' => SpeechFailure.languageUnavailable,
      'error_speech_recognizer_disabled' => SpeechFailure.unavailable,
      _ => SpeechFailure.error,
    };
    _session?.onError(failure);
  }
}

class _Session {
  _Session(this.onResult, this.onError, this.onStopped);

  final void Function(String text, bool isFinal) onResult;
  final void Function(SpeechFailure failure) onError;
  final void Function() onStopped;
}
