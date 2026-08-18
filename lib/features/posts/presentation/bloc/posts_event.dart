part of 'posts_bloc.dart';

sealed class PostsEvent extends Equatable {
  const PostsEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class PostsStarted extends PostsEvent {
  const PostsStarted();
}

class PostsSearchQueryChanged extends PostsEvent {
  const PostsSearchQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}

class PostsNextPageRequested extends PostsEvent {
  const PostsNextPageRequested();
}

class PostsRefreshRequested extends PostsEvent {
  const PostsRefreshRequested();
}
