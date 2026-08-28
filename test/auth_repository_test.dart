import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:news_bay/library.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient client;
  late AuthRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    client = MockApiClient();
    repository = AuthRepositoryImpl(client);
  });

  group('login', () {
    test('login_withValidCredentials_postsToCorrectPathWithExpectedBody', () async {
      when(() => client.post(any(), data: any(named: 'data'))).thenAnswer(
        (_) async => {
          'id': 1,
          'username': 'emilys',
          'email': 'emily.johnson@x.dummyjson.com',
          'firstName': 'Emily',
          'lastName': 'Johnson',
          'gender': 'female',
          'image': 'https://dummyjson.com/icon/emilys/128',
          'accessToken': 'token-abc',
          'refreshToken': 'refresh-abc',
        },
      );

      await repository.login(username: 'emilys', password: 'emilyspass');

      final captured = verify(
        () => client.post(captureAny(), data: captureAny(named: 'data')),
      ).captured;
      expect(captured[0], '/auth/login');
      expect(
        captured[1],
        allOf(
          containsPair('username', 'emilys'),
          containsPair('password', 'emilyspass'),
        ),
      );
    });

    test('login_withValidResponse_mapsResponseToUserModel', () async {
      when(() => client.post(any(), data: any(named: 'data'))).thenAnswer(
        (_) async => {
          'id': 1,
          'username': 'emilys',
          'email': 'emily.johnson@x.dummyjson.com',
          'firstName': 'Emily',
          'lastName': 'Johnson',
          'gender': 'female',
          'image': 'https://dummyjson.com/icon/emilys/128',
          'accessToken': 'token-abc',
          'refreshToken': 'refresh-abc',
        },
      );

      final user = await repository.login(username: 'emilys', password: 'emilyspass');

      expect(user.username, 'emilys');
      expect(user.accessToken, 'token-abc');
      expect(user.refreshToken, 'refresh-abc');
    });

    test('login_onUnauthorized_throwsApiException', () async {
      when(() => client.post(any(), data: any(named: 'data'))).thenThrow(
        ApiException('Invalid credentials', statusCode: 401, type: ApiErrorType.unauthorized),
      );

      expect(
        () => repository.login(username: 'emilys', password: 'wrong'),
        throwsA(isA<ApiException>()),
      );
    });

    test('login_onNetworkFailure_propagatesException', () async {
      when(
        () => client.post(any(), data: any(named: 'data')),
      ).thenThrow(Exception('Socket closed'));

      expect(
        () => repository.login(username: 'emilys', password: 'emilyspass'),
        throwsA(isA<Exception>()),
      );
    });

    test('login_onMalformedResponse_throwsWhenMappingToUserModel', () async {
      // Server returned something that isn't a JSON object.
      when(
        () => client.post(any(), data: any(named: 'data')),
      ).thenAnswer((_) async => 'unexpected-string');

      expect(
        () => repository.login(username: 'emilys', password: 'emilyspass'),
        throwsA(isA<TypeError>()),
      );
    });
  });
}
