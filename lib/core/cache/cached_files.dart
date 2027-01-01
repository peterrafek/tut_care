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

  /// Where the map keeps its tiles (flutter_map).
  static const String _tiles = 'fm_cache';

  /// Deletes all the files. The folders stay, because the map keeps writing to
  /// its own while the app is open. A file that can't be deleted is skipped.
  Future<void> clear() => _clear(tilesToo: true);

  /// Deletes the copies of picked photos and documents, once they have been
  /// read. Every picker calls it, and so does the start of the app, in case it
  /// was closed while a picker was open.
  ///
  /// The plugins leave more than the file they return (a photo that is scaled
  /// down leaves its original too), so everything but the map's tiles goes.
  /// It never fails: a file that stays is deleted next time.
  Future<void> clearPicked() async {
    try {
      await _clear(tilesToo: false);
    } on Object catch (e) {
      debugPrint('Picked files were not deleted: ${e.runtimeType}');
    }
  }

  Future<void> _clear({required bool tilesToo}) async {
    for (final folder in await _folders()) {
      if (!await folder.exists()) continue;
      final entries = folder
          .list(recursive: true, followLinks: false)
          .handleError((Object _) {}, test: (e) => e is FileSystemException);
      await for (final entry in entries) {
        if (entry is Directory) continue;
        if (!tilesToo && entry.uri.pathSegments.contains(_tiles)) {
          continue;
        }
        try {
          await entry.delete();
        } on FileSystemException {
          continue;
        }
      }
    }
  }
}
