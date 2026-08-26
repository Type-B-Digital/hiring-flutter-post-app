import 'package:equatable/equatable.dart';

sealed class PostsEvent extends Equatable {
  const PostsEvent();

  @override
  List<Object?> get props => [];
}

final class PostsFetchInitial extends PostsEvent {
  const PostsFetchInitial();
}

final class PostsFetchNextPage extends PostsEvent {
  const PostsFetchNextPage();
}

final class PostsSearchRequested extends PostsEvent {
  final String query;

  const PostsSearchRequested(this.query);

  @override
  List<Object?> get props => [query];
}

final class PostsRefreshRequested extends PostsEvent {
  const PostsRefreshRequested();
}
