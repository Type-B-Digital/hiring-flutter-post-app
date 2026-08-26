import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:newsbay/core/constants/app_constants.dart';
import 'package:newsbay/core/network/api_endpoints.dart';
import 'package:newsbay/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:newsbay/features/auth/data/models/user_model.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late AuthRemoteDataSourceImpl dataSource;

  setUp(() {
    mockDio = MockDio();
    dataSource = AuthRemoteDataSourceImpl(dio: mockDio);
  });

  const tUsername = 'emilys';
  const tPassword = 'emilyspass';

  final tUserJson = {
    'id': 1,
    'username': 'emilys',
    'email': 'emilys@dummyjson.com',
    'firstName': 'Emily',
    'lastName': 'Smith',
    'gender': 'female',
    'image': 'https://dummyjson.com/icon/emilys/128',
    'accessToken': 'mock_access_token',
    'refreshToken': 'mock_refresh_token',
  };

  const tUserModel = UserModel(
    id: 1,
    username: 'emilys',
    email: 'emilys@dummyjson.com',
    firstName: 'Emily',
    lastName: 'Smith',
    gender: 'female',
    image: 'https://dummyjson.com/icon/emilys/128',
    accessToken: 'mock_access_token',
    refreshToken: 'mock_refresh_token',
  );

  group('login', () {
    test('login_whenDioReturns200WithValidJson_returnsUserModel', () async {
      when(
        () => mockDio.post(
          ApiEndpoints.login,
          data: {
            'username': tUsername,
            'password': tPassword,
            'expiresInMins': AppConstants.authExpiresInMins,
          },
        ),
      ).thenAnswer(
        (_) async => Response(
          data: tUserJson,
          statusCode: 200,
          requestOptions: RequestOptions(path: ApiEndpoints.login),
        ),
      );

      final result = await dataSource.login(
        username: tUsername,
        password: tPassword,
      );

      expect(result, equals(tUserModel));
      verify(
        () => mockDio.post(
          ApiEndpoints.login,
          data: {
            'username': tUsername,
            'password': tPassword,
            'expiresInMins': AppConstants.authExpiresInMins,
          },
        ),
      ).called(1);
    });

    test('login_whenDioThrowsDioException_rethrowsDioException', () async {
      when(
        () => mockDio.post(
          ApiEndpoints.login,
          data: any(named: 'data'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiEndpoints.login),
          response: Response(
            statusCode: 400,
            requestOptions: RequestOptions(path: ApiEndpoints.login),
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      final call = dataSource.login(
        username: tUsername,
        password: tPassword,
      );

      expect(() => call, throwsA(isA<DioException>()));
    });

    test('login_whenResponseDataIsNotMap_throwsDioException', () async {
      when(
        () => mockDio.post(
          ApiEndpoints.login,
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: 'invalid string data',
          statusCode: 200,
          requestOptions: RequestOptions(path: ApiEndpoints.login),
        ),
      );

      final call = dataSource.login(
        username: tUsername,
        password: tPassword,
      );

      expect(() => call, throwsA(isA<DioException>()));
    });
  });

  group('getCurrentUser', () {
    test('getCurrentUser_whenDioReturns200WithValidJson_returnsUserModel', () async {
      when(
        () => mockDio.get(ApiEndpoints.currentUser),
      ).thenAnswer(
        (_) async => Response(
          data: tUserJson,
          statusCode: 200,
          requestOptions: RequestOptions(path: ApiEndpoints.currentUser),
        ),
      );

      final result = await dataSource.getCurrentUser();

      expect(result, equals(tUserModel));
      verify(() => mockDio.get(ApiEndpoints.currentUser)).called(1);
    });

    test('getCurrentUser_whenDioThrowsDioException_rethrowsDioException', () async {
      when(
        () => mockDio.get(ApiEndpoints.currentUser),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiEndpoints.currentUser),
          type: DioExceptionType.connectionError,
        ),
      );

      final call = dataSource.getCurrentUser();

      expect(() => call, throwsA(isA<DioException>()));
    });

    test('getCurrentUser_whenResponseDataIsNotMap_throwsDioException', () async {
      when(
        () => mockDio.get(ApiEndpoints.currentUser),
      ).thenAnswer(
        (_) async => Response(
          data: 12345,
          statusCode: 200,
          requestOptions: RequestOptions(path: ApiEndpoints.currentUser),
        ),
      );

      final call = dataSource.getCurrentUser();

      expect(() => call, throwsA(isA<DioException>()));
    });
  });
}
