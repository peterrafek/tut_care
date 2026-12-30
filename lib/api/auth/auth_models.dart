import '../user/current_user.dart';

/// `POST /auth/otp/request` → how long the code lives and when it can be
/// sent again, in seconds. Either can be missing; nothing is invented then.
class OtpChallenge {
  const OtpChallenge({this.expiresIn, this.resendAfter});

  final int? expiresIn;
  final int? resendAfter;

  factory OtpChallenge.fromJson(Object? json) {
    final map = json is Map ? json : const <Object?, Object?>{};
    int? seconds(Object? v) => v is num && v >= 0 ? v.round() : null;
    return OtpChallenge(
      expiresIn: seconds(map['expiresIn']),
      resendAfter: seconds(map['resendAfter']),
    );
  }
}

/// `POST /auth/otp/verify` (the tokens are saved by the repository).
class SignInResult {
  const SignInResult({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    this.isNewUser,
  });

  final String accessToken;
  final String refreshToken;
  final CurrentUser user;
  final bool? isNewUser;

  /// Throws a [FormatException] without tokens or a user, so the answer is
  /// reported as malformed.
  factory SignInResult.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('not an object');
    final access = json['accessToken'];
    final refresh = json['refreshToken'];
    if (access is! String || refresh is! String || access.isEmpty) {
      throw const FormatException('no tokens');
    }
    return SignInResult(
      accessToken: access,
      refreshToken: refresh,
      isNewUser: json['isNewUser'] is bool ? json['isNewUser'] as bool : null,
      user: CurrentUser.fromJson(json['user']),
    );
  }
}

/// `GET /config/terms`.
class TermsText {
  const TermsText({this.termsVersion, this.content});

  final String? termsVersion;
  final String? content;

  factory TermsText.fromJson(Object? json) {
    final map = json is Map ? json : const <Object?, Object?>{};
    return TermsText(
      termsVersion:
          map['termsVersion'] is String ? map['termsVersion'] as String : null,
      content: map['content'] is String ? map['content'] as String : null,
    );
  }
}
