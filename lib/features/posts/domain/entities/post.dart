import 'package:equatable/equatable.dart';

class PostReactions extends Equatable {
  final int likes;
  final int dislikes;

  const PostReactions({
    required this.likes,
    required this.dislikes,
  });

  @override
  List<Object?> get props => [likes, dislikes];
}

class Post extends Equatable {
  final int id;
  final String title;
  final String body;
  final List<String> tags;
  final PostReactions reactions;
  final int views;
  final int userId;

  const Post({
    required this.id,
    required this.title,
    required this.body,
    required this.tags,
    required this.reactions,
    required this.views,
    required this.userId,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        body,
        tags,
        reactions,
        views,
        userId,
      ];
}

class PaginatedPosts extends Equatable {
  final List<Post> posts;
  final int total;
  final int skip;
  final int limit;

  const PaginatedPosts({
    required this.posts,
    required this.total,
    required this.skip,
    required this.limit,
  });

  bool get hasMore => skip + posts.length < total;

  @override
  List<Object?> get props => [
        posts,
        total,
        skip,
        limit,
      ];
}
