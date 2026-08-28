import 'package:dartz/dartz.dart';
import 'package:news_bay/src/core/domain/entities/user_entity.dart';
import 'package:news_bay/src/core/error/failures.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> login({
    required String username,
    required String password,
  });

  Future<Either<Failure, User?>> restoreSession();

  Future<void> logout();
}
