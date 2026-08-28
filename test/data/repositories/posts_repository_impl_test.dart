import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:news_bay/src/core/error/exceptions.dart';
import 'package:news_bay/src/core/error/failures.dart';
import 'package:news_bay/src/feature/home/data/models/post_model.dart';
import 'package:news_bay/src/feature/home/data/models/posts_response_model.dart';
import 'package:news_bay/src/feature/home/data/repositories/posts_repository_impl.dart';
import '../../helpers/test_helpers.dart';

void main() {
  late PostsRepositoryImpl repository;
  late MockPostsRemoteDataSource remoteDataSource;

  const tPost = PostModel(id: 1, title: 'Title', body: 'Body', userId: 9);

  setUp(() {
    remoteDataSource = MockPostsRemoteDataSource();
    repository = PostsRepositoryImpl(remoteDataSource: remoteDataSource);
  });

  group('getPosts', () {
    test('getPosts_onSuccess_returnsPagedPostsWithHasMoreTrue', () async {
      final response = PostsResponseModel(
        posts: [tPost],
        total: 251,
        skip: 0,
        limit: 1,
      );
      when(() => remoteDataSource.getPosts(skip: 0, limit: 1))
          .thenAnswer((_) async => response);

      final result = await repository.getPosts(skip: 0, limit: 1);

      expect(result.isRight(), true);
      result.fold((_) => fail('expected success'), (page) {
        expect(page.posts.length, 1);
        expect(page.total, 251);
        expect(page.hasMore, true);
      });
    });

    test('getPosts_onLastPage_returnsHasMoreFalse', () async {
      final response = PostsResponseModel(posts: [tPost], total: 1, skip: 0, limit: 10);
      when(() => remoteDataSource.getPosts(skip: 0, limit: 10))
          .thenAnswer((_) async => response);

      final result = await repository.getPosts(skip: 0, limit: 10);

      result.fold((_) => fail('expected success'), (page) {
        expect(page.hasMore, false);
      });
    });

    test('getPosts_onNetworkError_returnsNetworkFailure', () async {
      when(() => remoteDataSource.getPosts(skip: any(named: 'skip'), limit: any(named: 'limit')))
          .thenThrow(NetworkException());

      final result = await repository.getPosts(skip: 0, limit: 10);

      result.fold((failure) => expect(failure, isA<NetworkFailure>()),
          (_) => fail('expected failure'));
    });

    test('getPosts_on4xx5xxError_returnsServerFailure', () async {
      when(() => remoteDataSource.getPosts(skip: any(named: 'skip'), limit: any(named: 'limit')))
          .thenThrow(ServerException('boom', statusCode: 503));

      final result = await repository.getPosts(skip: 0, limit: 10);

      result.fold((failure) {
        expect(failure, isA<ServerFailure>());
        expect((failure as ServerFailure).statusCode, 503);
      }, (_) => fail('expected failure'));
    });

    test('getPosts_onMalformedResponse_returnsParsingFailure', () async {
      when(() => remoteDataSource.getPosts(skip: any(named: 'skip'), limit: any(named: 'limit')))
          .thenThrow(ParsingException());

      final result = await repository.getPosts(skip: 0, limit: 10);

      result.fold((failure) => expect(failure, isA<ParsingFailure>()),
          (_) => fail('expected failure'));
    });
  });

  group('searchPosts', () {
    test('searchPosts_withNoMatches_returnsEmptyPageNotFailure', () async {
      final response = PostsResponseModel(posts: const [], total: 0, skip: 0, limit: 10);
      when(() => remoteDataSource.searchPosts(query: 'zzz', skip: 0, limit: 10))
          .thenAnswer((_) async => response);

      final result = await repository.searchPosts(query: 'zzz', skip: 0, limit: 10);

      expect(result.isRight(), true);
      result.fold((_) => fail('expected success'), (page) {
        expect(page.posts, isEmpty);
        expect(page.hasMore, false);
      });
    });

    test('searchPosts_paginationExhausted_hasMoreIsFalse', () async {
      final response = PostsResponseModel(posts: [tPost], total: 1, skip: 0, limit: 10);
      when(() => remoteDataSource.searchPosts(query: 'made', skip: 0, limit: 10))
          .thenAnswer((_) async => response);

      final result = await repository.searchPosts(query: 'made', skip: 0, limit: 10);

      result.fold((_) => fail('expected success'), (page) => expect(page.hasMore, false));
    });
  });

  group('getPostById', () {
    test('getPostById_onSuccess_returnsPost', () async {
      when(() => remoteDataSource.getPostById(1)).thenAnswer((_) async => tPost);

      final result = await repository.getPostById(1);

      expect(result, const Right(tPost));
    });

    test('getPostById_onNotFound_returnsServerFailure', () async {
      when(() => remoteDataSource.getPostById(999))
          .thenThrow(ServerException('Not found', statusCode: 404));

      final result = await repository.getPostById(999);

      result.fold((failure) => expect(failure, isA<ServerFailure>()),
          (_) => fail('expected failure'));
    });
  });
}
