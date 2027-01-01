import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/cache/cached_files.dart';

/// Where a Smart Scan file comes from: the drop box (any supported file) or
/// one of the five "Add …" rows.
enum SmartScanSource { any, photos, files, powerpoint, excel, word }

/// Opens the system picker for a [SmartScanSource].
///
/// What happens with the chosen files belongs to the next screen, which
/// isn't designed yet, so for now the result isn't used and the app's copies
/// are deleted.
abstract interface class SmartScanPicker {
  Future<void> pick(SmartScanSource source);
}

/// The device's photo picker (image_picker) and document picker
/// (file_picker), filtered by file type.
class DeviceSmartScanPicker implements SmartScanPicker {
  const DeviceSmartScanPicker(this._files);

  final CachedFiles _files;

  /// File extensions per row. The drop box accepts all of them plus images
  /// ("Doc, image, word, powerpoint, Excel").
  static const Map<SmartScanSource, List<String>> extensions = {
    SmartScanSource.powerpoint: ['ppt', 'pptx'],
    SmartScanSource.excel: ['xls', 'xlsx', 'csv'],
    SmartScanSource.word: ['doc', 'docx'],
    SmartScanSource.any: [
      'pdf', 'txt', 'rtf', //
      'jpg', 'jpeg', 'png', 'heic', 'webp',
      'doc', 'docx', 'ppt', 'pptx', 'xls', 'xlsx', 'csv',
    ],
  };

  @override
  Future<void> pick(SmartScanSource source) async {
    try {
      switch (source) {
        case SmartScanSource.photos:
          await ImagePicker().pickMultiImage();
        case SmartScanSource.files:
          await FilePicker.pickFiles(allowMultiple: true);
        case SmartScanSource.any:
        case SmartScanSource.powerpoint:
        case SmartScanSource.excel:
        case SmartScanSource.word:
          await FilePicker.pickFiles(
            type: FileType.custom,
            allowedExtensions: extensions[source],
            allowMultiple: true,
          );
      }
    } on PlatformException catch (e) {
      // Permission denied or the picker is busy: the screen stays as it is.
      debugPrint('Smart Scan picker failed: ${e.code}');
    } finally {
      await _files.clearPicked();
    }
  }
}
