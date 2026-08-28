import 'package:dartz/dartz.dart';
import 'package:news_bay/src/core/domain/entities/user_entity.dart';
import 'package:news_bay/src/core/error/exceptions.dart';
import 'package:news_bay/src/core/error/failures.dart';
import 'package:news_bay/src/feature/authentication/data/datasources/auth_local_data_source.dart';
import 'package:news_bay/src/feature/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:news_bay/src/feature/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, User>> login({
    required String username,
    required String password,
  }) async {
    try {
      final loginResponse = await remoteDataSource.login(
        username: username,
        password: password,
      );

      await localDataSource.cacheSession(
        accessToken: loginResponse.accessToken,
        refreshToken: loginResponse.refreshToken,
        userId: loginResponse.user.id,
        username: loginResponse.user.username,
      );
      return Right(loginResponse.user);
    } on UnauthorizedException catch (e) {
      return Left(UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on ParsingException catch (e) {
      return Left(ParsingFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, User?>> restoreSession() async {
    try {
      final hasSession = await localDataSource.hasSession();
      if (!hasSession) return const Right(null);

      final token = await localDataSource.getAccessToken();
      if (token == null || token.isEmpty) return const Right(null);

      final user = await remoteDataSource.getCurrentUser(token);
      return Right(user);
    } on UnauthorizedException {
      await localDataSource.clearSession();
      return const Right(null);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<void> logout() async {
    await localDataSource.clearSession();
  }
}
