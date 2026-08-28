import 'package:equatable/equatable.dart';
import 'package:news_bay/src/feature/home/data/models/reactions_model.dart';

class Post extends Equatable {
  final int id;
  final String? title;
  final String? body;
  final int userId;
  final int? views;
  final List<String> tags;
  final ReactionsModel? reactions;

  const Post({
    required this.id,
    required this.title,
    required this.body,
    required this.userId,
    this.tags = const [],
    this.reactions,
    this.views = 0,
  });

  @override
  List<Object?> get props => [id, title, body, userId, tags, reactions];
}
