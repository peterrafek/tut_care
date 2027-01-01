import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../core/cache/local_user_data.dart';
import '../../core/cache/profile_store.dart';
import '../../core/phone/phone_number.dart';
import '../client/api_http.dart';
import '../client/api_response.dart';
import '../client/api_result.dart';
import '../client/session_store.dart';
import '../user/current_user.dart';
import 'auth_models.dart';

/// Sign-in, sign-out and the terms text.
///
/// This app is for people who ask for help, so every code it asks for is for
/// the `seeker` role. The server allows one role per phone number: asking for
/// an assistant code here would create an account this app cannot open and
/// lock the number out of being a seeker. There is therefore no role
/// parameter.
@lazySingleton
class AuthRepository {
  AuthRepository(this._http, this._session, this._userData, this._profile);

  final ApiHttp _http;
  final SessionStore _session;
  final LocalUserData _userData;
  final ProfileStore _profile;

  static const String _role = 'seeker';

  /// How long sign-out waits for the server before signing out here anyway.
  @visibleForTesting
  static Duration logoutTimeout = const Duration(seconds: 5);

  /// `POST /auth/otp/request`. [phone] must already be E.164.
  Future<Result<ApiResponse<OtpChallenge>>> requestOtp({
    required String phone,
    required String language,
    required String termsVersion,
  }) =>
      _http.post<OtpChallenge>(
        '/auth/otp/request',
        body: {
          'phone': phone,
          'language': language,
          'role': _role,
          'termsVersion': termsVersion,
        },
        parse: OtpChallenge.fromJson,
        authenticated: false,
      );

  /// `POST /auth/otp/verify`. On success the tokens are saved, the local data
  /// of a previous account is removed, and the name and phone are kept for
  /// the Profile screen.
  ///
  /// The body is exactly the documented one: the role is sent only with
  /// `/auth/otp/request`.
  Future<Result<ApiResponse<SignInResult>>> verifyOtp({
    required String phone,
    required String code,
  }) async {
    final result = await _http.post<SignInResult>(
      '/auth/otp/verify',
      body: {
        'phone': phone,
        'code': PhoneNumber.digitsToAscii(code),
        'deviceId': await _session.deviceId,
      },
      parse: SignInResult.fromJson,
      authenticated: false,
    );
    if (result is Success<ApiResponse<SignInResult>>) {
      final signIn = result.data.data;
      await _userData.adoptUser(signIn.user.id);
      await _session.saveTokens(
        accessToken: signIn.accessToken,
        refreshToken: signIn.refreshToken,
      );
      await _profile.saveAccount(
        name: signIn.user.name,
        phone: signIn.user.phone ?? phone,
      );
    }
    return result;
  }

  /// `GET /config/terms?lang=…`.
  Future<Result<ApiResponse<TermsText>>> terms(String language) =>
      _http.get<TermsText>(
        '/config/terms',
        query: {'lang': language},
        parse: TermsText.fromJson,
        authenticated: false,
      );

  /// `POST /auth/logout`, then the tokens, the cached role and this
  /// person's local data are removed, even when the call fails or times out.
  Future<void> logout() async {
    final cancel = CancelToken();
    try {
      await _http
          .post<Object?>(
            '/auth/logout',
            parse: (data) => data,
            cancelToken: cancel,
          )
          .timeout(logoutTimeout);
    } on TimeoutException {
      cancel.cancel('logout timeout');
    } on Object {
      // Signing out here must not depend on the server.
    }
    await _userData.clear();
    await _session.endSession();
  }

  /// The user returned by sign-in decides where to go next.
  static bool isUsable(CurrentUser user) =>
      user.role == UserRole.seeker && user.isActive;
}
