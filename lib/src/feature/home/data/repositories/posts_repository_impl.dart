import 'package:dartz/dartz.dart';
import 'package:news_bay/src/core/error/exceptions.dart';
import 'package:news_bay/src/core/error/failures.dart';
import 'package:news_bay/src/feature/home/data/datasources/posts_remote_data_source.dart';
import 'package:news_bay/src/feature/home/domain/entities/paged_post_entity.dart';
import 'package:news_bay/src/feature/home/domain/entities/post_entity.dart';
import 'package:news_bay/src/feature/home/domain/repositories/posts_repository.dart';

class PostsRepositoryImpl implements PostsRepository {
  final PostsRemoteDataSource remoteDataSource;

  PostsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, PagedPosts>> getPosts({
    required int skip,
    required int limit,
  }) async {
    try {
      final response = await remoteDataSource.getPosts(
        skip: skip,
        limit: limit,
      );
      return Right(
        PagedPosts(
          posts: response.posts,
          total: response.total,
          skip: response.skip,
          limit: response.limit,
        ),
      );
    } catch (e) {
      return Left(_mapException(e));
    }
  }

  @override
  Future<Either<Failure, PagedPosts>> searchPosts({
    required String query,
    required int skip,
    required int limit,
  }) async {
    try {
      final response = await remoteDataSource.searchPosts(
        query: query,
        skip: skip,
        limit: limit,
      );
      return Right(
        PagedPosts(
          posts: response.posts,
          total: response.total,
          skip: response.skip,
          limit: response.limit,
        ),
      );
    } catch (e) {
      return Left(_mapException(e));
    }
  }

  @override
  Future<Either<Failure, Post>> getPostById(int id) async {
    try {
      final post = await remoteDataSource.getPostById(id);
      return Right(post);
    } catch (e) {
      return Left(_mapException(e));
    }
  }

  Failure _mapException(Object e) {
    if (e is NetworkException) return NetworkFailure(e.message);
    if (e is UnauthorizedException) return UnauthorizedFailure(e.message);
    if (e is ServerException) {
      return ServerFailure(e.message, statusCode: e.statusCode);
    }
    if (e is ParsingException) return ParsingFailure(e.message);
    return const UnknownFailure();
  }
}
