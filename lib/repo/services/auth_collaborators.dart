import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:news_bay/library.dart';

abstract class SessionStorage {
  Future<void> write({required String key, required String value});
  Future<String?> read({required String key});
  Future<void> delete({required String key});
}

class SecureSessionStorage implements SessionStorage {
  const SecureSessionStorage([
    this._storage = const FlutterSecureStorage(aOptions: AndroidOptions()),
  ]);

  final FlutterSecureStorage _storage;

  @override
  Future<void> write({required String key, required String value}) =>
      _storage.write(key: key, value: value);

  @override
  Future<String?> read({required String key}) => _storage.read(key: key);

  @override
  Future<void> delete({required String key}) => _storage.delete(key: key);
}

abstract class AuthHeaderManager {
  void setAuthToken(String? token);
}

class ApiHelperAuthHeaderManager implements AuthHeaderManager {
  const ApiHelperAuthHeaderManager();

  @override
  void setAuthToken(String? token) => ApiHelper.instance.setAuthToken(token);
}
