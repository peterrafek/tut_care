import 'package:dio/dio.dart';

import 'api_error.dart';
import 'session_store.dart';
import 'token_refresher.dart';

/// Adds the Bearer token, and on 401 TOKEN_EXPIRED refreshes once (shared by
/// all requests) and repeats the request.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required SessionStore session,
    required TokenRefresher refresher,
  })  : _dio = dio,
        _session = session,
        _refresher = refresher;

  /// Set on a request to send it without a token (sign-in calls).
  static const String noAuth = 'noAuth';
  static const String _retried = 'tcRetried';

  final Dio _dio;
  final SessionStore _session;
  final TokenRefresher _refresher;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[noAuth] != true) {
      final token = await _session.accessToken;
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final isAuthCall = request.path.startsWith('/auth/');
    final sentToken = request.headers['Authorization'] is String;
    if (err.response?.statusCode != 401 ||
        !sentToken ||
        request.extra[noAuth] == true) {
      return handler.next(err);
    }
    final alreadyRetried = request.extra[_retried] == true;

    final code = ApiError.fromResponse(err.response).code;

    if (code == ApiErrorCodes.tokenExpired && !isAuthCall && !alreadyRetried) {
      try {
        // Another request may have refreshed already: then the token we sent
        // is old and the current one just needs to be used.
        final sent = (request.headers['Authorization'] as String).substring(7);
        final current = await _session.accessToken;
        if (current == null || current == sent) {
          final outcome = await _refresher.refresh();
          if (outcome == RefreshOutcome.rejected) return handler.next(err);
        }
        final token = await _session.accessToken;
        if (token == null) return handler.next(err);
        request.headers['Authorization'] = 'Bearer $token';
        request.extra[_retried] = true;
        return handler.resolve(await _dio.fetch<dynamic>(request));
      } on RefreshUnavailable catch (unavailable) {
        // No network, timeout, server error: report it as that, and stay
        // signed in.
        return handler.next(
          unavailable.cause.copyWith(requestOptions: request),
        );
      } on DioException catch (retryError) {
        return handler.next(retryError);
      }
    }

    // A token was sent and the server does not accept it at all.
    if (code == ApiErrorCodes.unauthorized && !isAuthCall) {
      final sent = (request.headers['Authorization'] as String).substring(7);
      final current = await _session.accessToken;
      if (current != null && current != sent && !alreadyRetried) {
        // The token was replaced (refresh or new login) while this request
        // was in flight: a late answer must not end the fresh session.
        try {
          request.headers['Authorization'] = 'Bearer $current';
          request.extra[_retried] = true;
          return handler.resolve(await _dio.fetch<dynamic>(request));
        } on DioException catch (retryError) {
          return handler.next(retryError);
        }
      }
      if (current == sent) await _session.endSession();
      // current == null: the session is already over.
    }
    handler.next(err);
  }
}
