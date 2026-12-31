import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/camera/camera_module.dart';
import 'package:tut_care/core/camera/live_camera.dart';
import 'package:tut_care/core/camera/pretend_torch_camera.dart';

import '../../helpers/fake_services.dart';

class _Module extends CameraModule {}

void main() {
  test('a camera without a torch gets one that lights nothing', () async {
    final phone = FakeLiveCamera()..hasTorch = false;
    final camera = PretendTorchCamera(phone);
    expect(await camera.start(), isTrue);
    expect(await camera.setTorch(on: true), isTrue);
    expect(await camera.setTorch(on: false), isTrue);
    expect(phone.log, ['start']);
  });

  test('a real torch is used as it is', () async {
    final phone = FakeLiveCamera();
    final camera = PretendTorchCamera(phone);
    expect(await camera.start(), isTrue);
    expect(await camera.setTorch(on: true), isTrue);
    expect(phone.torchOn, isTrue);
    phone.torchFails = true;
    expect(await camera.setTorch(on: false), isFalse);
  });

  test('a camera that does not open still says so', () async {
    final phone = FakeLiveCamera()..failure = const CameraPermissionDenied();
    await expectLater(
      PretendTorchCamera(phone).start(),
      throwsA(isA<CameraPermissionDenied>()),
    );
  });

  test('debug builds get it', () {
    expect(_Module().liveCamera(), isA<PretendTorchCamera>());
  });
}
