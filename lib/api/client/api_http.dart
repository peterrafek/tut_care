import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:tut_care/api/client/api_error.dart';
import 'package:tut_care/api/client/api_response.dart';
import 'package:tut_care/api/client/api_result.dart';
import 'package:tut_care/api/client/api_config.dart';
import 'package:tut_care/core/exceptions/dio_exceptions.dart';
import 'package:tut_care/core/exceptions/response_exceptions.dart';

/// The one place that sends requests and reads the API envelope. Every call
/// returns a [Result]: a typed [ApiResponse] or a [Failure] carrying an
/// [ApiError]. It never throws for an API or network error.
///
/// Payment and booking POSTs are never repeated here; only the token refresh
/// retry in the auth interceptor repeats a request, once.
@lazySingleton
class ApiHttp {
  ApiHttp(this._dio);

  final Dio _dio;

  Future<Result<ApiResponse<T>>> get<T>(
    String path, {
    Map<String, Object?>? query,
    required T Function(Object? data) parse,
    CancelToken? cancelToken,
    bool authenticated = true,
  }) =>
      _send('GET', path, query, null, parse, cancelToken, authenticated);

  Future<Result<ApiResponse<T>>> post<T>(
    String path, {
    Object? body,
    Map<String, Object?>? query,
    required T Function(Object? data) parse,
    CancelToken? cancelToken,
    bool authenticated = true,
  }) =>
      _send('POST', path, query, body, parse, cancelToken, authenticated);

  Future<Result<ApiResponse<T>>> patch<T>(
    String path, {
    Object? body,
    required T Function(Object? data) parse,
    CancelToken? cancelToken,
  }) =>
      _send('PATCH', path, null, body, parse, cancelToken, true);

  Future<Result<ApiResponse<T>>> put<T>(
    String path, {
    Object? body,
    required T Function(Object? data) parse,
    CancelToken? cancelToken,
  }) =>
      _send('PUT', path, null, body, parse, cancelToken, true);

  Future<Result<ApiResponse<T>>> delete<T>(
    String path, {
    required T Function(Object? data) parse,
    CancelToken? cancelToken,
  }) =>
      _send('DELETE', path, null, null, parse, cancelToken, true);

  Future<Result<ApiResponse<T>>> _send<T>(
    String method,
    String path,
    Map<String, Object?>? query,
    Object? body,
    T Function(Object? data) parse,
    CancelToken? cancelToken,
    bool authenticated,
  ) async {
    if (_dio.options.baseUrl.isEmpty) {
      return Failure(
        responseException: ResponseException.fromApiError(
          const ApiError(kind: ApiErrorKind.notConfigured),
        ),
      );
    }
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query == null
            ? null
            : {
                for (final entry in query.entries)
                  if (entry.value != null) entry.key: entry.value,
              },
        cancelToken: cancelToken,
        options: Options(
          method: method,
          extra: {if (!authenticated) 'noAuth': true},
        ),
      );
      return Success(parseEnvelope<T>(response.data, parse));
    } on DioException catch (error) {
      return Failure(
        responseException: DioExceptions.handleError(error).responseException,
      );
    } on ApiError catch (error) {
      return Failure(
        responseException: ResponseException.fromApiError(error),
      );
    }
  }
}

/// Dio with the base URL and no interceptors that need a session.
BaseOptions apiBaseOptions([String? baseUrl]) => BaseOptions(
      baseUrl: ApiConfig.normalizeBaseUrl(baseUrl ?? ApiConfig.baseUrl),
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: const {'Accept': 'application/json'},
      contentType: Headers.jsonContentType,
    );
