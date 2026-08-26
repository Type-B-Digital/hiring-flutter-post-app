import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/posts/domain/entities/post.dart';

abstract class PostsRepository {
  Future<Result<PaginatedPosts>> getPosts({
    int skip = 0,
    int limit = 10,
  });

  Future<Result<PaginatedPosts>> searchPosts({
    required String query,
    int skip = 0,
    int limit = 10,
  });

  Future<Result<Post>> getPostDetails(int id);
}
