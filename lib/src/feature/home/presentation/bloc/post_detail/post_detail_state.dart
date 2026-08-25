import 'package:equatable/equatable.dart';
import 'package:news_bay/src/feature/home/domain/entities/post_entity.dart';

enum PostDetailStatus { initial, loading, success, failure }

class PostDetailState extends Equatable {
  final PostDetailStatus status;
  final Post? post;
  final String? errorMessage;

  const PostDetailState({
    this.status = PostDetailStatus.initial,
    this.post,
    this.errorMessage,
  });

  PostDetailState copyWith({
    PostDetailStatus? status,
    Post? post,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PostDetailState(
      status: status ?? this.status,
      post: post ?? this.post,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, post, errorMessage];
}
