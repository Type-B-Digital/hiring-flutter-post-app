import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:newsbay/core/network/api_endpoints.dart';
import 'package:newsbay/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:newsbay/features/posts/data/models/post_model.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late PostsRemoteDataSourceImpl dataSource;

  setUp(() {
    mockDio = MockDio();
    dataSource = PostsRemoteDataSourceImpl(dio: mockDio);
  });

  final tPostJson = {
    'id': 1,
    'title': 'Test Post',
    'body': 'Test Body',
    'tags': ['test'],
    'reactions': {'likes': 10, 'dislikes': 1},
    'views': 100,
    'userId': 5,
  };

  final tPaginatedJson = {
    'posts': [tPostJson],
    'total': 100,
    'skip': 0,
    'limit': 10,
  };

  group('getPosts', () {
    test('getPosts_whenDioReturns200WithValidJson_returnsPaginatedPostsModel', () async {
      when(
        () => mockDio.get(
          ApiEndpoints.posts,
          queryParameters: {'skip': 0, 'limit': 10},
        ),
      ).thenAnswer(
        (_) async => Response(
          data: tPaginatedJson,
          statusCode: 200,
          requestOptions: RequestOptions(path: ApiEndpoints.posts),
        ),
      );

      final result = await dataSource.getPosts(skip: 0, limit: 10);

      expect(result, isA<PaginatedPostsModel>());
      expect(result.posts.length, 1);
      expect(result.total, 100);
      verify(
        () => mockDio.get(
          ApiEndpoints.posts,
          queryParameters: {'skip': 0, 'limit': 10},
        ),
      ).called(1);
    });

    test('getPosts_whenDioThrowsDioException_rethrowsDioException', () async {
      when(
        () => mockDio.get(
          ApiEndpoints.posts,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiEndpoints.posts),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      final call = dataSource.getPosts(skip: 0, limit: 10);

      expect(() => call, throwsA(isA<DioException>()));
    });

    test('getPosts_whenResponseDataIsNotMap_throwsDioException', () async {
      when(
        () => mockDio.get(
          ApiEndpoints.posts,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: 'invalid string',
          statusCode: 200,
          requestOptions: RequestOptions(path: ApiEndpoints.posts),
        ),
      );

      final call = dataSource.getPosts(skip: 0, limit: 10);

      expect(() => call, throwsA(isA<DioException>()));
    });
  });

  group('searchPosts', () {
    test('searchPosts_whenDioReturns200WithValidJson_returnsPaginatedPostsModel', () async {
      when(
        () => mockDio.get(
          ApiEndpoints.searchPosts,
          queryParameters: {'q': 'love', 'skip': 0, 'limit': 10},
        ),
      ).thenAnswer(
        (_) async => Response(
          data: tPaginatedJson,
          statusCode: 200,
          requestOptions: RequestOptions(path: ApiEndpoints.searchPosts),
        ),
      );

      final result = await dataSource.searchPosts(query: 'love', skip: 0, limit: 10);

      expect(result, isA<PaginatedPostsModel>());
      expect(result.posts.first.title, 'Test Post');
      verify(
        () => mockDio.get(
          ApiEndpoints.searchPosts,
          queryParameters: {'q': 'love', 'skip': 0, 'limit': 10},
        ),
      ).called(1);
    });

    test('searchPosts_whenDioThrowsDioException_rethrowsDioException', () async {
      when(
        () => mockDio.get(
          ApiEndpoints.searchPosts,
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiEndpoints.searchPosts),
          type: DioExceptionType.badResponse,
        ),
      );

      final call = dataSource.searchPosts(query: 'love');

      expect(() => call, throwsA(isA<DioException>()));
    });
  });

  group('getPostDetails', () {
    test('getPostDetails_whenDioReturns200WithValidJson_returnsPostModel', () async {
      when(
        () => mockDio.get(ApiEndpoints.postById(1)),
      ).thenAnswer(
        (_) async => Response(
          data: tPostJson,
          statusCode: 200,
          requestOptions: RequestOptions(path: ApiEndpoints.postById(1)),
        ),
      );

      final result = await dataSource.getPostDetails(1);

      expect(result, isA<PostModel>());
      expect(result.id, 1);
      expect(result.title, 'Test Post');
      verify(() => mockDio.get(ApiEndpoints.postById(1))).called(1);
    });

    test('getPostDetails_whenDioThrowsDioException_rethrowsDioException', () async {
      when(
        () => mockDio.get(ApiEndpoints.postById(1)),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: ApiEndpoints.postById(1)),
          type: DioExceptionType.badResponse,
        ),
      );

      final call = dataSource.getPostDetails(1);

      expect(() => call, throwsA(isA<DioException>()));
    });
  });
}
