import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:newsbay/core/constants/app_constants.dart';
import 'package:newsbay/core/error/exceptions.dart';
import 'package:newsbay/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:newsbay/features/auth/data/models/user_model.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late MockFlutterSecureStorage mockStorage;
  late AuthLocalDataSourceImpl dataSource;

  setUp(() {
    mockStorage = MockFlutterSecureStorage();
    dataSource = AuthLocalDataSourceImpl(storage: mockStorage);
  });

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

  group('cacheUser', () {
    test('cacheUser_withValidUser_writesUserAndTokenToStorage', () async {
      when(
        () => mockStorage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async {});

      await dataSource.cacheUser(tUserModel);

      verify(
        () => mockStorage.write(
          key: AppConstants.cachedUserKey,
          value: jsonEncode(tUserModel.toJson()),
        ),
      ).called(1);

      verify(
        () => mockStorage.write(
          key: AppConstants.tokenKey,
          value: tUserModel.accessToken,
        ),
      ).called(1);
    });

    test('cacheUser_whenStorageThrowsException_throwsCacheException', () async {
      when(
        () => mockStorage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenThrow(Exception('Storage error'));

      final call = dataSource.cacheUser(tUserModel);

      expect(() => call, throwsA(isA<CacheException>()));
    });
  });

  group('getCachedUser', () {
    test('getCachedUser_whenUserExistsInStorage_returnsUserModel', () async {
      final userJson = jsonEncode(tUserModel.toJson());
      when(
        () => mockStorage.read(key: AppConstants.cachedUserKey),
      ).thenAnswer((_) async => userJson);

      final result = await dataSource.getCachedUser();

      expect(result, equals(tUserModel));
      verify(() => mockStorage.read(key: AppConstants.cachedUserKey)).called(1);
    });

    test('getCachedUser_whenNoUserInStorage_returnsNull', () async {
      when(
        () => mockStorage.read(key: AppConstants.cachedUserKey),
      ).thenAnswer((_) async => null);

      final result = await dataSource.getCachedUser();

      expect(result, isNull);
      verify(() => mockStorage.read(key: AppConstants.cachedUserKey)).called(1);
    });

    test('getCachedUser_whenEmptyStringInStorage_returnsNull', () async {
      when(
        () => mockStorage.read(key: AppConstants.cachedUserKey),
      ).thenAnswer((_) async => '');

      final result = await dataSource.getCachedUser();

      expect(result, isNull);
    });

    test('getCachedUser_whenStorageThrowsException_throwsCacheException', () async {
      when(
        () => mockStorage.read(key: AppConstants.cachedUserKey),
      ).thenThrow(Exception('Storage read failure'));

      final call = dataSource.getCachedUser();

      expect(() => call, throwsA(isA<CacheException>()));
    });
  });

  group('clearCache', () {
    test('clearCache_whenCalled_deletesUserAndTokenFromStorage', () async {
      when(
        () => mockStorage.delete(key: any(named: 'key')),
      ).thenAnswer((_) async {});

      await dataSource.clearCache();

      verify(() => mockStorage.delete(key: AppConstants.cachedUserKey)).called(1);
      verify(() => mockStorage.delete(key: AppConstants.tokenKey)).called(1);
    });

    test('clearCache_whenStorageThrowsException_throwsCacheException', () async {
      when(
        () => mockStorage.delete(key: any(named: 'key')),
      ).thenThrow(Exception('Storage delete failure'));

      final call = dataSource.clearCache();

      expect(() => call, throwsA(isA<CacheException>()));
    });
  });
}
