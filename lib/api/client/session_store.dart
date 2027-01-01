import 'dart:async';
import 'dart:math';

import 'package:injectable/injectable.dart';
import 'package:tut_care/core/constans/const_key.dart';
import 'package:tut_care/core/secure_storage/secure_storage.dart';

/// The access and refresh tokens and the device id. Tokens live in secure
/// storage; a copy is kept in memory so requests do not wait for the disk.
/// Nothing here is ever logged.
@singleton
class SessionStore {
  SessionStore(this._storage);

  final SecureStorage _storage;
  final StreamController<void> _ended = StreamController<void>.broadcast();

  bool _loaded = false;
  String? _accessToken;
  String? _refreshToken;
  String? _deviceId;

  /// Fires when the session is over (refresh rejected, token invalid) and the
  /// app must go to sign-in.
  Stream<void> get onSessionEnded => _ended.stream;

  Future<void> load() async {
    if (_loaded) return;
    _accessToken = await _storage.getData(key: ConstKeys.accessToken);
    _refreshToken = await _storage.getData(key: ConstKeys.refreshToken);
    _loaded = true;
  }

  Future<String?> get accessToken async {
    await load();
    return _accessToken;
  }

  Future<String?> get refreshToken async {
    await load();
    return _refreshToken;
  }

  Future<bool> get hasSession async => (await refreshToken) != null;

  /// Saves both tokens. Completes only when they are written, so a retry can
  /// start right after: a rotated refresh token must never be lost.
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await load();
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    await _storage.saveData(key: ConstKeys.accessToken, value: accessToken);
    await _storage.saveData(key: ConstKeys.refreshToken, value: refreshToken);
  }

  /// Forgets the tokens. The device id stays: it identifies this install.
  Future<void> clear() async {
    _loaded = true;
    _accessToken = null;
    _refreshToken = null;
    await _storage.deleteData(key: ConstKeys.accessToken);
    await _storage.deleteData(key: ConstKeys.refreshToken);
  }

  /// The key the pre-API build stored a token under. Nothing reads it any
  /// more; the stored value is deleted so an old token does not stay behind.
  static const String _legacyTokenKey = 'token_key';

  Future<void> purgeLegacyToken() => _storage.deleteData(key: _legacyTokenKey);

  /// Clears the session and tells the app to show sign-in.
  Future<void> endSession() async {
    await clear();
    if (!_ended.isClosed) _ended.add(null);
  }

  /// A UUID v4 made once and kept.
  Future<String> get deviceId async {
    final cached = _deviceId;
    if (cached != null) return cached;
    var id = await _storage.getData(key: ConstKeys.deviceId);
    if (id == null || id.isEmpty) {
      id = generateUuidV4();
      await _storage.saveData(key: ConstKeys.deviceId, value: id);
    }
    return _deviceId = id;
  }

  static String generateUuidV4([Random? random]) {
    final r = random ?? Random.secure();
    final bytes = List<int>.generate(16, (_) => r.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int from, int to) => bytes
        .sublist(from, to)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
  }
}
