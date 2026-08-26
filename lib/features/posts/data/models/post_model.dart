import 'package:newsbay/features/posts/domain/entities/post.dart';

class PostReactionsModel extends PostReactions {
  const PostReactionsModel({
    required super.likes,
    required super.dislikes,
  });

  factory PostReactionsModel.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return PostReactionsModel(
        likes: (json['likes'] as num?)?.toInt() ?? 0,
        dislikes: (json['dislikes'] as num?)?.toInt() ?? 0,
      );
    }
    return const PostReactionsModel(likes: 0, dislikes: 0);
  }


  Map<String, dynamic> toJson() {
    return {
      'likes': likes,
      'dislikes': dislikes,
    };
  }

  factory PostReactionsModel.fromEntity(PostReactions entity) {
    return PostReactionsModel(
      likes: entity.likes,
      dislikes: entity.dislikes,
    );
  }
}

class PostModel extends Post {
  const PostModel({
    required super.id,
    required super.title,
    required super.body,
    required super.tags,
    required super.reactions,
    required super.views,
    required super.userId,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      reactions: PostReactionsModel.fromJson(json['reactions']),
      views: (json['views'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'tags': tags,
      'reactions': PostReactionsModel.fromEntity(reactions).toJson(),
      'views': views,
      'userId': userId,
    };
  }

  factory PostModel.fromEntity(Post entity) {
    return PostModel(
      id: entity.id,
      title: entity.title,
      body: entity.body,
      tags: entity.tags,
      reactions: entity.reactions,
      views: entity.views,
      userId: entity.userId,
    );
  }
}

class PaginatedPostsModel extends PaginatedPosts {
  const PaginatedPostsModel({
    required super.posts,
    required super.total,
    required super.skip,
    required super.limit,
  });

  factory PaginatedPostsModel.fromJson(Map<String, dynamic> json) {
    return PaginatedPostsModel(
      posts: (json['posts'] as List<dynamic>?)
              ?.map((e) => PostModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'posts': posts.map((e) => PostModel.fromEntity(e).toJson()).toList(),
      'total': total,
      'skip': skip,
      'limit': limit,
    };
  }
}
