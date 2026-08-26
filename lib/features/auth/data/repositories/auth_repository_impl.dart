import 'package:dio/dio.dart';
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/error/dio_error_handler.dart';
import 'package:newsbay/core/error/exceptions.dart';
import 'package:newsbay/core/error/failures.dart';
import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:newsbay/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:newsbay/features/auth/domain/entities/user.dart';
import 'package:newsbay/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Result<User>> login({
    required String username,
    required String password,
  }) async {
    try {
      final userModel = await remoteDataSource.login(
        username: username,
        password: password,
      );
      await localDataSource.cacheUser(userModel);
      return Success(userModel);
    } on DioException catch (e) {
      return Err(
        DioErrorHandler.mapToFailure(
          e,
          onBadResponse: (response) {
            if (response?.statusCode == 400) {
              final responseMessage = response?.data is Map
                  ? (response?.data['message'] as String?)
                  : null;
              return InvalidCredentialsFailure(
                message: responseMessage ?? AppStrings.errorInvalidCredentials,
              );
            }
            return ServerFailure(
              statusCode: response?.statusCode,
              message: AppStrings.errorServer,
            );
          },
        ),
      );
    } on CacheException catch (e) {
      return Err(CacheFailure(message: e.message));
    } catch (_) {
      return const Err(ServerFailure(message: AppStrings.errorUnknown));
    }
  }

  @override
  Future<Result<User?>> getCachedUser() async {
    try {
      final cachedUser = await localDataSource.getCachedUser();
      return Success(cachedUser);
    } on CacheException catch (e) {
      return Err(CacheFailure(message: e.message));
    } catch (_) {
      return const Err(ServerFailure(message: AppStrings.errorUnknown));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await localDataSource.clearCache();
      return const Success(null);
    } on CacheException catch (e) {
      return Err(CacheFailure(message: e.message));
    } catch (_) {
      return const Err(ServerFailure(message: AppStrings.errorUnknown));
    }
  }
}
