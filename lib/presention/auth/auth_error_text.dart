import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../api/client/api_error.dart';
import '../../core/l10n/locale_keys.dart';
import '../../core/l10n/tc_digits.dart';

/// Which call failed: the wrong-code answers only make sense for [verify].
enum AuthCall { requestCode, verifyCode }

/// The message for a failed sign-in call. The API file does not say which
/// error code means "wrong code" or "expired code", so both share one
/// message; 429 shows the wait the server asks for.
String authErrorText(BuildContext context, ApiError? error, AuthCall call) {
  final verify = call == AuthCall.verifyCode;
  final key = switch (error?.kind) {
    ApiErrorKind.network => LocaleKeys.authErrorNoNetwork,
    ApiErrorKind.timeout => LocaleKeys.authErrorTimeout,
    ApiErrorKind.rateLimited => error?.retryAfter == null
        ? LocaleKeys.authErrorRateLimitedNoWait
        : LocaleKeys.authErrorRateLimited,
    ApiErrorKind.conflict => LocaleKeys.authErrorOtherRole,
    ApiErrorKind.forbidden => LocaleKeys.authErrorSuspended,
    ApiErrorKind.validation =>
      verify ? LocaleKeys.authErrorInvalidCode : LocaleKeys.authErrorValidation,
    ApiErrorKind.unauthorized =>
      verify ? LocaleKeys.authErrorInvalidCode : LocaleKeys.authErrorServer,
    _ => verify && error?.statusCode == 400
        ? LocaleKeys.authErrorInvalidCode
        : LocaleKeys.authErrorServer,
  };
  if (key == LocaleKeys.authErrorRateLimited) {
    return key.tr(args: [context.localDigits(formatWait(error!.retryAfter!))]);
  }
  return key.tr();
}

/// `m:ss`, e.g. 75 seconds → `1:15`.
String formatWait(Duration wait) {
  final seconds = wait.inSeconds < 1 ? 1 : wait.inSeconds;
  final minutes = seconds ~/ 60;
  final rest = (seconds % 60).toString().padLeft(2, '0');
  return '$minutes:$rest';
}
