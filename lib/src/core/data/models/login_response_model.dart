import 'package:json_annotation/json_annotation.dart';
import 'package:news_bay/src/core/data/models/user_model.dart';
import 'package:news_bay/src/core/error/exceptions.dart';

class LoginResponseModel {
  final UserModel user;
  final String accessToken;
  final String refreshToken;

  LoginResponseModel({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    try {
      return LoginResponseModel(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
        user: UserModel.fromJson(json),
      );
    } catch (e) {
      throw ParsingException('Failed to parse post: $e');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      ...user.toJson(),
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }
}
