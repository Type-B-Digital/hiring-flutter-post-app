import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:news_bay/src/core/error/failures.dart';
import 'package:news_bay/src/feature/home/domain/entities/paged_post_entity.dart';
import 'package:news_bay/src/feature/home/domain/entities/post_entity.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/posts/posts_bloc.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/posts/posts_event.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/posts/posts_state.dart';
import '../../../helpers/test_helpers.dart';

void main() {
  late MockPostsRepository postsRepository;

  const tPost1 = Post(id: 1, title: 'Post 1', body: 'Body 1', userId: 1);
  const tPost2 = Post(id: 2, title: 'Post 2', body: 'Body 2', userId: 1);

  setUp(() {
    postsRepository = MockPostsRepository();
  });

  PostsBloc buildBloc() => PostsBloc(
    postsRepository: postsRepository,
    pageLimit: 1,
    searchDebounce: const Duration(milliseconds: 20),
  );

  group('PostsRefreshRequested', () {
    blocTest<PostsBloc, PostsState>(
      'fetchPosts_onSuccess_emitsLoadingThenSuccessWithHasMore',
      build: () {
        when(() => postsRepository.getPosts(skip: 0, limit: 1)).thenAnswer(
          (_) async => const Right(
            PagedPosts(posts: [tPost1], total: 2, skip: 0, limit: 1),
          ),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const PostsRefreshRequested()),
      expect: () => [
        const PostsState(status: PostsStatus.loading),
        const PostsState(
          status: PostsStatus.success,
          posts: [tPost1],
          skip: 1,
          total: 2,
          hasMore: true,
        ),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'fetchPosts_onNetworkError_emitsFailureState',
      build: () {
        when(
          () => postsRepository.getPosts(skip: 0, limit: 1),
        ).thenAnswer((_) async => const Left(NetworkFailure('no internet')));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const PostsRefreshRequested()),
      expect: () => [
        const PostsState(status: PostsStatus.loading),
        const PostsState(
          status: PostsStatus.failure,
          errorMessage: 'no internet',
        ),
      ],
    );
  });

  group('PostsNextPageRequested (pagination behavior)', () {
    blocTest<PostsBloc, PostsState>(
      'nextPage_appendsPostsAndAdvancesSkip',
      build: () {
        when(() => postsRepository.getPosts(skip: 0, limit: 1)).thenAnswer(
          (_) async => const Right(
            PagedPosts(posts: [tPost1], total: 2, skip: 0, limit: 1),
          ),
        );
        when(() => postsRepository.getPosts(skip: 1, limit: 1)).thenAnswer(
          (_) async => const Right(
            PagedPosts(posts: [tPost2], total: 2, skip: 1, limit: 1),
          ),
        );
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(const PostsRefreshRequested());
        await Future.delayed(const Duration(milliseconds: 5));
        bloc.add(const PostsNextPageRequested());
      },
      skip: 2,
      expect: () => [
        const PostsState(
          status: PostsStatus.loadingMore,
          posts: [tPost1],
          skip: 1,
          total: 2,
          hasMore: true,
        ),
        const PostsState(
          status: PostsStatus.success,
          posts: [tPost1, tPost2],
          skip: 2,
          total: 2,
          hasMore: false,
        ),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'nextPage_whenPaginationExhausted_doesNothing',
      build: () => buildBloc(),
      seed: () => const PostsState(
        status: PostsStatus.success,
        posts: [tPost1],
        skip: 1,
        total: 1,
        hasMore: false,
      ),
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      expect: () => [],
      verify: (_) => verifyNever(
        () => postsRepository.getPosts(
          skip: any(named: 'skip'),
          limit: any(named: 'limit'),
        ),
      ),
    );
  });

  group('PostsSearchQueryChanged (debounce behavior)', () {
    blocTest<PostsBloc, PostsState>(
      'searchQueryChanged_debouncesRapidKeystrokesToASingleRequest',
      build: () {
        when(
          () => postsRepository.searchPosts(query: 'house', skip: 0, limit: 1),
        ).thenAnswer(
          (_) async => const Right(
            PagedPosts(posts: [tPost1], total: 1, skip: 0, limit: 1),
          ),
        );
        return buildBloc();
      },
      act: (bloc) {
        bloc.add(const PostsSearchQueryChanged('h'));
        bloc.add(const PostsSearchQueryChanged('ho'));
        bloc.add(const PostsSearchQueryChanged('hou'));
        bloc.add(const PostsSearchQueryChanged('hous'));
        bloc.add(const PostsSearchQueryChanged('house'));
      },
      wait: const Duration(milliseconds: 60),
      expect: () => [
        const PostsState(status: PostsStatus.loading, query: 'house'),
        const PostsState(
          status: PostsStatus.success,
          posts: [tPost1],
          skip: 1,
          total: 1,
          hasMore: false,
          query: 'house',
        ),
      ],
      verify: (_) {
        verify(
          () => postsRepository.searchPosts(query: 'house', skip: 0, limit: 1),
        ).called(1);
        verifyNever(
          () => postsRepository.searchPosts(query: 'h', skip: 0, limit: 1),
        );
        verifyNever(
          () => postsRepository.searchPosts(query: 'ho', skip: 0, limit: 1),
        );
        verifyNever(
          () => postsRepository.searchPosts(query: 'hou', skip: 0, limit: 1),
        );
        verifyNever(
          () => postsRepository.searchPosts(query: 'house', skip: 0, limit: 1),
        );
      },
    );

    blocTest<PostsBloc, PostsState>(
      'searchQueryChanged_withNoMatches_emitsSuccessWithEmptyList',
      build: () {
        when(
          () => postsRepository.searchPosts(query: 'zxc', skip: 0, limit: 1),
        ).thenAnswer(
          (_) async =>
              const Right(PagedPosts(posts: [], total: 0, skip: 0, limit: 1)),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const PostsSearchQueryChanged('zxc')),
      wait: const Duration(milliseconds: 40),
      expect: () => [
        const PostsState(status: PostsStatus.loading, query: 'zxc'),
        const PostsState(
          status: PostsStatus.success,
          posts: [],
          skip: 0,
          total: 0,
          hasMore: false,
          query: 'zxc',
        ),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'searchQueryChanged_withEmptyQuery_fallsBackToRegularPosts',
      build: () {
        when(() => postsRepository.getPosts(skip: 0, limit: 1)).thenAnswer(
          (_) async => const Right(
            PagedPosts(posts: [tPost1], total: 1, skip: 0, limit: 1),
          ),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const PostsSearchQueryChanged('')),
      wait: const Duration(milliseconds: 40),
      expect: () => [
        const PostsState(status: PostsStatus.loading),
        const PostsState(
          status: PostsStatus.success,
          posts: [tPost1],
          skip: 1,
          total: 1,
          hasMore: false,
        ),
      ],
      verify: (_) {
        verify(() => postsRepository.getPosts(skip: 0, limit: 1)).called(1);
      },
    );
  });
}
