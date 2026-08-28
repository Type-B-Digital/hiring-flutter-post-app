import 'package:news_bay/library.dart';

/// In-memory stand-in for SessionStorage. Lets tests assert on exactly what
/// was persisted/cleared without touching real secure storage.
class FakeSessionStorage implements SessionStorage {
  final Map<String, String> store = {};

  @override
  Future<void> write({required String key, required String value}) async {
    store[key] = value;
  }

  @override
  Future<String?> read({required String key}) async => store[key];

  @override
  Future<void> delete({required String key}) async {
    store.remove(key);
  }
}

/// Records the last token AuthService set, without touching the real
/// ApiHelper singleton.
class FakeAuthHeaderManager implements AuthHeaderManager {
  String? lastToken;
  int callCount = 0;

  @override
  void setAuthToken(String? token) {
    lastToken = token;
    callCount++;
  }
}
