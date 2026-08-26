import 'package:flutter_post_app/core/data/auth/APIs/auth_api_functions.dart';
import 'package:flutter_post_app/core/data/auth/apis/auth_local_storage_functions.dart';
import 'package:flutter_post_app/core/data/auth/repositories/auth_api_reposotory.dart';
import 'package:flutter_post_app/core/exeptions/exceptions_and_errors.dart';
import 'package:flutter_post_app/core/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthAPIFunctions extends Mock implements AuthAPIFunctions {}
class MockAuthLocalData extends Mock implements AuthLocalData {}

void main() {
  late MockAuthAPIFunctions mockAuthAPIFunctions;
  late MockAuthLocalData mockAuthLocalData;
  late AuthAPIRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const User(
        id: 0,
        username: '',
        email: '',
        firstName: '',
        lastName: '',
        image: '',
      ),
    );
  });

  setUp(() {
    mockAuthAPIFunctions = MockAuthAPIFunctions();
    mockAuthLocalData = MockAuthLocalData();
    repository = AuthAPIRepository(
      authAPIFunctionsData: mockAuthAPIFunctions,
      authLocalData: mockAuthLocalData,
    );
  });

  const tUser = User(
    id: 1,
    username: 'emilys',
    email: 'emily@json.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    image: '',
    token: 'jwt_token_123',
  );

  group('login', () {
    test('login_withValidCredentials_returnsUserAndStoresToken', () async {
      when(
        () => mockAuthAPIFunctions.login(
          username: 'emilys',
          password: 'emilyspass',
        ),
      ).thenAnswer((_) async => tUser);
      when(
        () => mockAuthLocalData.saveAuthToken(any()),
      ).thenAnswer((_) async {});
      when(() => mockAuthLocalData.saveUser(any())).thenAnswer((_) async {});

      final result = await repository.login(
        username: 'emilys',
        password: 'emilyspass',
      );

      expect(result, tUser);
      verify(
        () => mockAuthLocalData.saveAuthToken('jwt_token_123'),
      ).called(1);
      verify(() => mockAuthLocalData.saveUser(tUser)).called(1);
    });

    test('login_onAuthException_throwsAuthFailure', () async {
      when(
        () => mockAuthAPIFunctions.login(
          username: any(named: 'username'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const AuthException('Invalid credentials'));

      final call = repository.login(username: 'emilys', password: 'wrong');

      expect(() => call, throwsA(isA<AuthFailure>()));
    });
  });

  group('logout', () {
    test('logout_clearsAuthLocalDataSource', () async {
      when(() => mockAuthLocalData.clearAuth()).thenAnswer((_) async {});

      await repository.logout();

      verify(() => mockAuthLocalData.clearAuth()).called(1);
    });
  });
}
