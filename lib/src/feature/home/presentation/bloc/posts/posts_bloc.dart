import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_bay/src/core/config/app_config.dart';
import 'package:news_bay/src/core/error/failures.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/posts/posts_event.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/posts/posts_state.dart';
import 'package:news_bay/src/feature/home/domain/repositories/posts_repository.dart';
import 'package:rxdart/rxdart.dart';

EventTransformer<E> _debounceSearch<E>(Duration duration) {
  return (events, mapper) => events.debounceTime(duration).switchMap(mapper);
}

class PostsBloc extends Bloc<PostsEvent, PostsState> {
  final PostsRepository postsRepository;
  final int pageLimit;
  final Duration searchDebounce;

  PostsBloc({
    required this.postsRepository,
    int? pageLimit,
    Duration? searchDebounce,
  }) : pageLimit = pageLimit ?? AppConfig.paginationLimit,
       searchDebounce =
           searchDebounce ??
           const Duration(milliseconds: AppConfig.searchDebounceMs),
       super(const PostsState()) {
    on<PostsRefreshRequested>(_onRefreshRequested);
    on<PostsNextPageRequested>(_onNextPageRequested);
    on<PostsSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: _debounceSearch(this.searchDebounce),
    );
    on<PostsSearchCleared>(_onSearchCleared);
  }

  Future<void> _onRefreshRequested(
    PostsRefreshRequested event,
    Emitter<PostsState> emit,
  ) async {
    emit(state.copyWith(status: PostsStatus.loading, clearError: true));

    final result = state.isSearching
        ? await postsRepository.searchPosts(
            query: state.query,
            skip: 0,
            limit: pageLimit,
          )
        : await postsRepository.getPosts(skip: 0, limit: pageLimit);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PostsStatus.failure,
          errorMessage: _messageFor(failure),
        ),
      ),
      (page) => emit(
        state.copyWith(
          status: PostsStatus.success,
          posts: page.posts,
          featuredPosts: page.posts.take(4).toList(),
          skip: page.posts.length,
          total: page.total,
          hasMore: page.hasMore,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onNextPageRequested(
    PostsNextPageRequested event,
    Emitter<PostsState> emit,
  ) async {
    if (!state.hasMore ||
        state.status == PostsStatus.loadingMore ||
        state.status == PostsStatus.loading ||
        state.status == PostsStatus.refreshing) {
      return;
    }

    emit(state.copyWith(status: PostsStatus.loadingMore, clearError: true));

    final result = state.isSearching
        ? await postsRepository.searchPosts(
            query: state.query,
            skip: state.skip,
            limit: pageLimit,
          )
        : await postsRepository.getPosts(skip: state.skip, limit: pageLimit);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PostsStatus.success,
          errorMessage: _messageFor(failure),
        ),
      ),
      (page) => emit(
        state.copyWith(
          status: PostsStatus.success,
          posts: [...state.posts, ...page.posts],
          skip: state.skip + page.posts.length,
          total: page.total,
          hasMore: page.hasMore,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onSearchQueryChanged(
    PostsSearchQueryChanged event,
    Emitter<PostsState> emit,
  ) async {
    final query = event.query.trim();
    emit(
      state.copyWith(
        status: PostsStatus.loading,
        query: query,
        skip: 0,
        posts: [],
        featuredPosts: [],
        clearError: true,
      ),
    );

    final result = query.isEmpty
        ? await postsRepository.getPosts(skip: 0, limit: pageLimit)
        : await postsRepository.searchPosts(
            query: query,
            skip: 0,
            limit: pageLimit,
          );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PostsStatus.failure,
          errorMessage: _messageFor(failure),
        ),
      ),
      (page) => emit(
        state.copyWith(
          status: PostsStatus.success,
          posts: page.posts,
          featuredPosts: query.isEmpty ? page.posts.take(4).toList() : [],
          skip: page.posts.length,
          total: page.total,
          hasMore: page.hasMore,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onSearchCleared(
    PostsSearchCleared event,
    Emitter<PostsState> emit,
  ) async {
    emit(
      state.copyWith(
        query: '',
        status: PostsStatus.loading,
        skip: 0,
        posts: [],
        featuredPosts: [],
      ),
    );
    final result = await postsRepository.getPosts(skip: 0, limit: pageLimit);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PostsStatus.failure,
          errorMessage: _messageFor(failure),
        ),
      ),
      (page) => emit(
        state.copyWith(
          status: PostsStatus.success,
          posts: page.posts,
          featuredPosts: page.posts.take(4).toList(),
          skip: page.posts.length,
          total: page.total,
          hasMore: page.hasMore,
          clearError: true,
        ),
      ),
    );
  }

  String _messageFor(Failure failure) => failure.message;
}
