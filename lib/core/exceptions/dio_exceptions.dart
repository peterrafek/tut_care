import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tut_care/api/client/api_error.dart';
import 'package:tut_care/api/client/api_result.dart';
import 'package:tut_care/core/constans/app_text.dart';
import 'package:tut_care/core/exceptions/response_exceptions.dart';

class DioExceptions extends Failure {
  DioExceptions({required super.responseException});

  factory DioExceptions.handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return DioExceptions(
            responseException: ResponseException(
              message: AppText.connectionTimeout.tr(),
              error: const ApiError(kind: ApiErrorKind.timeout),
            ),
          );
        case DioExceptionType.sendTimeout:
          return DioExceptions(
            responseException: ResponseException(
              message: AppText.sendTimeout.tr(),
              error: const ApiError(kind: ApiErrorKind.timeout),
            ),
          );
        case DioExceptionType.receiveTimeout:
          return DioExceptions(
            responseException: ResponseException(
              message: AppText.receiveTimeout.tr(),
              error: const ApiError(kind: ApiErrorKind.timeout),
            ),
          );
        case DioExceptionType.badResponse:
          return _handleBadResponse(error.response);
        case DioExceptionType.cancel:
          return DioExceptions(
            responseException: ResponseException(
              message: AppText.requestCancelled.tr(),
              error: const ApiError(kind: ApiErrorKind.cancelled),
            ),
          );
        case DioExceptionType.unknown:
          if (error.error is FormatException) {
            // The server answered with something that is not JSON.
            return DioExceptions(
              responseException: ResponseException(
                message: AppText.unexpectedErrorOccurred.tr(),
                error: const ApiError(kind: ApiErrorKind.malformed),
              ),
            );
          }
          return DioExceptions(
            responseException: ResponseException(
              message: AppText.networkError.tr(),
              error: const ApiError(kind: ApiErrorKind.network),
            ),
          );
        case DioExceptionType.connectionError:
          return DioExceptions(
            responseException: ResponseException(
              message: AppText.connectionError.tr(),
              error: const ApiError(kind: ApiErrorKind.network),
            ),
          );
        default:
          return DioExceptions(
            responseException: ResponseException(
              message: AppText.unexpectedErrorOccurred.tr(),
              error: const ApiError(kind: ApiErrorKind.unknown),
            ),
          );
      }
    } else {
      return DioExceptions(
        responseException: ResponseException(message: error.toString()),
      );
    }
  }

  static DioExceptions _handleBadResponse(Response? response) {
    return DioExceptions(
      responseException: ResponseException.handleException(response: response),
    );
  }
}
