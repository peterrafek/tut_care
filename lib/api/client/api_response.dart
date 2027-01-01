import 'api_error.dart';

/// `meta` of a list answer.
class PageMeta {
  const PageMeta({this.page, this.limit, this.total, this.totalPages});

  final int? page;
  final int? limit;
  final int? total;
  final int? totalPages;

  bool get hasMore => page != null && totalPages != null && page! < totalPages!;

  factory PageMeta.fromJson(Map<String, dynamic> json) => PageMeta(
        page: _int(json['page']),
        limit: _int(json['limit']),
        total: _int(json['total']),
        totalPages: _int(json['totalPages']),
      );

  static int? _int(Object? value) => value is num ? value.toInt() : null;
}

/// A successful answer: `{success: true, data, meta?}`.
class ApiResponse<T> {
  const ApiResponse({required this.data, this.meta, this.message});

  final T data;
  final PageMeta? meta;

  /// Some answers (logout) carry only a `message`.
  final String? message;
}

/// Reads the success envelope of [body] and builds `data` with [parse].
/// Throws an [ApiError] of kind malformed when the body is not what the API
/// documents.
ApiResponse<T> parseEnvelope<T>(
  Object? body,
  T Function(Object? data) parse,
) {
  if (body is! Map || body['success'] != true) {
    throw const ApiError(kind: ApiErrorKind.malformed);
  }
  try {
    final meta = body['meta'];
    return ApiResponse<T>(
      data: parse(body['data']),
      meta: meta is Map<String, dynamic> ? PageMeta.fromJson(meta) : null,
      message: body['message'] is String ? body['message'] as String : null,
    );
  } on ApiError {
    rethrow;
  } catch (_) {
    throw const ApiError(kind: ApiErrorKind.malformed);
  }
}
