import 'dart:io' show HttpDate;

import 'package:dio/dio.dart';

/// What went wrong, in terms a screen can act on.
enum ApiErrorKind {
  /// No connection or the server could not be reached.
  network,
  timeout,
  cancelled,

  /// 401 and the session is not usable (also: refresh rejected).
  unauthorized,

  /// 403: role, restriction or suspended account. See [ApiError.code].
  forbidden,
  notFound,

  /// 409: duplicate or invalid state change. See [ApiError.code].
  conflict,

  /// 422: [ApiError.details] lists the fields.
  validation,

  /// 429: wait [ApiError.retryAfter].
  rateLimited,
  server,

  /// The server answered, but not in the documented shape.
  malformed,

  /// API_BASE_URL was not provided.
  notConfigured,
  unknown,
}

/// Error codes the app reacts to (the `error.code` of the API).
abstract final class ApiErrorCodes {
  static const String tokenExpired = 'TOKEN_EXPIRED';
  static const String unauthorized = 'UNAUTHORIZED';
  static const String validation = 'VALIDATION_ERROR';
  static const String phoneVerificationRequired = 'PHONE_VERIFICATION_REQUIRED';
  static const String proofRequired = 'PROOF_REQUIRED';
  static const String aiLimitReached = 'AI_LIMIT_REACHED';
}

/// One entry of `error.details[]`.
class FieldError {
  const FieldError({this.field, this.message});

  final String? field;
  final String? message;
}

/// An error answer of the API, or a failure to get one.
class ApiError {
  const ApiError({
    required this.kind,
    this.code,
    this.message,
    this.statusCode,
    this.details = const [],
    this.retryAfter,
  });

  final ApiErrorKind kind;

  /// `error.code` of the API, e.g. `TOKEN_EXPIRED`. Null when there is none.
  final String? code;

  /// `error.message` of the API. It is not translated: screens choose their
  /// own text from [kind] and [code].
  final String? message;
  final int? statusCode;
  final List<FieldError> details;

  /// From the Retry-After header of a 429.
  final Duration? retryAfter;

  bool hasCode(String value) => code == value;

  /// The message for one field of a 422, or null.
  String? messageForField(String field) {
    for (final detail in details) {
      if (detail.field == field) return detail.message;
    }
    return null;
  }

  /// Builds the error from a non-2xx [response].
  factory ApiError.fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode;
    String? code;
    String? message;
    final details = <FieldError>[];
    final body = response?.data;
    if (body is Map && body['error'] is Map) {
      final error = body['error'] as Map;
      if (error['code'] is String) code = error['code'] as String;
      if (error['message'] is String) message = error['message'] as String;
      final rawDetails = error['details'];
      if (rawDetails is List) {
        for (final item in rawDetails) {
          if (item is Map) {
            details.add(
              FieldError(
                field: item['field'] is String ? item['field'] as String : null,
                message: item['message'] is String
                    ? item['message'] as String
                    : null,
              ),
            );
          }
        }
      }
    }
    return ApiError(
      kind: _kindFor(status, hasEnvelope: code != null),
      code: code,
      message: message,
      statusCode: status,
      details: details,
      retryAfter: status == 429
          ? parseRetryAfter(response?.headers.value('retry-after'))
          : null,
    );
  }

  static ApiErrorKind _kindFor(int? status, {required bool hasEnvelope}) {
    switch (status) {
      case 401:
        return ApiErrorKind.unauthorized;
      case 403:
        return ApiErrorKind.forbidden;
      case 404:
        return ApiErrorKind.notFound;
      case 409:
        return ApiErrorKind.conflict;
      case 422:
        return ApiErrorKind.validation;
      case 429:
        return ApiErrorKind.rateLimited;
    }
    if (status != null && status >= 500) return ApiErrorKind.server;
    return hasEnvelope ? ApiErrorKind.unknown : ApiErrorKind.malformed;
  }

  /// Retry-After is a number of seconds or an HTTP date.
  static Duration? parseRetryAfter(String? value, {DateTime? now}) {
    if (value == null) return null;
    final text = value.trim();
    final seconds = int.tryParse(text);
    if (seconds != null) {
      return Duration(seconds: seconds < 0 ? 0 : seconds);
    }
    try {
      final date = HttpDate.parse(text);
      final wait = date.difference((now ?? DateTime.now()).toUtc());
      return wait.isNegative ? Duration.zero : wait;
    } catch (_) {
      return null;
    }
  }

  @override
  String toString() => 'ApiError($kind, code: $code, status: $statusCode)';
}
