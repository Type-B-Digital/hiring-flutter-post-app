import 'package:equatable/equatable.dart';

abstract class PostsEvent extends Equatable {
  const PostsEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched when the posts list screen is first loaded to trigger initial fetching.
class PostsFetchRequested extends PostsEvent {}

/// Dispatched when the user scrolls near the bottom of the list to load the next page of posts.
class PostsLoadMoreRequested extends PostsEvent {}

/// Dispatched when the user performs a pull-to-refresh action on the list.
class PostsRefreshRequested extends PostsEvent {}

/// Dispatched when the user types in the search bar.
/// Holds the current search string entered by the user.
class PostsSearchQueryChanged extends PostsEvent {
  final String query;

  const PostsSearchQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}
