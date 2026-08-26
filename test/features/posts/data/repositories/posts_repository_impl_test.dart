import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:newsbay/core/error/failures.dart';
import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:newsbay/features/posts/data/models/post_model.dart';
import 'package:newsbay/features/posts/data/repositories/posts_repository_impl.dart';

class MockPostsRemoteDataSource extends Mock implements PostsRemoteDataSource {}

void main() {
  late MockPostsRemoteDataSource mockRemoteDataSource;
  late PostsRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockPostsRemoteDataSource();
    repository = PostsRepositoryImpl(remoteDataSource: mockRemoteDataSource);
  });

  const tPostModel = PostModel(
    id: 1,
    title: 'Test Title',
    body: 'Test Body',
    tags: ['news'],
    reactions: PostReactionsModel(likes: 10, dislikes: 2),
    views: 50,
    userId: 1,
  );

  const tPaginatedPostsModel = PaginatedPostsModel(
    posts: [tPostModel],
    total: 100,
    skip: 0,
    limit: 10,
  );

  group('getPosts', () {
    test('getPosts_whenRemoteSucceeds_returnsSuccessWithPaginatedPosts', () async {
      when(
        () => mockRemoteDataSource.getPosts(skip: 0, limit: 10),
      ).thenAnswer((_) async => tPaginatedPostsModel);

      final result = await repository.getPosts(skip: 0, limit: 10);

      expect(result, isA<Success>());
      expect((result as Success).data, equals(tPaginatedPostsModel));
      verify(() => mockRemoteDataSource.getPosts(skip: 0, limit: 10)).called(1);
    });

    test('getPosts_whenDioConnectionError_returnsNetworkFailure', () async {
      when(
        () => mockRemoteDataSource.getPosts(skip: any(named: 'skip'), limit: any(named: 'limit')),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/posts'),
          type: DioExceptionType.connectionError,
        ),
      );

      final result = await repository.getPosts(skip: 0, limit: 10);

      expect(result, isA<Err>());
      expect((result as Err).failure, isA<NetworkFailure>());
    });

    test('getPosts_whenDio500_returnsServerFailure', () async {
      when(
        () => mockRemoteDataSource.getPosts(skip: any(named: 'skip'), limit: any(named: 'limit')),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/posts'),
          response: Response(
            statusCode: 500,
            requestOptions: RequestOptions(path: '/posts'),
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      final result = await repository.getPosts(skip: 0, limit: 10);

      expect(result, isA<Err>());
      expect((result as Err).failure, isA<ServerFailure>());
    });
  });

  group('searchPosts', () {
    test('searchPosts_whenRemoteSucceeds_returnsSuccessWithPaginatedPosts', () async {
      when(
        () => mockRemoteDataSource.searchPosts(
          query: 'love',
          skip: 0,
          limit: 10,
        ),
      ).thenAnswer((_) async => tPaginatedPostsModel);

      final result = await repository.searchPosts(
        query: 'love',
        skip: 0,
        limit: 10,
      );

      expect(result, isA<Success>());
      expect((result as Success).data, equals(tPaginatedPostsModel));
    });

    test('searchPosts_whenDioError_returnsFailure', () async {
      when(
        () => mockRemoteDataSource.searchPosts(
          query: any(named: 'query'),
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/posts/search'),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      final result = await repository.searchPosts(query: 'love');

      expect(result, isA<Err>());
      expect((result as Err).failure, isA<NetworkFailure>());
    });
  });

  group('getPostDetails', () {
    test('getPostDetails_whenRemoteSucceeds_returnsSuccessWithPost', () async {
      when(
        () => mockRemoteDataSource.getPostDetails(1),
      ).thenAnswer((_) async => tPostModel);

      final result = await repository.getPostDetails(1);

      expect(result, isA<Success>());
      expect((result as Success).data, equals(tPostModel));
    });

    test('getPostDetails_whenDioError_returnsFailure', () async {
      when(
        () => mockRemoteDataSource.getPostDetails(1),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/posts/1'),
          type: DioExceptionType.badResponse,
        ),
      );

      final result = await repository.getPostDetails(1);

      expect(result, isA<Err>());
      expect((result as Err).failure, isA<ServerFailure>());
    });
  });
}
