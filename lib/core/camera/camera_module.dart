import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import 'device_live_camera.dart';
import 'live_camera.dart';
import 'pretend_torch_camera.dart';

@module
abstract class CameraModule {
  /// The phone's camera. Only a debug build adds a pretend torch when there is
  /// no real one: `kDebugMode` is a constant, so other builds leave it out.
  @injectable
  LiveCamera liveCamera() =>
      kDebugMode ? PretendTorchCamera(DeviceLiveCamera()) : DeviceLiveCamera();
}
