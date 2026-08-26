import 'package:equatable/equatable.dart';
import '../../models/posts_model.dart';

enum PostsStatus { initial, loading, success, failure }

class PostsState extends Equatable {
  final PostsStatus status;

  final List<Post> posts;

  final bool hasReachedMax;

  final String searchQuery;

  final String? errorMessage;

  final bool isFetchingMore;

  const PostsState({
    this.status = PostsStatus.initial,
    this.posts = const <Post>[],
    this.hasReachedMax = false,
    this.searchQuery = '',
    this.errorMessage,
    this.isFetchingMore = false,
  });

  PostsState copyWith({
    PostsStatus? status,
    List<Post>? posts,
    bool? hasReachedMax,
    String? searchQuery,
    String? errorMessage,
    bool? isFetchingMore,
  }) {
    return PostsState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage ?? this.errorMessage,
      isFetchingMore: isFetchingMore ?? this.isFetchingMore,
    );
  }

  @override
  List<Object?> get props => [
    status,
    posts,
    hasReachedMax,
    searchQuery,
    errorMessage,
    isFetchingMore,
  ];
}
