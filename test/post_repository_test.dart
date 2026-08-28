import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:news_bay/library.dart';

class MockPostRepository extends Mock implements PostRepository {}

PostModel _post(int id) => PostModel(
  id: id,
  icon: '📖',
  postHeading: 'Post $id',
  postContent: 'Content $id',
  publisherName: 'Author $id',
  likes: '1',
  comments: '0',
  publishedAt: DateTime(2026, 1, 1),
  isFeatured: false,
);

void main() {
  late MockPostRepository repository;
  late PostListProvider provider;

  setUp(() {
    repository = MockPostRepository();
    provider = PostListProvider(
      repository: repository,
      pageSize: 2,
      searchDebounce: const Duration(milliseconds: 20),
    );
  });

  tearDown(() => provider.dispose());

  group('loadInitial', () {
    test('loadInitial_onSuccess_setsLoadedStatusAndPosts', () async {
      when(
        () => repository.fetchPosts(limit: 2, skip: 0),
      ).thenAnswer((_) async => PostPage(posts: [_post(1), _post(2)], total: 5, skip: 0, limit: 2));

      await provider.loadInitial();

      expect(provider.status, PostListStatus.loaded);
      expect(provider.posts.map((p) => p.id), [1, 2]);
      expect(provider.total, 5);
      expect(provider.hasMore, isTrue);
      expect(provider.errorMessage, isNull);
    });

    test('loadInitial_emitsLoadingStatusBeforeResolving', () async {
      when(() => repository.fetchPosts(limit: 2, skip: 0)).thenAnswer((_) async {
        expect(provider.status, PostListStatus.loading);
        return PostPage(posts: [_post(1)], total: 1, skip: 0, limit: 2);
      });

      await provider.loadInitial();
    });

    test('loadInitial_onNetworkError_emitsErrorState', () async {
      when(() => repository.fetchPosts(limit: 2, skip: 0)).thenThrow(Exception('network error'));

      await provider.loadInitial();

      expect(provider.status, PostListStatus.error);
      expect(provider.posts, isEmpty);
      expect(provider.errorMessage, isNotNull);
    });

    test('loadInitial_onEmptyResults_setsLoadedWithNoPosts', () async {
      when(
        () => repository.fetchPosts(limit: 2, skip: 0),
      ).thenAnswer((_) async => const PostPage(posts: [], total: 0, skip: 0, limit: 2));

      await provider.loadInitial();

      expect(provider.status, PostListStatus.loaded);
      expect(provider.posts, isEmpty);
      expect(provider.hasMore, isFalse);
    });
  });

  group('loadMore', () {
    test('loadMore_appendsNextPageAndUpdatesTotal', () async {
      when(
        () => repository.fetchPosts(limit: 2, skip: 0),
      ).thenAnswer((_) async => PostPage(posts: [_post(1), _post(2)], total: 3, skip: 0, limit: 2));
      when(
        () => repository.fetchPosts(limit: 2, skip: 2),
      ).thenAnswer((_) async => PostPage(posts: [_post(3)], total: 3, skip: 2, limit: 2));

      await provider.loadInitial();
      await provider.loadMore();

      expect(provider.posts.map((p) => p.id), [1, 2, 3]);
      expect(provider.hasMore, isFalse);
      expect(provider.isLoadingMore, isFalse);
    });

    test('loadMore_whenPaginationExhausted_doesNotCallRepositoryAgain', () async {
      when(
        () => repository.fetchPosts(limit: 2, skip: 0),
      ).thenAnswer((_) async => PostPage(posts: [_post(1)], total: 1, skip: 0, limit: 2));

      await provider.loadInitial();
      await provider.loadMore();

      verifyNever(() => repository.fetchPosts(limit: 2, skip: 1));
      expect(provider.posts.length, 1);
    });

    test('loadMore_onError_keepsExistingPostsAndClearsLoadingFlag', () async {
      when(
        () => repository.fetchPosts(limit: 2, skip: 0),
      ).thenAnswer((_) async => PostPage(posts: [_post(1), _post(2)], total: 4, skip: 0, limit: 2));
      when(() => repository.fetchPosts(limit: 2, skip: 2)).thenThrow(Exception('network error'));

      await provider.loadInitial();
      await provider.loadMore();

      expect(provider.posts.map((p) => p.id), [1, 2]);
      expect(provider.isLoadingMore, isFalse);
    });
  });

  group('search', () {
    test('search_debouncesRepeatedCallsAndOnlyFetchesOnceAfterPauseInTyping', () async {
      when(
        () => repository.fetchPosts(limit: 2, skip: 0),
      ).thenAnswer((_) async => PostPage(posts: [_post(1)], total: 1, skip: 0, limit: 2));
      when(
        () => repository.searchPosts(query: 'flutter', limit: 2, skip: 0),
      ).thenAnswer((_) async => PostPage(posts: [_post(9)], total: 1, skip: 0, limit: 2));

      provider.search('f');
      provider.search('fl');
      provider.search('flutter');

      await Future<void>.delayed(const Duration(milliseconds: 50));

      verify(() => repository.searchPosts(query: 'flutter', limit: 2, skip: 0)).called(1);
      verifyNever(() => repository.searchPosts(query: 'f', limit: 2, skip: 0));
      verifyNever(() => repository.searchPosts(query: 'fl', limit: 2, skip: 0));
      expect(provider.posts.map((p) => p.id), [9]);
    });

    test('clearSearch_resetsQueryAndReloadsUnfilteredPosts', () async {
      when(
        () => repository.searchPosts(query: 'flutter', limit: 2, skip: 0),
      ).thenAnswer((_) async => PostPage(posts: [_post(9)], total: 1, skip: 0, limit: 2));
      when(
        () => repository.fetchPosts(limit: 2, skip: 0),
      ).thenAnswer((_) async => PostPage(posts: [_post(1), _post(2)], total: 2, skip: 0, limit: 2));

      provider.search('flutter');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      provider.clearSearch();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(provider.query, '');
      expect(provider.isSearching, isFalse);
      expect(provider.posts.map((p) => p.id), [1, 2]);
    });
  });
}
