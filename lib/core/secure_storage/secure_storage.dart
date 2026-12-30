import 'dart:developer';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

@singleton
class SecureStorage {
  final FlutterSecureStorage storage;

  SecureStorage()
      : storage = const FlutterSecureStorage(
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
        );

  Future<void> saveData({required String key, required String value}) async {
    try {
      await storage.write(key: key, value: value);
    } catch (e) {
      // Never deleteAll here: it would also wipe the refresh token. Log only
      // that a write failed, not what was written.
      log('SecureStorage write failed (${e.runtimeType})');
      await storage.write(key: key, value: value);
    }
  }

  Future<String?> getData({required String key}) async {
    return await storage.read(key: key);
  }

  Future<void> deleteData({required String key}) async {
    await storage.delete(key: key);
  }
}
