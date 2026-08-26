import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/auth/domain/entities/user.dart';
import 'package:newsbay/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<Result<User>> call({
    required String username,
    required String password,
  }) {
    return repository.login(username: username, password: password);
  }
}
