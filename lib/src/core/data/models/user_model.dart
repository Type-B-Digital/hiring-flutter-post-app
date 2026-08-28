import 'package:json_annotation/json_annotation.dart';
import 'package:news_bay/src/core/domain/entities/user_entity.dart';
import 'package:news_bay/src/core/error/exceptions.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.username,
    required super.email,
    required super.firstName,
    required super.lastName,
    super.image,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    try {
      return _$UserModelFromJson(json);
    } catch (e) {
      throw ParsingException('Failed to parse post: $e');
    }
  }

  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}
