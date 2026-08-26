
import '../../../exeptions/exceptions_and_errors.dart';
import '../../../models/user_model.dart';
import '../APIs/auth_api_functions.dart';
import '../apis/auth_local_storage_functions.dart';
import 'auth_functions_repository.dart';

class AuthAPIRepository implements AuthFunctionsRepository {
  final AuthAPIFunctions authAPIFunctionsData;
  final AuthLocalData authLocalData;

  AuthAPIRepository({
    required this.authAPIFunctionsData,
    required this.authLocalData,
  });

  @override
  Future<User> login({required String username, required String password}) async {
    try {
      final user = await authAPIFunctionsData.login(username: username, password: password);

      if (user.token != null && user.token!.isNotEmpty) {
        await authLocalData.saveAuthToken(user.token!);
      }
      await authLocalData.saveUser(user);
      return user;
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } catch (e) {
      throw AuthFailure('Login failed: ${e.toString()}');
    }
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      final token = await authLocalData.getAuthToken();
      if (token == null || token.isEmpty) return null;

      try {
        final user = await authAPIFunctionsData.getCurrentUser(token);
        await authLocalData.saveUser(user);
        return user;
      } catch (_) {
        final cachedUser = await authLocalData.getUser();
        if (cachedUser != null) return cachedUser;
        rethrow;
      }
    } on AuthException catch (e) {
      await authLocalData.clearAuth();
      throw AuthFailure(e.message);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      final cachedUser = await authLocalData.getUser();
      if (cachedUser != null) return cachedUser;
      throw NetworkFailure(e.message);
    } catch (e) {
      return await authLocalData.getUser();
    }
  }

  @override
  Future<String?> getStoredToken() async {
    try {
      return await authLocalData.getAuthToken();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await authLocalData.clearAuth();
    } catch (e) {
      throw CacheFailure(e.toString());
    }
  }
}

