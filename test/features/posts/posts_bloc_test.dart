import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_post_app/core/blocs/posts_bloc/posts_bloc.dart';
import 'package:flutter_post_app/core/blocs/posts_bloc/posts_event.dart';
import 'package:flutter_post_app/core/blocs/posts_bloc/posts_state.dart';
import 'package:flutter_post_app/core/data/posts/repositories/posts_functions_repository.dart';
import 'package:flutter_post_app/core/exeptions/exceptions_and_errors.dart';
import 'package:flutter_post_app/core/models/posts_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPostsRepository extends Mock implements PostsFunctionsRepository {}

void main() {
  late MockPostsRepository mockPostsRepository;
  late PostsBloc postsBloc;

  setUp(() {
    mockPostsRepository = MockPostsRepository();
    postsBloc = PostsBloc(
      postsRepository: mockPostsRepository,
      limit: 10,
      debounceMs: 50,
    );
  });

  tearDown(() {
    postsBloc.close();
  });

  const tPost = Post(
    id: 1,
    title: 'Test Title',
    body: 'Test Body',
    tags: ['test'],
    likes: 10,
    dislikes: 1,
    views: 100,
    userId: 1,
  );

  const tPostsResponse = PostsResponse(
    posts: [tPost],
    total: 1,
    skip: 0,
    limit: 10,
  );

  group('PostsBloc', () {
    test('initialState_hasInitialStatus', () {
      expect(postsBloc.state.status, equals(PostsStatus.initial));
    });

    blocTest<PostsBloc, PostsState>(
      'postsFetchRequested_success_emitsSuccessStateWithPosts',
      build: () {
        when(() => mockPostsRepository.getPosts(limit: 10, skip: 0))
            .thenAnswer((_) async => tPostsResponse);
        return postsBloc;
      },
      act: (bloc) => bloc.add(PostsFetchRequested()),
      expect: () => [
        const PostsState(status: PostsStatus.loading),
        const PostsState(
          status: PostsStatus.success,
          posts: [tPost],
          hasReachedMax: true,
        ),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'postsFetchRequested_failure_emitsFailureStateWithErrorMessage',
      build: () {
        when(() => mockPostsRepository.getPosts(limit: 10, skip: 0))
            .thenThrow(const ServerFailure(message: 'Server error'));
        return postsBloc;
      },
      act: (bloc) => bloc.add(PostsFetchRequested()),
      expect: () => [
        const PostsState(status: PostsStatus.loading),
        const PostsState(
          status: PostsStatus.failure,
          errorMessage: 'Server error',
        ),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'postsSearchQueryChanged_debouncesAndSearchesPosts',
      build: () {
        when(() => mockPostsRepository.searchPosts(query: 'test', limit: 10, skip: 0))
            .thenAnswer((_) async => tPostsResponse);
        return postsBloc;
      },
      act: (bloc) => bloc.add(const PostsSearchQueryChanged('test')),
      wait: const Duration(milliseconds: 100),
      expect: () => [
        const PostsState(
          status: PostsStatus.loading,
          searchQuery: 'test',
        ),
        const PostsState(
          status: PostsStatus.success,
          posts: [tPost],
          hasReachedMax: true,
          searchQuery: 'test',
        ),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'postsRefreshRequested_fetchesFirstPageAndUpdatesState',
      build: () {
        when(() => mockPostsRepository.getPosts(limit: 10, skip: 0))
            .thenAnswer((_) async => tPostsResponse);
        return postsBloc;
      },
      act: (bloc) => bloc.add(PostsRefreshRequested()),
      expect: () => [
        const PostsState(
          status: PostsStatus.success,
          posts: [tPost],
          hasReachedMax: true,
        ),
      ],
    );
  });
}
