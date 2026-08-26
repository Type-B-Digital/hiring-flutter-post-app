import 'package:dio/dio.dart';
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/error/failures.dart';

class DioErrorHandler {
  DioErrorHandler._();

  static Failure mapToFailure(
    DioException e, {
    Failure Function(Response? response)? onBadResponse,
  }) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();

      case DioExceptionType.badResponse:
        if (onBadResponse != null) {
          final customFailure = onBadResponse(e.response);
          return customFailure;
        }
        final statusCode = e.response?.statusCode;
        return ServerFailure(
          statusCode: statusCode,
          message: AppStrings.errorServer,
        );

      case DioExceptionType.cancel:
        return const NetworkFailure(message: 'Request was cancelled.');

      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const ServerFailure(message: AppStrings.errorUnknown);
    }
  }
}
