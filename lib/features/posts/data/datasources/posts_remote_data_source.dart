import 'package:dio/dio.dart';
import 'package:newsbay/core/network/api_endpoints.dart';
import 'package:newsbay/features/posts/data/models/post_model.dart';

abstract class PostsRemoteDataSource {
  Future<PaginatedPostsModel> getPosts({
    int skip = 0,
    int limit = 10,
  });

  Future<PaginatedPostsModel> searchPosts({
    required String query,
    int skip = 0,
    int limit = 10,
  });

  Future<PostModel> getPostDetails(int id);
}

class PostsRemoteDataSourceImpl implements PostsRemoteDataSource {
  final Dio dio;

  PostsRemoteDataSourceImpl({required this.dio});

  @override
  Future<PaginatedPostsModel> getPosts({
    int skip = 0,
    int limit = 10,
  }) async {
    final response = await dio.get(
      ApiEndpoints.posts,
      queryParameters: {
        'skip': skip,
        'limit': limit,
      },
    );

    if (response.data is Map<String, dynamic>) {
      return PaginatedPostsModel.fromJson(response.data as Map<String, dynamic>);
    }

    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      type: DioExceptionType.badResponse,
    );
  }

  @override
  Future<PaginatedPostsModel> searchPosts({
    required String query,
    int skip = 0,
    int limit = 10,
  }) async {
    final response = await dio.get(
      ApiEndpoints.searchPosts,
      queryParameters: {
        'q': query,
        'skip': skip,
        'limit': limit,
      },
    );

    if (response.data is Map<String, dynamic>) {
      return PaginatedPostsModel.fromJson(response.data as Map<String, dynamic>);
    }

    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      type: DioExceptionType.badResponse,
    );
  }

  @override
  Future<PostModel> getPostDetails(int id) async {
    final response = await dio.get(ApiEndpoints.postById(id));

    if (response.data is Map<String, dynamic>) {
      return PostModel.fromJson(response.data as Map<String, dynamic>);
    }

    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      type: DioExceptionType.badResponse,
    );
  }
}
