import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/cache/cached_files.dart';

void main() {
  late Directory root;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('cached_files_test');
    addTearDown(() => root.delete(recursive: true));
  });

  test('deletes the files in every folder and keeps the folders', () async {
    final first = await Directory('${root.path}/a/tiles').create(
      recursive: true,
    );
    final second = await Directory('${root.path}/b').create();
    final other = await File('${root.path}/keep.txt').writeAsString('x');
    final files = [
      await File('${root.path}/a/photo.jpg').writeAsString('x'),
      await File('${first.path}/1.png').writeAsString('x'),
      await File('${second.path}/card.pdf').writeAsString('x'),
    ];

    await CachedFiles(
      folders: () async => [Directory('${root.path}/a'), second],
    ).clear();

    for (final file in files) {
      expect(file.existsSync(), isFalse, reason: file.path);
    }
    expect(first.existsSync(), isTrue);
    expect(other.existsSync(), isTrue);
  });

  test('picked files go, the map keeps its tiles', () async {
    final tiles = await Directory('${root.path}/fm_cache').create();
    final tile = await File('${tiles.path}/1.png').writeAsString('x');
    final copies = await Directory('${root.path}/a-b-c').create();
    final picked = [
      await File('${root.path}/scaled_me.jpg').writeAsString('x'),
      await File('${copies.path}/me.jpg').writeAsString('x'),
    ];
    final files = CachedFiles(folders: () async => [root]);

    await files.clearPicked();
    for (final file in picked) {
      expect(file.existsSync(), isFalse, reason: file.path);
    }
    expect(tile.existsSync(), isTrue);

    await files.clear();
    expect(tile.existsSync(), isFalse);
  });

  test('a disk problem does not stop the picker', () async {
    await CachedFiles(folders: () async => throw StateError('no disk'))
        .clearPicked();
  });

  test('a folder that does not exist is fine', () async {
    await CachedFiles(folders: () async => [Directory('${root.path}/none')])
        .clear();
  });
}
