import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/cache/request_flow_store.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/speech/speech_service.dart';
import 'request_person_intent.dart';
import 'request_person_state.dart';

/// State and actions of C20 · Request a person: the offer, voice input for
/// the two text fields, the current location and where "Send request" goes.
@injectable
class RequestPersonCubit extends Cubit<RequestPersonState> {
  RequestPersonCubit(this._speech, this._location, this._flow)
      : super(const RequestPersonState());

  final SpeechService _speech;
  final LocationService _location;
  final RequestFlowStore _flow;

  /// Tells a running voice session from an older one whose late callbacks
  /// must be ignored.
  int _speechSession = 0;

  Future<void> doIntent({required RequestPersonIntent intent}) async {
    switch (intent) {
      case IncreasePriceIntent():
        emit(state.copyWith(price: state.price + 1));
      case DecreasePriceIntent():
        emit(state.copyWith(price: math.max(0, state.price - 1)));
      case ToggleSpeechIntent():
        await _toggleSpeech(intent);
      case UseCurrentLocationIntent():
        await _useCurrentLocation(intent);
      case SendRequestIntent():
        await _sendRequest();
      case OpenSettingsIntent():
        await switch (intent.kind) {
          SettingsKind.app => _location.openAppSettings(),
          SettingsKind.location => _location.openLocationSettings(),
        };
    }
  }

  // ── Voice input ─────────────────────────────────────────────

  Future<void> _toggleSpeech(ToggleSpeechIntent intent) async {
    if (state.speechPhase != SpeechPhase.idle) {
      final sameField = state.speechTarget == intent.target;
      await _stopSpeech();
      if (sameField) return;
    }

    final session = ++_speechSession;
    var heardSomething = false;
    emit(
      state.copyWith(
        speechTarget: intent.target,
        speechPhase: SpeechPhase.preparing,
      ),
    );

    final notReady = await _speech.prepare();
    if (session != _speechSession) return;
    if (notReady != null) return _failSpeech(notReady);

    emit(state.copyWith(speechPhase: SpeechPhase.listening));
    final notStarted = await _speech.start(
      languageCode: intent.languageCode,
      onResult: (text, isFinal) {
        if (session != _speechSession || text.isEmpty) return;
        heardSomething = true;
        emit(
          state.copyWith(
            effect: SpeechTextEffect(
              target: intent.target,
              text: _append(intent.currentText, text),
            ),
          ),
        );
      },
      onError: (failure) {
        if (session != _speechSession) return;
        // The recogniser reports "no match" after silence; that is only an
        // error when nothing was heard at all.
        if (failure == SpeechFailure.noMatch && heardSomething) {
          _endSpeech();
        } else {
          _failSpeech(failure);
        }
      },
      onStopped: () {
        if (session != _speechSession) return;
        _endSpeech();
      },
    );
    if (session != _speechSession) return;
    if (notStarted != null) _failSpeech(notStarted);
  }

  Future<void> _stopSpeech() async {
    // Keep the session: the final words can still arrive after stop().
    await _speech.stop();
    _endSpeech();
  }

  void _endSpeech() {
    if (state.speechPhase == SpeechPhase.idle) return;
    emit(
      state.copyWith(speechPhase: SpeechPhase.idle, clearSpeechTarget: true),
    );
  }

  void _failSpeech(SpeechFailure failure) {
    emit(
      state.copyWith(
        speechPhase: SpeechPhase.idle,
        clearSpeechTarget: true,
        effect: MessageEffect(switch (failure) {
          SpeechFailure.permissionDenied =>
            RequestPersonMessage.micPermissionDenied,
          SpeechFailure.unavailable => RequestPersonMessage.speechUnavailable,
          SpeechFailure.languageUnavailable =>
            RequestPersonMessage.speechLanguageUnavailable,
          SpeechFailure.noMatch => RequestPersonMessage.speechNoMatch,
          SpeechFailure.error => RequestPersonMessage.speechError,
        }),
      ),
    );
  }

  static String _append(String current, String recognised) {
    final base = current.trim();
    return base.isEmpty ? recognised : '$base $recognised';
  }

  // ── Current location ────────────────────────────────────────

  Future<void> _useCurrentLocation(UseCurrentLocationIntent intent) async {
    if (state.locating) return;
    emit(state.copyWith(locating: true));

    final result = await _location.currentLocation(
      languageCode: intent.languageCode,
    );
    if (isClosed) return;
    switch (result) {
      case LocationSuccess(:final location):
        emit(
          state.copyWith(
            locating: false,
            area: location.area,
            effect: AddressFoundEffect(
              address: location.address,
              latitude: location.latitude,
              longitude: location.longitude,
            ),
          ),
        );
      case LocationFailed(:final failure):
        emit(
          state.copyWith(
            locating: false,
            effect: MessageEffect(switch (failure) {
              LocationFailure.serviceDisabled =>
                RequestPersonMessage.locationServiceDisabled,
              LocationFailure.permissionDenied =>
                RequestPersonMessage.locationPermissionDenied,
              LocationFailure.permissionDeniedForever =>
                RequestPersonMessage.locationPermissionDeniedForever,
              LocationFailure.addressNotFound =>
                RequestPersonMessage.locationAddressNotFound,
              LocationFailure.error => RequestPersonMessage.locationError,
            }),
          ),
        );
    }
  }

  // ── Send ────────────────────────────────────────────────────

  Future<void> _sendRequest() async {
    if (state.speechPhase != SpeechPhase.idle) await _stopSpeech();
    final first = _flow.isFirstRequest;
    // Saved before leaving, so it survives the app being closed on C08.
    if (first) await _flow.markRequestSent();
    if (isClosed) return;
    emit(
      state.copyWith(
        effect: OpenRouteEffect(
          first ? RouteNames.locationPermission : RouteNames.yourRequest,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _speechSession++;
    _speech.cancel();
    return super.close();
  }
}
