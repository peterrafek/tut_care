import 'package:flutter/widgets.dart';

import 'live_camera.dart';

/// Debug builds only: gives a camera without a torch, as on the emulator, a
/// pretend one. The flashlight button then shows and can be switched on and
/// off, but no light comes on. A real torch is used as it is.
///
/// `CameraModule` never creates this outside debug, so it isn't part of a
/// release build.
class PretendTorchCamera implements LiveCamera {
  PretendTorchCamera(this._camera);

  final LiveCamera _camera;
  bool _pretending = false;

  @override
  Future<bool> start() async {
    _pretending = !await _camera.start();
    return true;
  }

  @override
  Future<bool> setTorch({required bool on}) async {
    if (!_pretending) return _camera.setTorch(on: on);
    debugPrint('Pretend torch: ${on ? 'on' : 'off'}');
    return true;
  }

  @override
  Future<void> pause() => _camera.pause();

  @override
  Future<void> resume() => _camera.resume();

  @override
  Future<void> stop() => _camera.stop();

  @override
  Widget buildPreview() => _camera.buildPreview();
}
