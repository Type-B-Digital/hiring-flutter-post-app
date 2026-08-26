import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/posts/domain/entities/post.dart';
import 'package:newsbay/features/posts/domain/repositories/posts_repository.dart';

class GetPostsUseCase {
  final PostsRepository repository;

  GetPostsUseCase(this.repository);

  Future<Result<PaginatedPosts>> call({
    int skip = 0,
    int limit = 10,
  }) {
    return repository.getPosts(skip: skip, limit: limit);
  }
}
