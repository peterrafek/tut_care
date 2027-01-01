import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

/// Stops the phone from turning its screen off on its own.
abstract interface class ScreenAwake {
  Future<void> keepOn({required bool on});
}

/// Answered by MainActivity / AppDelegate.
@Injectable(as: ScreenAwake)
class DeviceScreenAwake implements ScreenAwake {
  static const MethodChannel _screen = MethodChannel('tut_care/screen');

  @override
  Future<void> keepOn({required bool on}) async {
    try {
      await _screen.invokeMethod<void>('keepOn', on);
    } on PlatformException catch (e) {
      debugPrint('Keeping the screen on failed: ${e.code}');
    } on MissingPluginException {
      debugPrint('Keeping the screen on is not supported here');
    }
  }
}
