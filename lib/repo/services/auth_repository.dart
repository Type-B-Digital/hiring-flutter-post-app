import 'package:news_bay/library.dart';

abstract class AuthRepository {
  Future<UserModel> login({required String username, required String password});
}

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<UserModel> login({required String username, required String password}) async {
    final data = await _client.post(
      '/auth/login',
      data: {'username': username, 'password': password, 'expiresInMins': 60},
    );
    return UserModel.fromJson(data as Map<String, dynamic>);
  }
}
