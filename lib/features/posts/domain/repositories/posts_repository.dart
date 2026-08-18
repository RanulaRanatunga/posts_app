import '../../../../core/error/result.dart';
import '../entities/post.dart';
import '../entities/posts_page.dart';

abstract interface class PostsRepository {
  Future<Result<PostsPage>> fetchPosts({
    required int limit,
    required int skip,
    String query = '',
  });

  Future<Result<Post>> fetchPostById(int id);
}
