import 'package:json_annotation/json_annotation.dart';
import 'package:news_bay/src/core/error/exceptions.dart';
import 'package:news_bay/src/feature/home/domain/entities/reactions.dart';

part 'reactions_model.g.dart';

@JsonSerializable()
class ReactionsModel extends Reactions {
  const ReactionsModel({super.likes, super.dislikes});

  factory ReactionsModel.fromJson(Map<String, dynamic> json) {
    try {
      return _$ReactionsModelFromJson(json);
    } catch (e) {
      throw ParsingException('Failed to parse post: $e');
    }
  }

  Map<String, dynamic> toJson() => _$ReactionsModelToJson(this);
}
