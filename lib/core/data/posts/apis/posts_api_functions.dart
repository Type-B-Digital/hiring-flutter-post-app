import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../exeptions/exceptions_and_errors.dart';
import '../../../models/posts_model.dart';

abstract class PostsAPIFunctions {
  Future<PostsResponse> getPosts({required int limit, required int skip});
  Future<PostsResponse> searchPosts({
    required String query,
    required int limit,
    required int skip,
  });
  Future<Post> getPostById(int id);
}

class PostsAPIFunctionsData implements PostsAPIFunctions {
  final http.Client client;
  final String baseUrl;

  PostsAPIFunctionsData({required this.client, required this.baseUrl});

  @override
  Future<PostsResponse> getPosts({required int limit, required int skip}) async {
    final url = Uri.parse('$baseUrl/posts?limit=$limit&skip=$skip');
    try {
      final response = await client.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return PostsResponse.fromJson(data);
      } else {
        throw ServerException(
          message: 'Failed to fetch posts',
          statusCode: response.statusCode,
        );
      }
    } on ServerException {
      rethrow;
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }

  @override
  Future<PostsResponse> searchPosts({
    required String query,
    required int limit,
    required int skip,
  }) async {
    final encodedQuery = Uri.encodeComponent(query);
    final url = Uri.parse('$baseUrl/posts/search?q=$encodedQuery&limit=$limit&skip=$skip');
    try {
      final response = await client.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return PostsResponse.fromJson(data);
      } else {
        throw ServerException(
          message: 'Failed to search posts',
          statusCode: response.statusCode,
        );
      }
    } on ServerException {
      rethrow;
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }

  @override
  Future<Post> getPostById(int id) async {
    final url = Uri.parse('$baseUrl/posts/$id');
    try {
      final response = await client.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Post.fromJson(data);
      } else if (response.statusCode == 404) {
        throw const ServerException(message: 'Post not found', statusCode: 404);
      } else {
        throw ServerException(
          message: 'Failed to fetch post detail',
          statusCode: response.statusCode,
        );
      }
    } on ServerException {
      rethrow;
    } catch (e) {
      throw NetworkException(e.toString());
    }
  }
}
