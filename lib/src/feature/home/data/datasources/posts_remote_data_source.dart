import 'package:dio/dio.dart';
import 'package:news_bay/src/core/error/exceptions.dart';
import 'package:news_bay/src/core/network/api_client.dart';
import 'package:news_bay/src/feature/home/data/models/post_model.dart';
import 'package:news_bay/src/feature/home/data/models/posts_response_model.dart';

abstract class PostsRemoteDataSource {
  Future<PostsResponseModel> getPosts({required int skip, required int limit});

  Future<PostsResponseModel> searchPosts({
    required String query,
    required int skip,
    required int limit,
  });

  Future<PostModel> getPostById(int id);
}

class PostsRemoteDataSourceImpl implements PostsRemoteDataSource {
  final ApiClient apiClient;

  PostsRemoteDataSourceImpl(this.apiClient);

  @override
  Future<PostsResponseModel> getPosts({
    required int skip,
    required int limit,
  }) async {
    try {
      final response = await apiClient.dio.get(
        '/posts',
        queryParameters: {'limit': limit, 'skip': skip},
      );
      return PostsResponseModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  @override
  Future<PostsResponseModel> searchPosts({
    required String query,
    required int skip,
    required int limit,
  }) async {
    try {
      final response = await apiClient.dio.get(
        '/posts/search',
        queryParameters: {'q': query, 'limit': limit, 'skip': skip},
      );
      return PostsResponseModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  @override
  Future<PostModel> getPostById(int id) async {
    try {
      final response = await apiClient.dio.get('/posts/$id');
      return PostModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Exception _mapDioException(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return NetworkException();
    }
    final statusCode = e.response?.statusCode;
    if (statusCode == 401) {
      return UnauthorizedException();
    }
    if (statusCode != null) {
      return ServerException(
        'Server error ($statusCode).',
        statusCode: statusCode,
      );
    }
    return ServerException(e.message ?? 'Unknown network error.');
  }
}
