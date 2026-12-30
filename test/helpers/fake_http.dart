// ignore_for_file: use_null_aware_elements
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:tut_care/core/secure_storage/secure_storage.dart';

/// Secure storage in memory.
class FakeSecureStorage extends SecureStorage {
  final Map<String, String> values = {};

  @override
  Future<void> saveData({required String key, required String value}) async {
    values[key] = value;
  }

  @override
  Future<String?> getData({required String key}) async => values[key];

  @override
  Future<void> deleteData({required String key}) async {
    values.remove(key);
  }
}

/// One answer for the fake server.
class FakeReply {
  FakeReply.json(
    this.status,
    Object body, {
    this.headers = const {},
    this.delay = Duration.zero,
  })  : text = jsonEncode(body),
        error = null;

  FakeReply.text(
    this.status,
    this.text, {
    this.headers = const {},
    this.delay = Duration.zero,
  })  : error = null,
        _json = false;

  FakeReply.fail(this.error)
      : status = 0,
        text = '',
        headers = const {},
        delay = Duration.zero;

  bool get isJson => _json;
  bool _json = true;
  final int status;
  final String text;
  final Map<String, String> headers;
  final Duration delay;
  final DioException? error;
}

/// A [HttpClientAdapter] that never touches the network. Tests use only this:
/// the real server is never called.
class FakeServer implements HttpClientAdapter {
  FakeServer(this.handler);

  final FakeReply Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  int count(String path) => requests.where((r) => r.path == path).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // Copy the headers: they are compared later, after the request changed.
    requests.add(options.copyWith(headers: Map.of(options.headers)));
    final reply = handler(options);
    if (reply.delay > Duration.zero) await Future<void>.delayed(reply.delay);
    final error = reply.error;
    if (error != null) {
      throw error.copyWith(requestOptions: options);
    }
    return ResponseBody.fromString(
      reply.text,
      reply.status,
      headers: {
        Headers.contentTypeHeader: [
          reply.isJson ? Headers.jsonContentType : 'text/html',
        ],
        for (final e in reply.headers.entries) e.key: [e.value],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> ok(Object? data, {Object? meta}) => {
      'success': true,
      'data': data,
      if (meta != null) 'meta': meta,
    };

Map<String, Object?> err(
  String code,
  String message, {
  List<Map<String, String>>? details,
}) =>
    {
      'success': false,
      'error': {
        'code': code,
        'message': message,
        if (details != null) 'details': details,
      },
    };

DioException connectionError() => DioException(
      requestOptions: RequestOptions(),
      type: DioExceptionType.connectionError,
    );
