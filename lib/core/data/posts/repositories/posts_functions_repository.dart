import '../../../models/posts_model.dart';

abstract class PostsFunctionsRepository {
  Future<PostsResponse> getPosts({required int limit, required int skip});
  Future<PostsResponse> searchPosts({
    required String query,
    required int limit,
    required int skip,
  });
  Future<Post> getPostById(int id);
}
