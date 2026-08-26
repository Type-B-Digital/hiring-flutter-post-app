import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import '../../data/posts/repositories/posts_functions_repository.dart';
import '../../exeptions/exceptions_and_errors.dart';
import '../../models/posts_model.dart';
import 'posts_event.dart';
import 'posts_state.dart';

EventTransformer<Event> debounce<Event>(Duration duration) {
  return (events, mapper) => events.debounceTime(duration).flatMap(mapper);
}

class PostsBloc extends Bloc<PostsEvent, PostsState> {
  final PostsFunctionsRepository postsRepository;
  final int limit;
  final int debounceMs;

  PostsBloc({
    required this.postsRepository,
    this.limit = 10,
    this.debounceMs = 300,
  }) : super(const PostsState()) {
    // Handler for initial post fetch
    on<PostsFetchRequested>(_onPostsFetchRequested);

    // Handler for infinite scroll pagination (loading more posts)
    on<PostsLoadMoreRequested>(_onPostsLoadMoreRequested);

    // Handler for pull-to-refresh gesture
    on<PostsRefreshRequested>(_onPostsRefreshRequested);

    // Handler for search query changes with custom [debounce] transformer
    on<PostsSearchQueryChanged>(
      _onPostsSearchQueryChanged,
      transformer: debounce(Duration(milliseconds: debounceMs)),
    );
  }

  /// Handler for initial posts fetch when Dashboard opens.
  Future<void> _onPostsFetchRequested(
    PostsFetchRequested event,
    Emitter<PostsState> emit,
  ) async {
    // 1. Emit loading status to render progress spinner on screen
    emit(state.copyWith(status: PostsStatus.loading, errorMessage: null));
    try {
      // 2. Query posts from repository based on whether search query is active
      final response = state.searchQuery.isEmpty
          ? await postsRepository.getPosts(limit: limit, skip: 0)
          : await postsRepository.searchPosts(
              query: state.searchQuery,
              limit: limit,
              skip: 0,
            );

      // 3. Emit success with loaded posts list and pagination max flag
      emit(state.copyWith(
        status: PostsStatus.success,
        posts: response.posts,
        hasReachedMax: response.hasReachedMax,
      ));
    } on Failure catch (f) {
      // Handle domain level failures
      emit(state.copyWith(
        status: PostsStatus.failure,
        errorMessage: f.message,
      ));
    } catch (e) {
      // Handle unexpected exception
      emit(state.copyWith(
        status: PostsStatus.failure,
        errorMessage: 'Failed to load posts: ${e.toString()}',
      ));
    }
  }

  /// Handler for infinite scroll pagination.
  /// Triggered when user scrolls to bottom of ListView.
  Future<void> _onPostsLoadMoreRequested(
    PostsLoadMoreRequested event,
    Emitter<PostsState> emit,
  ) async {
    // Safeguard: Do nothing if already reached max pages, currently fetching more, or not in success state
    if (state.hasReachedMax || state.isFetchingMore || state.status != PostsStatus.success) {
      return;
    }

    // Set [isFetchingMore] to true to show small spinner at the bottom list item
    emit(state.copyWith(isFetchingMore: true));
    try {
      // Calculate offset (skip) based on currently loaded post count
      final currentSkip = state.posts.length;

      final response = state.searchQuery.isEmpty
          ? await postsRepository.getPosts(limit: limit, skip: currentSkip)
          : await postsRepository.searchPosts(
              query: state.searchQuery,
              limit: limit,
              skip: currentSkip,
            );

      // Append newly fetched page items to existing list of posts
      final updatedPosts = List<Post>.from(state.posts)..addAll(response.posts);

      emit(state.copyWith(
        status: PostsStatus.success,
        posts: updatedPosts,
        hasReachedMax: response.hasReachedMax || response.posts.isEmpty,
        isFetchingMore: false,
      ));
    } catch (e) {
      // Reset fetching more status on failure
      emit(state.copyWith(isFetchingMore: false));
    }
  }

  /// Handler for pull-to-refresh swipe gesture.
  Future<void> _onPostsRefreshRequested(
    PostsRefreshRequested event,
    Emitter<PostsState> emit,
  ) async {
    try {
      // Re-fetch initial page (skip 0) without clearing current UI list prematurely
      final response = state.searchQuery.isEmpty
          ? await postsRepository.getPosts(limit: limit, skip: 0)
          : await postsRepository.searchPosts(
              query: state.searchQuery,
              limit: limit,
              skip: 0,
            );

      emit(state.copyWith(
        status: PostsStatus.success,
        posts: response.posts,
        hasReachedMax: response.hasReachedMax,
        errorMessage: null,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(
        status: PostsStatus.failure,
        errorMessage: f.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PostsStatus.failure,
        errorMessage: 'Failed to refresh posts',
      ));
    }
  }

  /// Handler for live search input change (debounced).
  Future<void> _onPostsSearchQueryChanged(
    PostsSearchQueryChanged event,
    Emitter<PostsState> emit,
  ) async {
    final query = event.query.trim();

    // Skip redundant search if query hasn't changed
    if (query == state.searchQuery && state.status == PostsStatus.success) {
      return;
    }

    // Set query state and enter loading status
    emit(state.copyWith(
      searchQuery: query,
      status: PostsStatus.loading,
      errorMessage: null,
    ));

    try {
      final response = query.isEmpty
          ? await postsRepository.getPosts(limit: limit, skip: 0)
          : await postsRepository.searchPosts(
              query: query,
              limit: limit,
              skip: 0,
            );

      emit(state.copyWith(
        status: PostsStatus.success,
        posts: response.posts,
        hasReachedMax: response.hasReachedMax,
      ));
    } on Failure catch (f) {
      emit(state.copyWith(
        status: PostsStatus.failure,
        errorMessage: f.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: PostsStatus.failure,
        errorMessage: 'Search failed',
      ));
    }
  }
}

