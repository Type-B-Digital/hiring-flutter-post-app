import 'package:flutter_post_app/core/data/posts/apis/posts_api_functions.dart';
import 'package:flutter_post_app/core/data/posts/repositories/posts_api_repository.dart';
import 'package:flutter_post_app/core/exeptions/exceptions_and_errors.dart';
import 'package:flutter_post_app/core/models/posts_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPostsAPIFunctions extends Mock implements PostsAPIFunctions {}

void main() {
  late MockPostsAPIFunctions mockRemoteDataSource;
  late PostsAPIRepository repository;

  setUp(() {
    mockRemoteDataSource = MockPostsAPIFunctions();
    repository = PostsAPIRepository(postsAPIFunctions: mockRemoteDataSource);
  });

  const tPostsResponse = PostsResponse(
    posts: [
      Post(
        id: 1,
        title: 'Title',
        body: 'Body',
        tags: [],
        likes: 5,
        dislikes: 0,
        views: 10,
        userId: 1,
      ),
    ],
    total: 1,
    skip: 0,
    limit: 10,
  );

  group('getPosts', () {
    test('getPosts_successfulDataSourceCall_returnsPostsResponse', () async {
      when(() => mockRemoteDataSource.getPosts(limit: 10, skip: 0))
          .thenAnswer((_) async => tPostsResponse);

      final result = await repository.getPosts(limit: 10, skip: 0);

      expect(result, tPostsResponse);
      verify(() => mockRemoteDataSource.getPosts(limit: 10, skip: 0)).called(1);
    });

    test('getPosts_serverException_throwsServerFailure', () async {
      when(() => mockRemoteDataSource.getPosts(limit: 10, skip: 0))
          .thenThrow(const ServerException(message: 'Server Error', statusCode: 500));

      final call = repository.getPosts(limit: 10, skip: 0);

      expect(() => call, throwsA(isA<ServerFailure>()));
    });
  });

  group('searchPosts', () {
    test('searchPosts_validQuery_returnsMatchingPosts', () async {
      when(() => mockRemoteDataSource.searchPosts(query: 'test', limit: 10, skip: 0))
          .thenAnswer((_) async => tPostsResponse);

      final result = await repository.searchPosts(query: 'test', limit: 10, skip: 0);

      expect(result, tPostsResponse);
    });
  });
}
