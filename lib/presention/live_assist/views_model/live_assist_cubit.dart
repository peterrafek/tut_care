import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/camera/live_camera.dart';
import '../../../core/device/screen_awake.dart';
import '../../../core/live_assist/live_assistant.dart';
import '../../../core/permissions/permission_status_service.dart';
import 'live_assist_intent.dart';
import 'live_assist_state.dart';

/// One Live Assist session: the camera, its torch, asking, and the phone's
/// screen staying on meanwhile.
@injectable
class LiveAssistCubit extends Cubit<LiveAssistState> {
  LiveAssistCubit(
    this._camera,
    this._assistant,
    this._permissions,
    this._screen,
  ) : super(const LiveAssistState());

  final LiveCamera _camera;
  final LiveAssistant _assistant;
  final PermissionStatusService _permissions;
  final ScreenAwake _screen;

  /// For the screen to show the picture.
  LiveCamera get camera => _camera;

  bool _started = false;
  bool _hidden = false;
  bool _cameraOn = false;
  bool _screenKeptOn = false;

  /// The run of [_syncCamera] in progress, if any.
  Future<void>? _syncing;

  Future<void> doIntent({required LiveAssistIntent intent}) async {
    switch (intent) {
      case StartLiveIntent():
        _started = true;
        await _syncCamera();
      case TogglePauseIntent():
        await _togglePause();
      case ToggleTorchIntent():
        await _toggleTorch();
      case AskIntent():
        await _ask(intent.languageCode);
      case EndLiveIntent():
        if (state.status == LiveStatus.ended) return;
        _emit(_closed.copyWith(status: LiveStatus.ended));
        await _syncCamera();
      case AppHiddenIntent():
        _hidden = true;
        _emit(_closed);
        await _syncCamera();
      case AppShownIntent():
        await _onShown();
      case RetryCameraIntent():
        if (state.error != LiveError.cameraUnavailable) return;
        _emit(state.copyWith(status: LiveStatus.starting));
        await _syncCamera();
      case OpenSettingsIntent():
        await _permissions.openSettings();
    }
  }

  LiveAssistState get _closed =>
      state.copyWith(cameraOpen: false, torchOn: false);

  bool get _wantsCamera =>
      _started &&
      !_hidden &&
      !isClosed &&
      state.status != LiveStatus.ended &&
      state.status != LiveStatus.error;

  /// Opens or closes the camera until it is as it should be. Opening takes a
  /// while, and what is wanted can change meanwhile (the app goes to the
  /// background, the person leaves), so it looks again after each step.
  Future<void> _syncCamera() {
    if (_syncing case final running?) return running;
    if (_cameraOn == _wantsCamera) return Future.value();
    return _syncing = _runSync();
  }

  Future<void> _runSync() async {
    try {
      await _openOrClose();
    } finally {
      _syncing = null;
    }
  }

  Future<void> _openOrClose() async {
    while (_cameraOn != _wantsCamera) {
      if (_cameraOn) {
        _cameraOn = false;
        await _camera.stop();
        continue;
      }
      // Opening the camera would ask for the permission, and that belongs to
      // the screens before this one (openLiveAssist).
      final allowed = await _permissions.status(AppPermission.camera) ==
          AppPermissionState.allowed;
      if (!_wantsCamera) continue;
      if (!allowed) {
        _fail(LiveError.cameraDenied);
        continue;
      }
      try {
        final hasTorch = await _camera.start();
        _cameraOn = true;
        if (!_wantsCamera) continue;
        final paused = state.status == LiveStatus.paused;
        _emit(
          state.copyWith(
            status: paused ? LiveStatus.paused : LiveStatus.live,
            cameraOpen: true,
            hasTorch: hasTorch,
          ),
        );
        if (paused) await _freeze();
      } on CameraPermissionDenied {
        _fail(LiveError.cameraDenied);
      } on CameraUnavailable {
        _fail(LiveError.cameraUnavailable);
      }
    }
  }

  void _fail(LiveError error) {
    // Leaving while the camera was opening isn't an error any more.
    if (state.status != LiveStatus.ended) _emit(state.failed(error));
  }

  Future<void> _onShown() async {
    // The permission dialog also takes the app away for a moment, but without
    // hiding it.
    if (!_hidden) return;
    _hidden = false;
    if (state.status == LiveStatus.error) {
      // Back from Settings: don't ask again unless it was allowed there.
      if (state.error == LiveError.cameraDenied &&
          await _permissions.status(AppPermission.camera) !=
              AppPermissionState.allowed) {
        return;
      }
      if (_hidden || state.status != LiveStatus.error) return;
      _emit(state.copyWith(status: LiveStatus.starting));
    }
    await _syncCamera();
  }

  Future<void> _togglePause() async {
    if (!state.isRunning || !state.cameraOpen) return;
    if (state.status == LiveStatus.live) {
      _emit(state.copyWith(status: LiveStatus.paused));
      await _freeze();
    } else {
      _emit(state.copyWith(status: LiveStatus.live));
      await _camera.resume();
    }
  }

  Future<void> _freeze() async {
    await _camera.pause();
    // Resumed before the picture had frozen.
    if (state.status == LiveStatus.live) await _camera.resume();
  }

  Future<void> _toggleTorch() async {
    if (!state.cameraOpen || !state.hasTorch) return;
    final on = !state.torchOn;
    final done = await _camera.setTorch(on: on);
    // The camera may have closed meanwhile, and the torch with it.
    if (done && state.cameraOpen) _emit(state.copyWith(torchOn: on));
  }

  Future<void> _ask(String languageCode) async {
    if (!_assistant.isAvailable) {
      _emit(state.copyWith(askRefusals: state.askRefusals + 1));
      return;
    }
    if (state.status == LiveStatus.live) {
      await _assistant.ask(languageCode: languageCode);
    }
  }

  void _emit(LiveAssistState next) {
    if (isClosed) return;
    emit(next);
    _keepScreenOn(next.status == LiveStatus.live && next.cameraOpen);
  }

  /// Only while the session is live: paused, ended or in the background, the
  /// phone turns its screen off as usual.
  void _keepScreenOn(bool on) {
    if (on == _screenKeptOn) return;
    _screenKeptOn = on;
    unawaited(_screen.keepOn(on: on));
  }

  @override
  Future<void> close() async {
    _keepScreenOn(false);
    await super.close();
    await _syncCamera();
  }
}
