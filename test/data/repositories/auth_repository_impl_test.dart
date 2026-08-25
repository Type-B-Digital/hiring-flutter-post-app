import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:news_bay/src/core/data/models/login_response_model.dart';
import 'package:news_bay/src/core/data/models/user_model.dart';
import 'package:news_bay/src/core/error/exceptions.dart';
import 'package:news_bay/src/core/error/failures.dart';
import 'package:news_bay/src/feature/authentication/data/repositories/auth_repository_impl.dart';

import '../../helpers/test_helpers.dart';

void main() {
  late AuthRepositoryImpl repository;
  late MockAuthRemoteDataSource remoteDataSource;
  late MockAuthLocalDataSource localDataSource;

  const tUserModel = UserModel(
    id: 1,
    username: 'emilys',
    email: 'e@x.com',
    firstName: 'Emily',
    lastName: 'Johnson',
  );

  setUp(() {
    remoteDataSource = MockAuthRemoteDataSource();
    localDataSource = MockAuthLocalDataSource();
    repository = AuthRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
    );
  });

  group('login', () {
    final tLoginResponse = LoginResponseModel(
      user: tUserModel,
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
    );

    test('login_withValidCredentials_returnsUserAndStoresToken', () async {
      when(() => remoteDataSource.login(username: 'emilys', password: 'emilyspass'))
          .thenAnswer((_) async => tLoginResponse);
      when(() => localDataSource.cacheSession(
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
            userId: any(named: 'userId'),
            username: any(named: 'username'),
          )).thenAnswer((_) async {});

      final result = await repository.login(username: 'emilys', password: 'emilyspass');

      expect(result, Right(tUserModel));
      verify(() => localDataSource.cacheSession(
            accessToken: 'access-token',
            refreshToken: 'refresh-token',
            userId: 1,
            username: 'emilys',
          )).called(1);
    });

    test('login_withInvalidCredentials_returnsUnauthorizedFailure', () async {
      when(() => remoteDataSource.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          )).thenThrow(UnauthorizedException('Invalid credentials'));

      final result = await repository.login(username: 'emilys', password: 'wrong');

      expect(result, isA<Left>());
      result.fold(
        (failure) => expect(failure, isA<UnauthorizedFailure>()),
        (_) => fail('expected a failure'),
      );
      verifyNever(() => localDataSource.cacheSession(
            accessToken: any(named: 'accessToken'),
            refreshToken: any(named: 'refreshToken'),
            userId: any(named: 'userId'),
            username: any(named: 'username'),
          ));
    });

    test('login_onNetworkFailure_returnsNetworkFailure', () async {
      when(() => remoteDataSource.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          )).thenThrow(NetworkException());

      final result = await repository.login(username: 'emilys', password: 'emilyspass');

      result.fold(
        (failure) => expect(failure, isA<NetworkFailure>()),
        (_) => fail('expected a failure'),
      );
    });

    test('login_onServerError_returnsServerFailure', () async {
      when(() => remoteDataSource.login(
            username: any(named: 'username'),
            password: any(named: 'password'),
          )).thenThrow(ServerException('Internal error', statusCode: 500));

      final result = await repository.login(username: 'emilys', password: 'emilyspass');

      result.fold(
        (failure) {
          expect(failure, isA<ServerFailure>());
          expect((failure as ServerFailure).statusCode, 500);
        },
        (_) => fail('expected a failure'),
      );
    });
  });

  group('restoreSession', () {
    test('restoreSession_withNoStoredSession_returnsNullUser', () async {
      when(() => localDataSource.hasSession()).thenAnswer((_) async => false);

      final result = await repository.restoreSession();

      expect(result, const Right(null));
      verifyNever(() => remoteDataSource.getCurrentUser(any()));
    });

    test('restoreSession_withValidStoredSession_returnsUser', () async {
      when(() => localDataSource.hasSession()).thenAnswer((_) async => true);
      when(() => localDataSource.getAccessToken()).thenAnswer((_) async => 'token');
      when(() => remoteDataSource.getCurrentUser('token'))
          .thenAnswer((_) async => tUserModel);

      final result = await repository.restoreSession();

      expect(result, Right<Failure, dynamic>(tUserModel));
    });

    test('restoreSession_withExpiredToken_clearsSessionAndReturnsNull', () async {
      when(() => localDataSource.hasSession()).thenAnswer((_) async => true);
      when(() => localDataSource.getAccessToken()).thenAnswer((_) async => 'expired token');
      when(() => remoteDataSource.getCurrentUser('expired token'))
          .thenThrow(UnauthorizedException());
      when(() => localDataSource.clearSession()).thenAnswer((_) async {});

      final result = await repository.restoreSession();

      expect(result, const Right(null));
      verify(() => localDataSource.clearSession()).called(1);
    });
  });

  group('logout', () {
    test('logout_clearsLocalSession', () async {
      when(() => localDataSource.clearSession()).thenAnswer((_) async {});

      await repository.logout();

      verify(() => localDataSource.clearSession()).called(1);
    });
  });
}
