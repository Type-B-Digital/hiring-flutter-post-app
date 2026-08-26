import 'package:flutter_post_app/core/data/auth/apis/auth_local_storage_functions.dart';
import 'package:flutter_post_app/core/models/user_model.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late MockFlutterSecureStorage mockSecureStorage;
  late AuthLocalDataFunctions localDataSource;

  setUp(() {
    mockSecureStorage = MockFlutterSecureStorage();
    localDataSource = AuthLocalDataFunctions(secureStorage: mockSecureStorage);
  });

  group('AuthLocalDataSource', () {
    const tToken = 'jwt_test_token_123';
    const tUser = User(
      id: 1,
      username: 'emilys',
      email: 'emily@json.com',
      firstName: 'Emily',
      lastName: 'Johnson',
      image: '',
    );

    test('saveAuthToken_validToken_writesToSecureStorage', () async {
      when(() => mockSecureStorage.write(key: any(named: 'key'), value: any(named: 'value')))
          .thenAnswer((_) async {});

      await localDataSource.saveAuthToken(tToken);

      verify(() => mockSecureStorage.write(key: 'auth_token', value: tToken)).called(1);
    });

    test('getAuthToken_existingToken_returnsToken', () async {
      when(() => mockSecureStorage.read(key: any(named: 'key')))
          .thenAnswer((_) async => tToken);

      final result = await localDataSource.getAuthToken();

      expect(result, tToken);
    });

    test('saveUser_validUser_writesToSecureStorage', () async {
      when(() => mockSecureStorage.write(key: any(named: 'key'), value: any(named: 'value')))
          .thenAnswer((_) async {});

      await localDataSource.saveUser(tUser);

      verify(() => mockSecureStorage.write(key: 'cached_user', value: any(named: 'value'))).called(1);
    });

    test('clearAuth_deletesStorageKeys', () async {
      when(() => mockSecureStorage.delete(key: any(named: 'key')))
          .thenAnswer((_) async {});

      await localDataSource.clearAuth();

      verify(() => mockSecureStorage.delete(key: 'auth_token')).called(1);
      verify(() => mockSecureStorage.delete(key: 'cached_user')).called(1);
    });
  });
}
