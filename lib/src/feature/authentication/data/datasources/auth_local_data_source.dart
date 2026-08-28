import 'package:news_bay/src/core/error/exceptions.dart';
import 'package:news_bay/src/core/storage/secure_storage_service.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheSession({
    required String accessToken,
    required String refreshToken,
    required int userId,
    required String username,
  });

  Future<String?> getAccessToken();

  Future<bool> hasSession();

  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SecureStorageService storageService;

  AuthLocalDataSourceImpl(this.storageService);

  @override
  Future<void> cacheSession({
    required String accessToken,
    required String refreshToken,
    required int userId,
    required String username,
  }) async {
    try {
      await storageService.saveSession(
        accessToken: accessToken,
        refreshToken: refreshToken,
        userId: userId,
        username: username,
      );
    } catch (e) {
      throw CacheException('Failed to persist session: $e');
    }
  }

  @override
  Future<String?> getAccessToken() async {
    try {
      return await storageService.getAccessToken();
    } catch (e) {
      throw CacheException('Failed to read session: $e');
    }
  }

  @override
  Future<bool> hasSession() async {
    try {
      return await storageService.hasSession();
    } catch (e) {
      throw CacheException('Failed to read session: $e');
    }
  }

  @override
  Future<void> clearSession() async {
    try {
      await storageService.clearSession();
    } catch (e) {
      throw CacheException('Failed to clear session: $e');
    }
  }
}
