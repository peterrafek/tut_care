import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:tut_care/api/client/api_http.dart';
import 'package:tut_care/api/client/auth_interceptor.dart';
import 'package:tut_care/api/client/safe_log_interceptor.dart';
import 'package:tut_care/api/client/session_store.dart';
import 'package:tut_care/api/client/token_refresher.dart';

/// Builds the Dio used by the whole app: base URL from API_BASE_URL, Bearer
/// token, single-flight refresh, and a log that holds no secrets.
Dio buildApiDio({
  required SessionStore session,
  String? baseUrl,
  HttpClientAdapter? adapter,
}) {
  final dio = Dio(apiBaseOptions(baseUrl));
  final refreshDio = Dio(apiBaseOptions(baseUrl));
  if (adapter != null) {
    dio.httpClientAdapter = adapter;
    refreshDio.httpClientAdapter = adapter;
  }
  final refresher = TokenRefresher(dio: refreshDio, session: session);
  dio.interceptors
    ..add(AuthInterceptor(dio: dio, session: session, refresher: refresher))
    ..add(SafeLogInterceptor());
  refreshDio.interceptors.add(SafeLogInterceptor());
  return dio;
}

@module
abstract class ApiModule {
  @singleton
  Dio provideDio(SessionStore session) => buildApiDio(session: session);
}
