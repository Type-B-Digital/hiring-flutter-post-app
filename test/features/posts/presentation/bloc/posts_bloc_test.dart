import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:newsbay/core/error/failures.dart';
import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/posts/domain/entities/post.dart';
import 'package:newsbay/features/posts/domain/usecases/get_posts_use_case.dart';
import 'package:newsbay/features/posts/domain/usecases/search_posts_use_case.dart';
import 'package:newsbay/features/posts/presentation/bloc/posts_bloc.dart';
import 'package:newsbay/features/posts/presentation/bloc/posts_event.dart';
import 'package:newsbay/features/posts/presentation/bloc/posts_state.dart';

class MockGetPostsUseCase extends Mock implements GetPostsUseCase {}

class MockSearchPostsUseCase extends Mock implements SearchPostsUseCase {}

void main() {
  late MockGetPostsUseCase mockGetPostsUseCase;
  late MockSearchPostsUseCase mockSearchPostsUseCase;

  setUp(() {
    mockGetPostsUseCase = MockGetPostsUseCase();
    mockSearchPostsUseCase = MockSearchPostsUseCase();
  });

  const tPost1 = Post(
    id: 1,
    title: 'Post 1',
    body: 'Body 1',
    tags: ['tech'],
    reactions: PostReactions(likes: 10, dislikes: 1),
    views: 100,
    userId: 1,
  );

  const tPost2 = Post(
    id: 2,
    title: 'Post 2',
    body: 'Body 2',
    tags: ['lifestyle'],
    reactions: PostReactions(likes: 20, dislikes: 2),
    views: 200,
    userId: 2,
  );

  const tInitialPaginated = PaginatedPosts(
    posts: [tPost1],
    total: 20,
    skip: 0,
    limit: 10,
  );

  const tNextPagePaginated = PaginatedPosts(
    posts: [tPost2],
    total: 20,
    skip: 1,
    limit: 10,
  );

  PostsBloc buildBloc() {
    return PostsBloc(
      getPostsUseCase: mockGetPostsUseCase,
      searchPostsUseCase: mockSearchPostsUseCase,
    );
  }

  group('PostsBloc', () {
    test('initialState_isDefaultPostsState', () {
      expect(buildBloc().state, const PostsState());
    });

    group('PostsFetchInitial', () {
      blocTest<PostsBloc, PostsState>(
        'emits_loadingThenSuccess_whenGetPostsSucceeds',
        build: () {
          when(
            () => mockGetPostsUseCase(skip: 0, limit: any(named: 'limit')),
          ).thenAnswer((_) async => const Success(tInitialPaginated));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const PostsFetchInitial()),
        expect: () => const [
          PostsState(status: PostsStatus.loading, searchQuery: ''),
          PostsState(
            status: PostsStatus.success,
            posts: [tPost1],
            hasMore: true,
            isLoadingMore: false,
            searchQuery: '',
          ),
        ],
      );

      blocTest<PostsBloc, PostsState>(
        'emits_loadingThenFailure_whenGetPostsFails',
        build: () {
          when(
            () => mockGetPostsUseCase(skip: 0, limit: any(named: 'limit')),
          ).thenAnswer((_) async => const Err(NetworkFailure()));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const PostsFetchInitial()),
        expect: () => const [
          PostsState(status: PostsStatus.loading, searchQuery: ''),
          PostsState(
            status: PostsStatus.failure,
            searchQuery: '',
            errorMessage: 'No internet connection. Please check your network and try again.',
          ),
        ],
      );
    });

    group('PostsFetchNextPage', () {
      blocTest<PostsBloc, PostsState>(
        'emits_loadingMoreThenSuccessWithAppendedPosts_whenFetchNextPageSucceeds',
        build: () {
          when(
            () => mockGetPostsUseCase(skip: 1, limit: any(named: 'limit')),
          ).thenAnswer((_) async => const Success(tNextPagePaginated));
          return buildBloc();
        },
        seed: () => const PostsState(
          status: PostsStatus.success,
          posts: [tPost1],
          hasMore: true,
          isLoadingMore: false,
        ),
        act: (bloc) => bloc.add(const PostsFetchNextPage()),
        expect: () => const [
          PostsState(
            status: PostsStatus.success,
            posts: [tPost1],
            hasMore: true,
            isLoadingMore: true,
          ),
          PostsState(
            status: PostsStatus.success,
            posts: [tPost1, tPost2],
            hasMore: true,
            isLoadingMore: false,
          ),
        ],
      );

      blocTest<PostsBloc, PostsState>(
        'doesNothing_whenHasMoreIsFalse',
        build: () => buildBloc(),
        seed: () => const PostsState(
          status: PostsStatus.success,
          posts: [tPost1],
          hasMore: false,
        ),
        act: (bloc) => bloc.add(const PostsFetchNextPage()),
        expect: () => <PostsState>[],
      );
    });

    group('PostsSearchRequested', () {
      blocTest<PostsBloc, PostsState>(
        'emits_loadingWithQueryThenSuccess_whenSearchSucceeds',
        build: () {
          when(
            () => mockSearchPostsUseCase(
              query: 'tech',
              skip: 0,
              limit: any(named: 'limit'),
            ),
          ).thenAnswer((_) async => const Success(tInitialPaginated));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const PostsSearchRequested('tech')),
        expect: () => const [
          PostsState(status: PostsStatus.loading, searchQuery: 'tech'),
          PostsState(
            status: PostsStatus.success,
            posts: [tPost1],
            hasMore: true,
            isLoadingMore: false,
            searchQuery: 'tech',
          ),
        ],
      );

      blocTest<PostsBloc, PostsState>(
        'emits_loadingThenInitialPosts_whenSearchQueryIsEmpty',
        build: () {
          when(
            () => mockGetPostsUseCase(skip: 0, limit: any(named: 'limit')),
          ).thenAnswer((_) async => const Success(tInitialPaginated));
          return buildBloc();
        },
        act: (bloc) => bloc.add(const PostsSearchRequested('')),
        expect: () => const [
          PostsState(status: PostsStatus.loading, searchQuery: ''),
          PostsState(
            status: PostsStatus.success,
            posts: [tPost1],
            hasMore: true,
            isLoadingMore: false,
            searchQuery: '',
          ),
        ],
      );
    });

    group('PostsRefreshRequested', () {
      blocTest<PostsBloc, PostsState>(
        'emits_successWithRefreshedPosts_whenRefreshRequested',
        build: () {
          when(
            () => mockGetPostsUseCase(skip: 0, limit: any(named: 'limit')),
          ).thenAnswer((_) async => const Success(tInitialPaginated));
          return buildBloc();
        },
        seed: () => const PostsState(
          status: PostsStatus.success,
          posts: [tPost1, tPost2],
        ),
        act: (bloc) => bloc.add(const PostsRefreshRequested()),
        expect: () => const [
          PostsState(
            status: PostsStatus.success,
            posts: [tPost1],
            hasMore: true,
            isLoadingMore: false,
          ),
        ],
      );
    });
  });
}
