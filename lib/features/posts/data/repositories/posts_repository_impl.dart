import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/posts_page.dart';
import '../../domain/repositories/posts_repository.dart';
import '../datasources/posts_local_data_source.dart';
import '../datasources/posts_remote_data_source.dart';
import '../models/posts_page_model.dart';

class PostsRepositoryImpl implements PostsRepository {
  PostsRepositoryImpl({
    required PostsRemoteDataSource remote,
    required PostsLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final PostsRemoteDataSource _remote;
  final PostsLocalDataSource _local;

  @override
  Future<Result<PostsPage>> fetchPosts({
    required int limit,
    required int skip,
    String query = '',
  }) async {
    final trimmedQuery = query.trim();
    final isFirstPage = skip == 0;
    final isBrowsing = trimmedQuery.isEmpty;

    try {
      final PostsPageModel page = isBrowsing
          ? await _remote.getPosts(limit: limit, skip: skip)
          : await _remote.searchPosts(query: trimmedQuery, limit: limit, skip: skip);

      if (isBrowsing && isFirstPage) {
        try {
          await _local.cacheFirstPage(page.posts.cast());
        } on AppException {
        }
      }

      return Success<PostsPage>(page);
    } on AppException catch (exception) {
      if (exception is NetworkException && isBrowsing && isFirstPage) {
        final cached = await _readCache();
        if (cached != null && cached.posts.isNotEmpty) {
          return Success<PostsPage>(cached);
        }
      }
      return ResultFailure<PostsPage>(_mapException(exception));
    } catch (_) {
      return const ResultFailure<PostsPage>(UnknownFailure());
    }
  }

  @override
  Future<Result<Post>> fetchPostById(int id) async {
    try {
      final post = await _remote.getPostById(id);
      return Success<Post>(post);
    } on AppException catch (exception) {
      return ResultFailure<Post>(_mapException(exception));
    } catch (_) {
      return const ResultFailure<Post>(UnknownFailure());
    }
  }

  Future<PostsPage?> _readCache() async {
    try {
      final posts = await _local.readCachedPosts();
      if (posts.isEmpty) return null;
      return PostsPage(
        posts: posts,
        total: posts.length,
        skip: 0,
        limit: posts.length,
      );
    } on AppException {
      return null;
    }
  }

  Failure _mapException(AppException exception) {
    return switch (exception) {
      NetworkException() => const NetworkFailure(),
      RequestTimeoutException() => const TimeoutFailure(),
      ParsingException() => const ParsingFailure(),
      CacheException() => const CacheFailure(),
      ApiException(:final statusCode) => switch (statusCode) {
          401 || 403 => const UnauthorizedFailure(),
          404 => const ServerFailure('We could not find what you were looking for.', 404),
          final int code when code >= 500 => ServerFailure(
              'The server is having trouble. Please try again shortly.',
              code,
            ),
          _ => ServerFailure(exception.message, statusCode),
        },
    };
  }
}
