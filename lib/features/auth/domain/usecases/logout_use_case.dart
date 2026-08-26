import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/auth/domain/repositories/auth_repository.dart';

class LogoutUseCase {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  Future<Result<void>> call() {
    return repository.logout();
  }
}
