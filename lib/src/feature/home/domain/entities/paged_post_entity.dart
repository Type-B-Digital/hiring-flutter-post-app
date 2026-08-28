import 'package:equatable/equatable.dart';
import 'package:news_bay/src/feature/home/domain/entities/post_entity.dart';

class PagedPosts extends Equatable {
  final List<Post> posts;
  final int total;
  final int skip;
  final int limit;

  const PagedPosts({
    required this.posts,
    required this.total,
    required this.skip,
    required this.limit,
  });

  bool get hasMore => skip + posts.length < total;

  @override
  List<Object?> get props => [posts, total, skip, limit];
}
