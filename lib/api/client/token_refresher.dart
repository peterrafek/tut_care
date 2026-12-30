import 'dart:async';

import 'package:dio/dio.dart';

import 'api_response.dart';
import 'session_store.dart';

/// Result of a refresh.
enum RefreshOutcome {
  /// New tokens are saved.
  refreshed,

  /// The server refused the refresh token: the session was cleared.
  rejected,
}

/// Thrown when the refresh could not be tried: no network, timeout, a server
/// error or a rate limit. The session is kept; the user is not signed out.
class RefreshUnavailable implements Exception {
  const RefreshUnavailable(this.cause);
  final DioException cause;
}

/// Calls `POST /auth/refresh`. Refresh tokens rotate and an old one revokes
/// the session, so all callers share one call: while it runs, everyone waits
/// for the same result.
class TokenRefresher {
  TokenRefresher({required Dio dio, required SessionStore session})
      : _dio = dio,
        _session = session;

  /// A Dio with the base URL but no auth interceptor.
  final Dio _dio;
  final SessionStore _session;

  Future<RefreshOutcome>? _inFlight;

  Future<RefreshOutcome> refresh() => _inFlight ??= _run().whenComplete(() {
        _inFlight = null;
      });

  static bool _isApiEnvelope(Object? body) =>
      body is Map && body['success'] == false && body['error'] is Map;

  Future<RefreshOutcome> _run() async {
    final refreshToken = await _session.refreshToken;
    if (refreshToken == null) {
      await _session.endSession();
      return RefreshOutcome.rejected;
    }
    try {
      final response = await _dio.post<dynamic>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final tokens = parseEnvelope<(String, String)>(response.data, (data) {
        final map = data as Map;
        return (map['accessToken'] as String, map['refreshToken'] as String);
      }).data;
      // Written before anyone retries.
      await _session.saveTokens(
        accessToken: tokens.$1,
        refreshToken: tokens.$2,
      );
      return RefreshOutcome.refreshed;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      // Only a clear "no" from our own API ends the session. A 404/408 from a
      // proxy during a deploy, or any non-JSON answer, does not.
      final refused = (status == 401 || status == 403 || status == 422) &&
          _isApiEnvelope(error.response?.data);
      if (refused) {
        await _session.endSession();
        return RefreshOutcome.rejected;
      }
      throw RefreshUnavailable(error);
    } catch (_) {
      // A 200 that is not the documented shape: do not guess, keep the
      // session and report the failure.
      throw RefreshUnavailable(
        DioException(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          type: DioExceptionType.unknown,
        ),
      );
    }
  }
}
