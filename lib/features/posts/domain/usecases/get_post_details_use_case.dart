import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/posts/domain/entities/post.dart';
import 'package:newsbay/features/posts/domain/repositories/posts_repository.dart';

class GetPostDetailsUseCase {
  final PostsRepository repository;

  GetPostDetailsUseCase(this.repository);

  Future<Result<Post>> call(int id) {
    return repository.getPostDetails(id);
  }
}
