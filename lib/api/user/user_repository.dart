import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../client/api_http.dart';
import '../client/api_response.dart';
import '../client/api_result.dart';
import 'current_user.dart';

/// Account calls. Only `GET /users/me` for now.
@lazySingleton
class UserRepository {
  UserRepository(this._http);

  final ApiHttp _http;

  Future<Result<ApiResponse<CurrentUser>>> me({CancelToken? cancelToken}) =>
      _http.get<CurrentUser>(
        '/users/me',
        parse: CurrentUser.fromJson,
        cancelToken: cancelToken,
      );

  /// `PATCH /users/me` with the name. Success means the server saved it.
  Future<Result<ApiResponse<Object?>>> updateName(String name) =>
      _http.patch<Object?>(
        '/users/me',
        body: {'name': name},
        parse: (data) => data,
      );
}
