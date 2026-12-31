import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import 'live_camera.dart';

/// The phone's back camera, through the `camera` plugin. Without sound: the
/// microphone is never opened here.
@Injectable(as: LiveCamera)
class DeviceLiveCamera implements LiveCamera {
  /// Answered by MainActivity / AppDelegate: the plugin can't tell.
  static const MethodChannel _torch = MethodChannel('tut_care/torch');

  /// A camera that has just opened needs a moment for its first picture.
  static const Duration _firstPicture = Duration(milliseconds: 600);

  CameraController? _controller;
  DateTime _startedAt = DateTime(0);

  @override
  Future<bool> start() async {
    await stop();
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      final back = cameras.where(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      if (back.isEmpty) throw const CameraUnavailable('no back camera');
      controller = CameraController(
        back.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      _controller = controller;
      _startedAt = DateTime.now();
      return await _hasTorch();
    } on CameraException catch (e) {
      await _dispose(controller);
      switch (e.code) {
        case 'CameraAccessDenied':
        case 'CameraAccessDeniedWithoutPrompt':
        case 'CameraAccessRestricted':
          throw const CameraPermissionDenied();
        default:
          throw CameraUnavailable(e.code);
      }
    }
  }

  Future<bool> _hasTorch() async {
    try {
      return await _torch.invokeMethod<bool>('isAvailable') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> pause() async {
    final controller = _controller;
    // Freezing before the first picture would freeze an empty screen.
    final wait = _firstPicture - DateTime.now().difference(_startedAt);
    if (wait > Duration.zero) await Future<void>.delayed(wait);
    if (controller == null || controller != _controller) return;
    try {
      await controller.pausePreview();
    } on CameraException catch (e) {
      debugPrint('Camera pause failed: ${e.code}');
    }
  }

  @override
  Future<void> resume() async {
    try {
      await _controller?.resumePreview();
    } on CameraException catch (e) {
      debugPrint('Camera resume failed: ${e.code}');
    }
  }

  @override
  Future<bool> setTorch({required bool on}) async {
    final controller = _controller;
    if (controller == null) return !on;
    try {
      await controller.setFlashMode(on ? FlashMode.torch : FlashMode.off);
      return true;
    } on CameraException catch (e) {
      debugPrint('Torch failed: ${e.code}');
      return false;
    }
  }

  @override
  Future<void> stop() async {
    final controller = _controller;
    _controller = null;
    if (controller == null) return;
    if (controller.value.flashMode == FlashMode.torch) {
      try {
        await controller.setFlashMode(FlashMode.off);
      } on CameraException {
        // Closing the camera turns it off anyway.
      }
    }
    await _dispose(controller);
  }

  static Future<void> _dispose(CameraController? controller) async {
    try {
      await controller?.dispose();
    } on Exception catch (e) {
      debugPrint('Camera close failed: $e');
    }
  }

  @override
  Widget buildPreview() {
    final controller = _controller;
    final size = controller?.value.previewSize;
    if (controller == null || size == null) return const SizedBox.shrink();
    return Builder(
      builder: (context) => CoverPreview(
        // The sensor reports its size lying down.
        size: MediaQuery.orientationOf(context) == Orientation.portrait
            ? Size(size.shortestSide, size.longestSide)
            : Size(size.longestSide, size.shortestSide),
        child: CameraPreview(controller),
      ),
    );
  }
}
