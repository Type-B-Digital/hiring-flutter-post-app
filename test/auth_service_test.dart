import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:news_bay/library.dart';

import '../support/fakes.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late FakeSessionStorage storage;
  late FakeAuthHeaderManager headerManager;
  late MockAuthRepository repository;
  late AuthService authService;

  final testUser = UserModel(
    id: 1,
    username: 'emilys',
    email: 'emily.johnson@x.dummyjson.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    gender: 'female',
    image: 'https://dummyjson.com/icon/emilys/128',
    accessToken: 'access-123',
    refreshToken: 'refresh-123',
  );

  setUp(() {
    storage = FakeSessionStorage();
    headerManager = FakeAuthHeaderManager();
    repository = MockAuthRepository();
    authService = AuthService(
      storage: storage,
      repository: repository,
      headerManager: headerManager,
    );
  });

  group('login', () {
    test('login_withValidCredentials_returnsUserAndStoresToken', () async {
      when(
        () => repository.login(username: 'emilys', password: 'emilyspass'),
      ).thenAnswer((_) async => testUser);

      final result = await authService.login(username: 'emilys', password: 'emilyspass');

      expect(result, testUser);
      expect(storage.store['access_token'], 'access-123');
      expect(storage.store['refresh_token'], 'refresh-123');
      expect(authService.currentUser, testUser);
      expect(headerManager.lastToken, 'access-123');
    });

    test('login_withInvalidCredentials_throwsAndDoesNotStoreToken', () async {
      when(() => repository.login(username: 'emilys', password: 'wrong')).thenThrow(
        ApiException(
          'Invalid username or password.',
          statusCode: 401,
          type: ApiErrorType.unauthorized,
        ),
      );

      expect(
        () => authService.login(username: 'emilys', password: 'wrong'),
        throwsA(isA<ApiException>()),
      );
      await Future<void>.delayed(Duration.zero);

      expect(storage.store.containsKey('access_token'), isFalse);
      expect(authService.currentUser, isNull);
      expect(headerManager.callCount, 0);
    });
  });

  group('loginMock', () {
    test('loginMock_withValidCredentials_returnsUserAndStoresToken', () async {
      final result = await authService.loginMock(username: 'emilys', password: 'emilyspass');

      expect(result.username, 'emilys');
      expect(storage.store['access_token'], 'mock.access.token.emilys');
      expect(authService.currentUser?.username, 'emilys');
    });

    test('loginMock_withInvalidPassword_throwsApiExceptionAndDoesNotStoreToken', () async {
      expect(
        () => authService.loginMock(username: 'emilys', password: 'wrongpass'),
        throwsA(isA<ApiException>()),
      );
      await Future<void>.delayed(const Duration(milliseconds: 700));

      expect(storage.store.containsKey('access_token'), isFalse);
    });

    test('loginMock_withUnknownUsername_throwsApiException', () async {
      expect(
        () => authService.loginMock(username: 'nobody', password: 'whatever'),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('logout', () {
    test('logout_clearsStoredSessionAndCachedUser', () async {
      when(
        () => repository.login(username: 'emilys', password: 'emilyspass'),
      ).thenAnswer((_) async => testUser);
      await authService.login(username: 'emilys', password: 'emilyspass');

      await authService.logout();

      expect(storage.store, isEmpty);
      expect(authService.currentUser, isNull);
      expect(headerManager.lastToken, isNull);
    });
  });

  group('tryRestoreSession', () {
    test('tryRestoreSession_withStoredSession_returnsUser', () async {
      storage.store['access_token'] = 'access-123';
      storage.store['auth_user'] =
          '{"id":1,"username":"emilys","email":"e@x.com","firstName":"Emily","lastName":"Johnson","gender":"female","image":"","accessToken":"access-123","refreshToken":"refresh-123"}';

      final result = await authService.tryRestoreSession();

      expect(result, isNotNull);
      expect(result!.username, 'emilys');
      expect(authService.currentUser, isNotNull);
      expect(headerManager.lastToken, 'access-123');
    });

    test('tryRestoreSession_withNoStoredSession_returnsNull', () async {
      final result = await authService.tryRestoreSession();

      expect(result, isNull);
      expect(authService.currentUser, isNull);
    });

    test('tryRestoreSession_withCorruptedStoredUser_clearsSessionAndReturnsNull', () async {
      storage.store['access_token'] = 'access-123';
      storage.store['auth_user'] = 'not-valid-json';

      final result = await authService.tryRestoreSession();

      expect(result, isNull);
      expect(storage.store, isEmpty, reason: 'corrupted session should trigger logout');
    });
  });

  group('isLoggedIn', () {
    test('isLoggedIn_withStoredToken_returnsTrue', () async {
      storage.store['access_token'] = 'access-123';
      expect(await authService.isLoggedIn(), isTrue);
    });

    test('isLoggedIn_withNoStoredToken_returnsFalse', () async {
      expect(await authService.isLoggedIn(), isFalse);
    });

    test('isLoggedIn_withEmptyStoredToken_returnsFalse', () async {
      storage.store['access_token'] = '';
      expect(await authService.isLoggedIn(), isFalse);
    });
  });
}
