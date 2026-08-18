import '../../../../core/error/exceptions.dart';
import '../../domain/entities/posts_page.dart';
import 'post_model.dart';

class PostsPageModel extends PostsPage {
  const PostsPageModel({
    required List<PostModel> super.posts,
    required super.total,
    required super.skip,
    required super.limit,
  });

  factory PostsPageModel.fromJson(Map<String, dynamic> json) {
    final rawPosts = json['posts'];
    if (rawPosts is! List) {
      throw const ParsingException('Posts response is missing the "posts" array');
    }

    final posts = <PostModel>[];
    for (final item in rawPosts) {
      if (item is Map) {
        posts.add(PostModel.fromJson(Map<String, dynamic>.from(item)));
      }
    }

    return PostsPageModel(
      posts: posts,
      total: _asInt(json['total']),
      skip: _asInt(json['skip']),
      limit: _asInt(json['limit']),
    );
  }

  static int _asInt(Object? value) => switch (value) {
        final int v => v,
        final double v => v.round(),
        final String v => int.tryParse(v) ?? 0,
        _ => 0,
      };
}
