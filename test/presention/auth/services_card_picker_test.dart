import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/cache/cached_files.dart';
import 'package:tut_care/core/camera/live_camera.dart';
import 'package:tut_care/presention/auth/services_card/views_model/services_card_picker.dart';

final _files = CachedFiles(folders: () async => const []);

/// What the real picker makes of the answers of the image_picker plugin.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/image_picker');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void answer(Object? Function(MethodCall call) handler) {
    messenger.setMockMethodCallHandler(channel, (call) async => handler(call));
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  for (final code in ['camera_access_denied', 'camera_access_restricted']) {
    test('$code is a refusal', () async {
      answer((_) => throw PlatformException(code: code));
      await expectLater(
        DeviceServicesCardPicker(_files).scan(),
        throwsA(isA<CameraPermissionDenied>()),
      );
    });
  }

  test('any other failure, or cancelling, gives no photo', () async {
    answer((_) => throw PlatformException(code: 'no_available_camera'));
    expect(await DeviceServicesCardPicker(_files).scan(), isNull);
    answer((_) => null);
    expect(await DeviceServicesCardPicker(_files).scan(), isNull);
  });
}
