import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Debug-only log of method, path, status and error code. It never prints
/// headers, bodies, query values, tokens, OTP codes, phone numbers or
/// documents.
class SafeLogInterceptor extends Interceptor {
  SafeLogInterceptor({bool? enabled}) : _enabled = enabled ?? kDebugMode;

  final bool _enabled;

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _log(
      '${response.requestOptions.method} ${response.requestOptions.path} '
      '-> ${response.statusCode}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final body = err.response?.data;
    String? code;
    if (body is Map && body['error'] is Map) {
      code = (body['error'] as Map)['code']?.toString();
    }
    _log(
      '${err.requestOptions.method} ${err.requestOptions.path} '
      '-> ${err.response?.statusCode ?? err.type.name}'
      '${code == null ? '' : ' $code'}',
    );
    handler.next(err);
  }

  void _log(String line) {
    if (_enabled) developer.log(line, name: 'api');
  }
}
