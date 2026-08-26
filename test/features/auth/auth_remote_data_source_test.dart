import 'dart:convert';
import 'package:flutter_post_app/core/data/auth/APIs/auth_api_functions.dart';
import 'package:flutter_post_app/core/exeptions/exceptions_and_errors.dart';
import 'package:flutter_post_app/core/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late MockHttpClient mockHttpClient;
  late AuthAPIFunctionsData dataSource;
  const baseUrl = 'https://dummyjson.com';

  setUp(() {
    mockHttpClient = MockHttpClient();
    dataSource = AuthAPIFunctionsData(client: mockHttpClient, baseUrl: baseUrl);
    registerFallbackValue(Uri.parse('$baseUrl/auth/login'));
  });

  group('login', () {
    const tUsername = 'emilys';
    const tPassword = 'emilyspass';
    final tLoginResponse = {
      'id': 1,
      'username': 'emilys',
      'email': 'emily@json.com',
      'firstName': 'Emily',
      'lastName': 'Johnson',
      'image': 'https://dummyjson.com/icon/emilys/128',
      'accessToken': 'dummy_jwt_token',
    };

    test('login_withValidCredentials_returnsUserAndToken', () async {
      when(() => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response(jsonEncode(tLoginResponse), 200));

      final result = await dataSource.login(username: tUsername, password: tPassword);

      expect(result, isA<User>());
      expect(result.username, 'emilys');
      expect(result.token, 'dummy_jwt_token');
    });

    test('login_withInvalidCredentials_throwsAuthException', () async {
      when(() => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response(jsonEncode({'message': 'Invalid credentials'}), 400));

      final call = dataSource.login(username: tUsername, password: 'wrong_password');

      expect(() => call, throwsA(isA<AuthException>()));
    });

    test('login_onServerError_throwsServerException', () async {
      when(() => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          )).thenAnswer((_) async => http.Response('Server Error', 500));

      final call = dataSource.login(username: tUsername, password: tPassword);

      expect(() => call, throwsA(isA<ServerException>()));
    });
  });

  group('getCurrentUser', () {
    const tToken = 'valid_token_xyz';
    final tUserResponse = {
      'id': 1,
      'username': 'emilys',
      'email': 'emily@json.com',
      'firstName': 'Emily',
      'lastName': 'Johnson',
      'image': 'https://dummyjson.com/icon/emilys/128',
    };

    test('getCurrentUser_withValidToken_returnsUser', () async {
      when(() => mockHttpClient.get(
            any(),
            headers: any(named: 'headers'),
          )).thenAnswer((_) async => http.Response(jsonEncode(tUserResponse), 200));

      final result = await dataSource.getCurrentUser(tToken);

      expect(result.username, 'emilys');
      expect(result.token, tToken);
    });

    test('getCurrentUser_expiredToken_throwsAuthException', () async {
      when(() => mockHttpClient.get(
            any(),
            headers: any(named: 'headers'),
          )).thenAnswer((_) async => http.Response('Unauthorized', 401));

      final call = dataSource.getCurrentUser(tToken);

      expect(() => call, throwsA(isA<AuthException>()));
    });
  });
}
