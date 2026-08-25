import 'package:equatable/equatable.dart';

abstract class PostsEvent extends Equatable {
  const PostsEvent();

  @override
  List<Object?> get props => [];
}

class PostsRefreshRequested extends PostsEvent {
  const PostsRefreshRequested();
}

class PostsNextPageRequested extends PostsEvent {
  const PostsNextPageRequested();
}

class PostsSearchQueryChanged extends PostsEvent {
  final String query;

  const PostsSearchQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class PostsSearchCleared extends PostsEvent {
  const PostsSearchCleared();
}
