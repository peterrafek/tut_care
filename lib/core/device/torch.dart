import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

/// The phone's flashlight on its own, for screens that don't open the camera.
/// Needs no permission. With the camera open, use `LiveCamera.setTorch`.
abstract interface class Torch {
  Future<bool> isAvailable();

  /// Returns whether the torch is now as asked.
  Future<bool> set({required bool on});
}

/// Answered by MainActivity / AppDelegate.
class DeviceTorch implements Torch {
  static const MethodChannel _torch = MethodChannel('tut_care/torch');

  @override
  Future<bool> isAvailable() => _ask('isAvailable');

  @override
  Future<bool> set({required bool on}) => _ask('set', on);

  Future<bool> _ask(String method, [Object? argument]) async {
    try {
      return await _torch.invokeMethod<bool>(method, argument) ?? false;
    } on PlatformException catch (e) {
      debugPrint('Torch failed: ${e.code}');
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

/// Debug builds only: a phone without a torch, as the emulator, gets a pretend
/// one, so the button shows and can be switched. No light comes on. A real
/// torch is used as it is.
class PretendTorch implements Torch {
  PretendTorch(this._torch);

  final Torch _torch;
  bool _pretending = false;

  @override
  Future<bool> isAvailable() async {
    _pretending = !await _torch.isAvailable();
    return true;
  }

  @override
  Future<bool> set({required bool on}) async {
    if (!_pretending) return _torch.set(on: on);
    debugPrint('Pretend torch: ${on ? 'on' : 'off'}');
    return true;
  }
}

@module
abstract class TorchModule {
  /// `kDebugMode` is a constant, so other builds leave the pretend one out.
  @injectable
  Torch torch() => kDebugMode ? PretendTorch(DeviceTorch()) : DeviceTorch();
}
