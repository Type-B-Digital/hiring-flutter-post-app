import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/auth/domain/entities/user.dart';
import 'package:newsbay/features/auth/domain/repositories/auth_repository.dart';

class GetCachedUserUseCase {
  final AuthRepository repository;

  GetCachedUserUseCase(this.repository);

  Future<Result<User?>> call() {
    return repository.getCachedUser();
  }
}
