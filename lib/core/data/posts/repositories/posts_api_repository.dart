import 'package:flutter_post_app/core/data/posts/apis/posts_api_functions.dart';
import 'package:flutter_post_app/core/data/posts/repositories/posts_functions_repository.dart';

import '../../../exeptions/exceptions_and_errors.dart';
import '../../../models/posts_model.dart';

class PostsAPIRepository implements PostsFunctionsRepository {
  final PostsAPIFunctions postsAPIFunctions;

  PostsAPIRepository({required this.postsAPIFunctions});

  /// Fetches paginated posts from remote API data source.
  @override
  Future<PostsResponse> getPosts({required int limit, required int skip}) async {
    try {
      return await postsAPIFunctions.getPosts(limit: limit, skip: skip);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  /// Executes search query with pagination parameters.
  @override
  Future<PostsResponse> searchPosts({
    required String query,
    required int limit,
    required int skip,
  }) async {
    try {
      return await postsAPIFunctions.searchPosts(
        query: query,
        limit: limit,
        skip: skip,
      );
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }

  /// Fetches single post detail by its unique ID.
  @override
  Future<Post> getPostById(int id) async {
    try {
      return await postsAPIFunctions.getPostById(id);
    } on ServerException catch (e) {
      throw ServerFailure(message: e.message, statusCode: e.statusCode);
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } catch (e) {
      throw ServerFailure(message: e.toString());
    }
  }
}

