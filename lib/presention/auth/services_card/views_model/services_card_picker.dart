import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/cache/cached_files.dart';
import '../../../../core/camera/live_camera.dart';

/// Gets a picture of the Services Card, behind an interface so the screen
/// can be tested without the system pickers.
abstract interface class ServicesCardPicker {
  /// A photo of the card chosen from the gallery, or null when the person
  /// cancels or the picker fails.
  Future<Uint8List?> upload();

  /// A photo of the card taken with the camera, or null when the person
  /// cancels or the camera fails. Asks for the camera permission the first
  /// time; throws [CameraPermissionDenied] when it is refused.
  Future<Uint8List?> scan();
}

@LazySingleton(as: ServicesCardPicker)
class DeviceServicesCardPicker implements ServicesCardPicker {
  DeviceServicesCardPicker(this._files);

  final CachedFiles _files;

  /// Large enough to read the card, small enough to keep and send.
  static const double maxSize = 1600;

  @override
  Future<Uint8List?> upload() => _pick(ImageSource.gallery);

  @override
  Future<Uint8List?> scan() => _pick(ImageSource.camera);

  Future<Uint8List?> _pick(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: maxSize,
        maxHeight: maxSize,
        imageQuality: 90,
      );
      return file == null ? null : await file.readAsBytes();
    } on PlatformException catch (e) {
      debugPrint('Services Card picker failed: ${e.code}');
      // The app's manifest names the camera, so image_picker asks for it.
      if (e.code == 'camera_access_denied' ||
          e.code == 'camera_access_restricted') {
        throw const CameraPermissionDenied();
      }
      return null;
    } finally {
      await _files.clearPicked();
    }
  }
}
