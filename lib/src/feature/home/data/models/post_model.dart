import 'package:json_annotation/json_annotation.dart';
import 'package:news_bay/src/core/error/exceptions.dart';
import 'package:news_bay/src/feature/home/data/models/reactions_model.dart';
import 'package:news_bay/src/feature/home/domain/entities/post_entity.dart';

part 'post_model.g.dart';

@JsonSerializable()
class PostModel extends Post {
  const PostModel({
    required super.id,
    required super.title,
    required super.body,
    required super.userId,
    super.tags,
    super.reactions,
    super.views,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    try {
      return _$PostModelFromJson(json);
    } catch (e) {
      throw ParsingException('Failed to parse post: $e');
    }
  }

  Map<String, dynamic> toJson() => _$PostModelToJson(this);
}
