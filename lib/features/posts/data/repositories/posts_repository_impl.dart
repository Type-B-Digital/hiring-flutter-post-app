import 'package:dio/dio.dart';
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/error/dio_error_handler.dart';
import 'package:newsbay/core/error/failures.dart';
import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:newsbay/features/posts/domain/entities/post.dart';
import 'package:newsbay/features/posts/domain/repositories/posts_repository.dart';

class PostsRepositoryImpl implements PostsRepository {
  final PostsRemoteDataSource remoteDataSource;

  PostsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Result<PaginatedPosts>> getPosts({
    int skip = 0,
    int limit = 10,
  }) async {
    try {
      final result = await remoteDataSource.getPosts(
        skip: skip,
        limit: limit,
      );
      return Success(result);
    } on DioException catch (e) {
      return Err(DioErrorHandler.mapToFailure(e));
    } catch (_) {
      return const Err(ServerFailure(message: AppStrings.errorUnknown));
    }
  }

  @override
  Future<Result<PaginatedPosts>> searchPosts({
    required String query,
    int skip = 0,
    int limit = 10,
  }) async {
    try {
      final result = await remoteDataSource.searchPosts(
        query: query,
        skip: skip,
        limit: limit,
      );
      return Success(result);
    } on DioException catch (e) {
      return Err(DioErrorHandler.mapToFailure(e));
    } catch (_) {
      return const Err(ServerFailure(message: AppStrings.errorUnknown));
    }
  }

  @override
  Future<Result<Post>> getPostDetails(int id) async {
    try {
      final result = await remoteDataSource.getPostDetails(id);
      return Success(result);
    } on DioException catch (e) {
      return Err(DioErrorHandler.mapToFailure(e));
    } catch (_) {
      return const Err(ServerFailure(message: AppStrings.errorUnknown));
    }
  }
}
