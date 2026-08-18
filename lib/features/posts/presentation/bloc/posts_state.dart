part of 'posts_bloc.dart';

enum PostsStatus { initial, loading, success, failure }

class PostsState extends Equatable {
  const PostsState({
    this.status = PostsStatus.initial,
    this.posts = const <Post>[],
    this.query = '',
    this.total = 0,
    this.hasReachedEnd = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.failure,
    this.paginationFailure,
  });

  final PostsStatus status;
  final List<Post> posts;
  final String query;
  final int total;
  final bool hasReachedEnd;
  final bool isLoadingMore;

  final bool isRefreshing;

  final Failure? failure;

  final Failure? paginationFailure;

  bool get isSearching => query.isNotEmpty;

  static const int featuredCount = 5;

  bool get showsFeaturedSection =>
      !isSearching && posts.length > featuredCount;

  List<Post> get featuredPosts => showsFeaturedSection
      ? posts.take(featuredCount).toList(growable: false)
      : const <Post>[];

  List<Post> get recentPosts => showsFeaturedSection
      ? posts.skip(featuredCount).toList(growable: false)
      : posts;

  bool get isEmpty => status == PostsStatus.success && posts.isEmpty;

  PostsState copyWith({
    PostsStatus? status,
    List<Post>? posts,
    String? query,
    int? total,
    bool? hasReachedEnd,
    bool? isLoadingMore,
    bool? isRefreshing,
    Failure? failure,
    Failure? paginationFailure,
    bool clearFailure = false,
    bool clearPaginationFailure = false,
  }) {
    return PostsState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      query: query ?? this.query,
      total: total ?? this.total,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      failure: clearFailure ? null : (failure ?? this.failure),
      paginationFailure:
          clearPaginationFailure ? null : (paginationFailure ?? this.paginationFailure),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        status,
        posts,
        query,
        total,
        hasReachedEnd,
        isLoadingMore,
        isRefreshing,
        failure,
        paginationFailure,
      ];
}
