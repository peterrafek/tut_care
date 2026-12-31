import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// The app's temporary files: copies of the photos and documents the user
/// picked, pictures taken with the camera, and map tiles of places they saw.
@lazySingleton
class CachedFiles {
  CachedFiles({@visibleForTesting Future<List<Directory>> Function()? folders})
      : _folders = folders ?? _appFolders;

  final Future<List<Directory>> Function() _folders;

  static Future<List<Directory>> _appFolders() async => [
        await getTemporaryDirectory(),
        // iPhone: picked photos are copied to another folder than the cache.
        if (Platform.isIOS) Directory.systemTemp,
      ];

  /// Deletes the files. The folders stay, because the map keeps writing to
  /// its own while the app is open. A file that can't be deleted is skipped.
  Future<void> clear() async {
    for (final folder in await _folders()) {
      if (!await folder.exists()) continue;
      final entries = folder
          .list(recursive: true, followLinks: false)
          .handleError((Object _) {}, test: (e) => e is FileSystemException);
      await for (final entry in entries) {
        if (entry is Directory) continue;
        try {
          await entry.delete();
        } on FileSystemException {
          continue;
        }
      }
    }
  }
}
