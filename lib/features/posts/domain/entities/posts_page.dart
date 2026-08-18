import 'package:equatable/equatable.dart';

import 'post.dart';

class PostsPage extends Equatable {
  const PostsPage({
    required this.posts,
    required this.total,
    required this.skip,
    required this.limit,
  });

  const PostsPage.empty()
      : posts = const <Post>[],
        total = 0,
        skip = 0,
        limit = 0;

  final List<Post> posts;
  final int total;
  final int skip;
  final int limit;

  bool get hasReachedEnd => posts.isEmpty || (skip + posts.length) >= total;

  @override
  List<Object?> get props => <Object?>[posts, total, skip, limit];
}
