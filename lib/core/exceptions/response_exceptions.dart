import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tut_care/api/client/api_error.dart';
import 'package:tut_care/core/constans/app_text.dart';

class ResponseException {
  const ResponseException({required this.message, this.error});

  /// A text for logs and a last-resort display. Screens should choose their
  /// own localized text from [error] (kind and code).
  final String message;

  /// The typed error. Null only for exceptions made before the API existed.
  final ApiError? error;

  static ResponseException empty() =>
      ResponseException(message: AppText.noResponseReceivedMessage.tr());

  factory ResponseException.fromApiError(ApiError error, {String? message}) =>
      ResponseException(
        message: message ?? error.message ?? error.code ?? error.kind.name,
        error: error,
      );

  factory ResponseException.handleException({required Response? response}) {
    if (response == null) return empty();
    final error = ApiError.fromResponse(response);
    return ResponseException(
      message: error.message ?? AppText.anUnknownErrorOccurred.tr(),
      error: error,
    );
  }
}
