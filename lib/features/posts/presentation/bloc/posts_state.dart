import 'package:equatable/equatable.dart';
import 'package:newsbay/features/posts/domain/entities/post.dart';

enum PostsStatus {
  initial,
  loading,
  success,
  failure,
}

class PostsState extends Equatable {
  final PostsStatus status;
  final List<Post> posts;
  final bool hasMore;
  final bool isLoadingMore;
  final String searchQuery;
  final String? errorMessage;

  const PostsState({
    this.status = PostsStatus.initial,
    this.posts = const [],
    this.hasMore = true,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.errorMessage,
  });

  PostsState copyWith({
    PostsStatus? status,
    List<Post>? posts,
    bool? hasMore,
    bool? isLoadingMore,
    String? searchQuery,
    String? errorMessage,
  }) {
    return PostsState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        posts,
        hasMore,
        isLoadingMore,
        searchQuery,
        errorMessage,
      ];
}
