import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tut_care/core/cache/cached_files.dart';
import 'package:tut_care/core/media/photo_picker.dart';
import 'package:tut_care/presention/auth/services_card/views_model/services_card_picker.dart';
import 'package:tut_care/presention/smart_scan/views_model/smart_scan_picker.dart';

/// The plugin copies a picked photo into the app's temporary folder. Once the
/// photo has been read, no copy may stay there.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/image_picker');
  late Directory folder;
  late CachedFiles files;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('picked_copies_test');
    addTearDown(() => folder.delete(recursive: true));
    files = CachedFiles(folders: () async => [folder]);

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      // As on Android: the original, and the scaled copy that is returned.
      final original = Directory('${folder.path}/uuid')..createSync();
      File('${original.path}/me.jpg').writeAsBytesSync([1, 2, 3, 4]);
      final scaled = File('${folder.path}/scaled_me.jpg')
        ..writeAsBytesSync([1, 2]);
      return call.method == 'pickMultiImage' ? [scaled.path] : scaled.path;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  });

  void expectNoCopies() => expect(
        folder.listSync(recursive: true).whereType<File>(),
        isEmpty,
      );

  test('the profile photo', () async {
    expect(await DevicePhotoPicker(files).pick(), [1, 2]);
    expectNoCopies();
  });

  test('the Services Card, chosen or taken', () async {
    expect(await DeviceServicesCardPicker(files).upload(), [1, 2]);
    expectNoCopies();
    expect(await DeviceServicesCardPicker(files).scan(), [1, 2]);
    expectNoCopies();
  });

  test('Smart Scan photos', () async {
    await DeviceSmartScanPicker(files).pick(SmartScanSource.photos);
    expectNoCopies();
  });
}
