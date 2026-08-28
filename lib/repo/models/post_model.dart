class PostModel {
  PostModel({
    required this.id,
    required this.icon,
    required this.postHeading,
    required this.postContent,
    required this.publisherName,
    required this.likes,
    required this.comments,
    required this.publishedAt,
    required this.isFeatured,
  });

  final int id;
  final String icon;
  final String postHeading;
  final String postContent;
  final String publisherName;
  final String likes;
  final String comments;
  final DateTime publishedAt;
  final bool isFeatured;

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] as int,
      icon: json['icon'] as String? ?? '',
      postHeading: json['postHeading'] as String? ?? '',
      postContent: json['postContent'] as String? ?? '',
      publisherName: json['publisherName'] as String? ?? '',
      likes: json['likes'] as String? ?? '',
      comments: json['comments'] as String? ?? '',
      publishedAt: DateTime.tryParse(json['publishedAt'] ?? '') ?? DateTime.now(),
      isFeatured: json['isFeatured'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'icon': icon,
      'postHeading': postHeading,
      'postContent': postContent,
      'publisherName': publisherName,
      'likes': likes,
      'comments': comments,
      'publishedAt': publishedAt.toIso8601String(),
      'isFeatured': isFeatured,
    };
  }
}
