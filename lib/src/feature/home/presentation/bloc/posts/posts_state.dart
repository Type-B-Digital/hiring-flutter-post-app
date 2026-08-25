import 'package:equatable/equatable.dart';
import 'package:news_bay/src/feature/home/domain/entities/post_entity.dart';

enum PostsStatus { initial, loading, success, failure, refreshing, loadingMore }

class PostsState extends Equatable {
  final PostsStatus status;
  final List<Post> posts;
  final List<Post> featuredPosts;
  final int skip;
  final int total;
  final bool hasMore;
  final String query;
  final String? errorMessage;

  const PostsState({
    this.status = PostsStatus.initial,
    this.posts = const [],
    this.featuredPosts = const [],
    this.skip = 0,
    this.total = 0,
    this.hasMore = true,
    this.query = '',
    this.errorMessage,
  });

  bool get isSearching => query.trim().isNotEmpty;

  bool get isEmpty => status == PostsStatus.success && posts.isEmpty;

  PostsState copyWith({
    PostsStatus? status,
    List<Post>? posts,
    List<Post>? featuredPosts,
    int? skip,
    int? total,
    bool? hasMore,
    String? query,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PostsState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      featuredPosts: featuredPosts ?? this.featuredPosts,
      skip: skip ?? this.skip,
      total: total ?? this.total,
      hasMore: hasMore ?? this.hasMore,
      query: query ?? this.query,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    posts,
    skip,
    total,
    hasMore,
    query,
    errorMessage,
  ];
}
