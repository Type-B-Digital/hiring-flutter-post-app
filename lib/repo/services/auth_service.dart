import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:news_bay/library.dart';

class AuthService {
  AuthService({
    SessionStorage? storage,
    AuthRepository? repository,
    AuthHeaderManager? headerManager,
  }) : _storage = storage ?? const SecureSessionStorage(),
       _repository = repository ?? const AuthRepositoryImpl(ApiHelperClient()),
       _headerManager = headerManager ?? const ApiHelperAuthHeaderManager();

  static final AuthService instance = AuthService();

  final SessionStorage _storage;
  final AuthRepository _repository;
  final AuthHeaderManager _headerManager;

  static const _kAccessTokenKey = 'access_token';
  static const _kRefreshTokenKey = 'refresh_token';
  static const _kUserKey = 'auth_user';

  UserModel? _cachedUser;

  Future<UserModel> login({required String username, required String password}) async {
    final user = await _repository.login(username: username, password: password);
    await _persistSession(user);
    _headerManager.setAuthToken(user.accessToken);
    return user;
  }

  Future<UserModel> loginMock({required String username, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final expectedPassword = mockAuthPasswords[username];
    if (expectedPassword == null || expectedPassword != password) {
      throw ApiException(
        'Invalid username or password.',
        statusCode: 401,
        type: ApiErrorType.unauthorized,
      );
    }

    final user = UserModel.fromJson(mockAuthResponses[username]!);
    await _persistSession(user);
    _headerManager.setAuthToken(user.accessToken);
    return user;
  }

  Future<void> _persistSession(UserModel user) async {
    await _storage.write(key: _kAccessTokenKey, value: user.accessToken);
    await _storage.write(key: _kRefreshTokenKey, value: user.refreshToken);
    await _storage.write(key: _kUserKey, value: jsonEncode(user.toJson()));
    _cachedUser = user;
  }

  Future<UserModel?> tryRestoreSession() async {
    try {
      final token = await _storage.read(key: _kAccessTokenKey);
      final rawUser = await _storage.read(key: _kUserKey);
      if (token == null || rawUser == null) return null;

      final user = UserModel.fromJson(jsonDecode(rawUser) as Map<String, dynamic>);
      _cachedUser = user;
      _headerManager.setAuthToken(token);
      return user;
    } catch (e) {
      debugPrint('tryRestoreSession failed: $e');
      await logout();
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: _kAccessTokenKey);
    return token != null && token.isNotEmpty;
  }

  UserModel? get currentUser => _cachedUser;

  Future<void> logout() async {
    await _storage.delete(key: _kAccessTokenKey);
    await _storage.delete(key: _kRefreshTokenKey);
    await _storage.delete(key: _kUserKey);
    _cachedUser = null;
    _headerManager.setAuthToken(null);
  }
}
