import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/posts/domain/entities/post.dart';
import 'package:newsbay/features/posts/domain/repositories/posts_repository.dart';

class SearchPostsUseCase {
  final PostsRepository repository;

  SearchPostsUseCase(this.repository);

  Future<Result<PaginatedPosts>> call({
    required String query,
    int skip = 0,
    int limit = 10,
  }) {
    return repository.searchPosts(
      query: query,
      skip: skip,
      limit: limit,
    );
  }
}
