import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/error/exceptions.dart';
import 'package:newsbay/core/error/failures.dart';
import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:newsbay/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:newsbay/features/auth/data/models/user_model.dart';
import 'package:newsbay/features/auth/data/repositories/auth_repository_impl.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class FakeUserModel extends Fake implements UserModel {}

void main() {
  late MockAuthRemoteDataSource mockRemoteDataSource;
  late MockAuthLocalDataSource mockLocalDataSource;
  late AuthRepositoryImpl repository;

  const tUsername = 'emilys';
  const tPassword = 'emilyspass';

  const tUserModel = UserModel(
    id: 1,
    username: 'emilys',
    email: 'emilys@dummyjson.com',
    firstName: 'Emily',
    lastName: 'Smith',
    gender: 'female',
    image: 'https://dummyjson.com/icon/emilys/128',
    accessToken: 'mock_token',
    refreshToken: 'mock_refresh',
  );

  setUpAll(() {
    registerFallbackValue(FakeUserModel());
  });

  setUp(() {
    mockRemoteDataSource = MockAuthRemoteDataSource();
    mockLocalDataSource = MockAuthLocalDataSource();
    repository = AuthRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
  });

  group('login', () {
    test('login_whenRemoteSuccess_cachesUserAndReturnsSuccess', () async {
      when(
        () => mockRemoteDataSource.login(
          username: tUsername,
          password: tPassword,
        ),
      ).thenAnswer((_) async => tUserModel);

      when(
        () => mockLocalDataSource.cacheUser(any()),
      ).thenAnswer((_) async {});

      final result = await repository.login(
        username: tUsername,
        password: tPassword,
      );

      expect(result, isA<Success<dynamic>>());
      expect((result as Success).data, equals(tUserModel));
      verify(
        () => mockRemoteDataSource.login(
          username: tUsername,
          password: tPassword,
        ),
      ).called(1);
      verify(() => mockLocalDataSource.cacheUser(tUserModel)).called(1);
    });

    test('login_whenDio400BadCredentials_returnsInvalidCredentialsFailure', () async {
      when(
        () => mockRemoteDataSource.login(
          username: tUsername,
          password: tPassword,
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/auth/login'),
          response: Response(
            statusCode: 400,
            data: {'message': 'Invalid credentials'},
            requestOptions: RequestOptions(path: '/auth/login'),
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      final result = await repository.login(
        username: tUsername,
        password: tPassword,
      );

      expect(result, isA<Err>());
      final failure = (result as Err).failure;
      expect(failure, isA<InvalidCredentialsFailure>());
      expect(failure.message, 'Invalid credentials');
      verifyNever(() => mockLocalDataSource.cacheUser(any()));
    });

    test('login_whenDioConnectionError_returnsNetworkFailure', () async {
      when(
        () => mockRemoteDataSource.login(
          username: tUsername,
          password: tPassword,
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/auth/login'),
          type: DioExceptionType.connectionError,
        ),
      );

      final result = await repository.login(
        username: tUsername,
        password: tPassword,
      );

      expect(result, isA<Err>());
      expect((result as Err).failure, isA<NetworkFailure>());
    });

    test('login_whenDio500ServerError_returnsServerFailure', () async {
      when(
        () => mockRemoteDataSource.login(
          username: tUsername,
          password: tPassword,
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/auth/login'),
          response: Response(
            statusCode: 500,
            requestOptions: RequestOptions(path: '/auth/login'),
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      final result = await repository.login(
        username: tUsername,
        password: tPassword,
      );

      expect(result, isA<Err>());
      expect((result as Err).failure, isA<ServerFailure>());
    });

    test('login_whenCachingThrowsCacheException_returnsCacheFailure', () async {
      when(
        () => mockRemoteDataSource.login(
          username: tUsername,
          password: tPassword,
        ),
      ).thenAnswer((_) async => tUserModel);

      when(
        () => mockLocalDataSource.cacheUser(any()),
      ).thenThrow(const CacheException(message: AppStrings.errorCache));

      final result = await repository.login(
        username: tUsername,
        password: tPassword,
      );

      expect(result, isA<Err>());
      expect((result as Err).failure, isA<CacheFailure>());
    });
  });

  group('getCachedUser', () {
    test('getCachedUser_whenUserExists_returnsSuccessWithUser', () async {
      when(
        () => mockLocalDataSource.getCachedUser(),
      ).thenAnswer((_) async => tUserModel);

      final result = await repository.getCachedUser();

      expect(result, isA<Success<dynamic>>());
      expect((result as Success).data, equals(tUserModel));
    });

    test('getCachedUser_whenNoUser_returnsSuccessWithNull', () async {
      when(
        () => mockLocalDataSource.getCachedUser(),
      ).thenAnswer((_) async => null);

      final result = await repository.getCachedUser();

      expect(result, isA<Success<dynamic>>());
      expect((result as Success).data, isNull);
    });

    test('getCachedUser_whenLocalDataSourceThrows_returnsCacheFailure', () async {
      when(
        () => mockLocalDataSource.getCachedUser(),
      ).thenThrow(const CacheException(message: AppStrings.errorCache));

      final result = await repository.getCachedUser();

      expect(result, isA<Err>());
      expect((result as Err).failure, isA<CacheFailure>());
    });
  });

  group('logout', () {
    test('logout_whenSuccessful_clearsCacheAndReturnsSuccess', () async {
      when(
        () => mockLocalDataSource.clearCache(),
      ).thenAnswer((_) async {});

      final result = await repository.logout();

      expect(result, isA<Success<dynamic>>());
      verify(() => mockLocalDataSource.clearCache()).called(1);
    });

    test('logout_whenClearCacheThrows_returnsCacheFailure', () async {
      when(
        () => mockLocalDataSource.clearCache(),
      ).thenThrow(const CacheException(message: AppStrings.errorCache));

      final result = await repository.logout();

      expect(result, isA<Err>());
      expect((result as Err).failure, isA<CacheFailure>());
    });
  });
}
