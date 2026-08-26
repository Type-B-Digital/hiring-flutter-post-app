import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newsbay/core/config/app_config.dart';
import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/posts/domain/usecases/get_posts_use_case.dart';
import 'package:newsbay/features/posts/domain/usecases/search_posts_use_case.dart';
import 'package:newsbay/features/posts/presentation/bloc/posts_event.dart';
import 'package:newsbay/features/posts/presentation/bloc/posts_state.dart';

class PostsBloc extends Bloc<PostsEvent, PostsState> {
  final GetPostsUseCase getPostsUseCase;
  final SearchPostsUseCase searchPostsUseCase;

  PostsBloc({
    required this.getPostsUseCase,
    required this.searchPostsUseCase,
  }) : super(const PostsState()) {
    on<PostsFetchInitial>(_onFetchInitial);
    on<PostsFetchNextPage>(_onFetchNextPage);
    on<PostsSearchRequested>(_onSearchRequested);
    on<PostsRefreshRequested>(_onRefreshRequested);
  }

  Future<void> _onFetchInitial(
    PostsFetchInitial event,
    Emitter<PostsState> emit,
  ) async {
    emit(state.copyWith(
      status: PostsStatus.loading,
      searchQuery: '',
    ));

    final result = await getPostsUseCase(
      skip: 0,
      limit: AppConfig.paginationLimit,
    );

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: PostsStatus.success,
          posts: data.posts,
          hasMore: data.hasMore,
          isLoadingMore: false,
        ));
      case Err(:final failure):
        emit(state.copyWith(
          status: PostsStatus.failure,
          errorMessage: failure.message,
        ));
    }
  }

  Future<void> _onFetchNextPage(
    PostsFetchNextPage event,
    Emitter<PostsState> emit,
  ) async {
    if (!state.hasMore ||
        state.isLoadingMore ||
        state.status == PostsStatus.loading) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true));

    final isSearching = state.searchQuery.trim().isNotEmpty;
    final result = isSearching
        ? await searchPostsUseCase(
            query: state.searchQuery.trim(),
            skip: state.posts.length,
            limit: AppConfig.paginationLimit,
          )
        : await getPostsUseCase(
            skip: state.posts.length,
            limit: AppConfig.paginationLimit,
          );

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: PostsStatus.success,
          posts: [...state.posts, ...data.posts],
          hasMore: data.hasMore,
          isLoadingMore: false,
        ));
      case Err(:final failure):
        emit(state.copyWith(
          isLoadingMore: false,
          errorMessage: failure.message,
        ));
    }
  }

  Future<void> _onSearchRequested(
    PostsSearchRequested event,
    Emitter<PostsState> emit,
  ) async {
    final query = event.query.trim();

    emit(state.copyWith(
      status: PostsStatus.loading,
      searchQuery: query,
    ));

    final result = query.isEmpty
        ? await getPostsUseCase(
            skip: 0,
            limit: AppConfig.paginationLimit,
          )
        : await searchPostsUseCase(
            query: query,
            skip: 0,
            limit: AppConfig.paginationLimit,
          );

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: PostsStatus.success,
          posts: data.posts,
          hasMore: data.hasMore,
          isLoadingMore: false,
        ));
      case Err(:final failure):
        emit(state.copyWith(
          status: PostsStatus.failure,
          errorMessage: failure.message,
        ));
    }
  }

  Future<void> _onRefreshRequested(
    PostsRefreshRequested event,
    Emitter<PostsState> emit,
  ) async {
    final query = state.searchQuery.trim();

    final result = query.isEmpty
        ? await getPostsUseCase(
            skip: 0,
            limit: AppConfig.paginationLimit,
          )
        : await searchPostsUseCase(
            query: query,
            skip: 0,
            limit: AppConfig.paginationLimit,
          );

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: PostsStatus.success,
          posts: data.posts,
          hasMore: data.hasMore,
          isLoadingMore: false,
        ));
      case Err(:final failure):
        emit(state.copyWith(
          status: PostsStatus.failure,
          errorMessage: failure.message,
        ));
    }
  }
}
