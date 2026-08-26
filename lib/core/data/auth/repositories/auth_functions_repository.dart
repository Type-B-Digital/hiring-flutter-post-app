import '../../../models/user_model.dart';

abstract class AuthFunctionsRepository {
  Future<User> login({required String username, required String password});
  Future<User?> getCurrentUser();
  Future<String?> getStoredToken();
  Future<void> logout();
}
