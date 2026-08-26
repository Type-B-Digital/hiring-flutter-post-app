import 'dart:convert';
import 'package:flutter_post_app/core/exeptions/exceptions_and_errors.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../models/user_model.dart';

abstract class AuthLocalData {
  Future<void> saveAuthToken(String token);
  Future<String?> getAuthToken();
  Future<void> saveUser(User user);
  Future<User?> getUser();
  Future<void> clearAuth();
}

class AuthLocalDataFunctions implements AuthLocalData {
  final FlutterSecureStorage secureStorage;

  static const String _keyToken = 'auth_token';
  static const String _keyUser = 'cached_user';

  AuthLocalDataFunctions({required this.secureStorage});

  @override
  Future<void> saveAuthToken(String token) async {
    try {
      await secureStorage.write(key: _keyToken, value: token);
    } catch (e) {
      throw SecureStorageException('Failed to save authentication token: $e');
    }
  }

  @override
  Future<String?> getAuthToken() async {
    try {
      return await secureStorage.read(key: _keyToken);
    } catch (e) {
      throw SecureStorageException('Failed to read authentication token: $e');
    }
  }

  @override
  Future<void> saveUser(User user) async {
    try {
      final jsonStr = jsonEncode(user.toJson());
      await secureStorage.write(key: _keyUser, value: jsonStr);
    } catch (e) {
      throw SecureStorageException('Failed to save user data: $e');
    }
  }

  @override
  Future<User?> getUser() async {
    try {
      final jsonStr = await secureStorage.read(key: _keyUser);
      if (jsonStr == null || jsonStr.isEmpty) return null;
      final Map<String, dynamic> data = jsonDecode(jsonStr);
      return User.fromJson(data);
    } catch (e) {
      throw SecureStorageException('Failed to read cached user data: $e');
    }
  }

  @override
  Future<void> clearAuth() async {
    try {
      await secureStorage.delete(key: _keyToken);
      await secureStorage.delete(key: _keyUser);
    } catch (e) {
      throw SecureStorageException('Failed to clear cached authentication data: $e');
    }
  }
}
