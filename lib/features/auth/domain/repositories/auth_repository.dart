import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  Future<Result<User>> login({
    required String username,
    required String password,
  });

  Future<Result<User?>> getCachedUser();

  Future<Result<void>> logout();
}
