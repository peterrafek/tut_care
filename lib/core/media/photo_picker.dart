import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

import '../cache/cached_files.dart';

/// Lets the person choose one photo from the gallery, behind an interface so
/// screens can be tested without the system picker.
abstract interface class PhotoPicker {
  /// The chosen photo, scaled down to at most [maxSize] pixels a side, or
  /// null when the person cancels or the picker fails.
  Future<Uint8List?> pick({double maxSize});
}

@LazySingleton(as: PhotoPicker)
class DevicePhotoPicker implements PhotoPicker {
  DevicePhotoPicker(this._files);

  final CachedFiles _files;

  @override
  Future<Uint8List?> pick({double maxSize = 512}) async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: maxSize,
        maxHeight: maxSize,
        imageQuality: 85,
      );
      return file == null ? null : await file.readAsBytes();
    } on PlatformException catch (e) {
      debugPrint('Photo picker failed: ${e.code}');
      return null;
    } finally {
      await _files.clearPicked();
    }
  }
}
