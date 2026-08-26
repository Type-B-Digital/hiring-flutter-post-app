import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:newsbay/core/constants/app_constants.dart';
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/error/exceptions.dart';
import 'package:newsbay/features/auth/data/models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();
  Future<void> clearCache();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage storage;

  AuthLocalDataSourceImpl({required this.storage});

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      final userJson = jsonEncode(user.toJson());
      await Future.wait([
        storage.write(key: AppConstants.cachedUserKey, value: userJson),
        storage.write(key: AppConstants.tokenKey, value: user.accessToken),
      ]);
    } catch (_) {
      throw const CacheException(message: AppStrings.errorCache);
    }
  }

  @override
  Future<UserModel?> getCachedUser() async {
    try {
      final userJson = await storage.read(key: AppConstants.cachedUserKey);
      if (userJson == null || userJson.isEmpty) {
        return null;
      }
      final jsonMap = jsonDecode(userJson) as Map<String, dynamic>;
      return UserModel.fromJson(jsonMap);
    } catch (_) {
      throw const CacheException(message: AppStrings.errorCache);
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await Future.wait([
        storage.delete(key: AppConstants.cachedUserKey),
        storage.delete(key: AppConstants.tokenKey),
      ]);
    } catch (_) {
      throw const CacheException(message: AppStrings.errorCache);
    }
  }
}
