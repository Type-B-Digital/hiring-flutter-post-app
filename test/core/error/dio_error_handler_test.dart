import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/error/dio_error_handler.dart';
import 'package:newsbay/core/error/failures.dart';

void main() {
  group('DioErrorHandler', () {
    test('mapToFailure_onConnectionTimeout_returnsNetworkFailure', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );

      final result = DioErrorHandler.mapToFailure(dioException);

      expect(result, isA<NetworkFailure>());
    });

    test('mapToFailure_onSendTimeout_returnsNetworkFailure', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.sendTimeout,
      );

      final result = DioErrorHandler.mapToFailure(dioException);

      expect(result, isA<NetworkFailure>());
    });

    test('mapToFailure_onReceiveTimeout_returnsNetworkFailure', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.receiveTimeout,
      );

      final result = DioErrorHandler.mapToFailure(dioException);

      expect(result, isA<NetworkFailure>());
    });

    test('mapToFailure_onConnectionError_returnsNetworkFailure', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
      );

      final result = DioErrorHandler.mapToFailure(dioException);

      expect(result, isA<NetworkFailure>());
    });

    test('mapToFailure_onCancel_returnsNetworkFailureWithCancelledMessage', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.cancel,
      );

      final result = DioErrorHandler.mapToFailure(dioException);

      expect(result, isA<NetworkFailure>());
      expect(result.message, equals('Request was cancelled.'));
    });

    test('mapToFailure_onBadCertificate_returnsServerFailure', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badCertificate,
      );

      final result = DioErrorHandler.mapToFailure(dioException);

      expect(result, isA<ServerFailure>());
      expect(result.message, equals(AppStrings.errorUnknown));
    });

    test('mapToFailure_onUnknown_returnsServerFailure', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.unknown,
      );

      final result = DioErrorHandler.mapToFailure(dioException);

      expect(result, isA<ServerFailure>());
      expect(result.message, equals(AppStrings.errorUnknown));
    });

    test('mapToFailure_onBadResponseWithoutCustomHandler_returnsServerFailure', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 500,
        ),
      );

      final result = DioErrorHandler.mapToFailure(dioException);

      expect(result, isA<ServerFailure>());
      expect((result as ServerFailure).statusCode, equals(500));
      expect(result.message, equals(AppStrings.errorServer));
    });

    test('mapToFailure_onBadResponseWithCustomHandler_invokesCustomHandler', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 400,
          data: {'message': 'Invalid credentials'},
        ),
      );

      final result = DioErrorHandler.mapToFailure(
        dioException,
        onBadResponse: (response) => const InvalidCredentialsFailure(
          message: 'Invalid credentials',
        ),
      );

      expect(result, isA<InvalidCredentialsFailure>());
      expect(result.message, equals('Invalid credentials'));
    });
  });
}
