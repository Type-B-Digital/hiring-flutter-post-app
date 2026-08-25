import 'package:json_annotation/json_annotation.dart';
import 'package:news_bay/src/core/error/exceptions.dart';
import 'package:news_bay/src/feature/home/data/models/post_model.dart';

part 'posts_response_model.g.dart';

@JsonSerializable()
class PostsResponseModel {
  final List<PostModel> posts;
  final int total;
  final int skip;
  final int limit;

  PostsResponseModel({
    required this.posts,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory PostsResponseModel.fromJson(Map<String, dynamic> json) {
    try {
      return _$PostsResponseModelFromJson(json);
    } catch (e) {
      throw ParsingException('Failed to parse post: $e');
    }
  }

  Map<String, dynamic> toJson() => _$PostsResponseModelToJson(this);
}
