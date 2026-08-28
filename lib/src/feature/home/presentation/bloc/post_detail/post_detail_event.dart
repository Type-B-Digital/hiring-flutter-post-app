import 'package:equatable/equatable.dart';

abstract class PostDetailEvent extends Equatable {
  const PostDetailEvent();

  @override
  List<Object?> get props => [];
}

class PostDetailRequested extends PostDetailEvent {
  final int postId;

  const PostDetailRequested(this.postId);

  @override
  List<Object?> get props => [postId];
}
