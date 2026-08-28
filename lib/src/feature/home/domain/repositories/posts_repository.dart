import 'package:dartz/dartz.dart';
import 'package:news_bay/src/core/error/failures.dart';
import 'package:news_bay/src/feature/home/domain/entities/paged_post_entity.dart';
import 'package:news_bay/src/feature/home/domain/entities/post_entity.dart';

abstract class PostsRepository {
  Future<Either<Failure, PagedPosts>> getPosts({
    required int skip,
    required int limit,
  });

  Future<Either<Failure, PagedPosts>> searchPosts({
    required String query,
    required int skip,
    required int limit,
  });

  Future<Either<Failure, Post>> getPostById(int id);
}
