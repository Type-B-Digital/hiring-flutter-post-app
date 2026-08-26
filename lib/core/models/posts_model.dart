import 'package:equatable/equatable.dart';

class Post extends Equatable {
  final int id;
  final String title;
  final String body;
  final List<String> tags;
  final int likes;
  final int dislikes;
  final int views;
  final int userId;

  const Post({
    required this.id,
    required this.title,
    required this.body,
    required this.tags,
    required this.likes,
    required this.dislikes,
    required this.views,
    required this.userId,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    int likesCount = 0;
    int dislikesCount = 0;

    final reactionsRaw = json['reactions'];
    if (reactionsRaw is Map<String, dynamic>) {
      likesCount = reactionsRaw['likes'] as int? ?? 0;
      dislikesCount = reactionsRaw['dislikes'] as int? ?? 0;
    } else if (reactionsRaw is num) {
      likesCount = reactionsRaw.toInt();
    }

    return Post(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      likes: likesCount,
      dislikes: dislikesCount,
      views: json['views'] as int? ?? 0,
      userId: json['userId'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'tags': tags,
      'reactions': {
        'likes': likes,
        'dislikes': dislikes,
      },
      'views': views,
      'userId': userId,
    };
  }

  @override
  List<Object?> get props => [id, title, body, tags, likes, dislikes, views, userId];
}

class PostsResponse extends Equatable {
  final List<Post> posts;
  final int total;
  final int skip;
  final int limit;

  const PostsResponse({
    required this.posts,
    required this.total,
    required this.skip,
    required this.limit,
  });

  bool get hasReachedMax => (skip + posts.length) >= total;

  factory PostsResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['posts'] as List<dynamic>?)
        ?.map((e) => Post.fromJson(e as Map<String, dynamic>))
        .toList() ??
        [];
    return PostsResponse(
      posts: list,
      total: json['total'] as int? ?? 0,
      skip: json['skip'] as int? ?? 0,
      limit: json['limit'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [posts, total, skip, limit];
}
