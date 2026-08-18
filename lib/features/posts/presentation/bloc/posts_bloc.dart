import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/bloc_transformers.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/posts_repository.dart';

part 'posts_event.dart';
part 'posts_state.dart';

class PostsBloc extends Bloc<PostsEvent, PostsState> {
  PostsBloc({
    required PostsRepository repository,
    required AppConfig config,
  })  : _repository = repository,
        _config = config,
        super(const PostsState()) {
    on<PostsStarted>(_onStarted, transformer: droppable());

    on<PostsSearchQueryChanged>(
      _onSearchQueryChanged,
      transformer: debounceRestartable(config.searchDebounce),
    );

    on<PostsNextPageRequested>(_onNextPageRequested, transformer: droppable());
    on<PostsRefreshRequested>(_onRefreshRequested, transformer: droppable());
  }

  final PostsRepository _repository;
  final AppConfig _config;

  int get _limit => _config.paginationLimit;

  Future<void> _onStarted(PostsStarted event, Emitter<PostsState> emit) {
    return _loadFirstPage(query: state.query, emit: emit);
  }

  Future<void> _onSearchQueryChanged(
    PostsSearchQueryChanged event,
    Emitter<PostsState> emit,
  ) {
    final query = event.query.trim();
    if (query == state.query && state.status == PostsStatus.success) {
      return Future<void>.value();
    }
    return _loadFirstPage(query: query, emit: emit);
  }

  Future<void> _onRefreshRequested(
    PostsRefreshRequested event,
    Emitter<PostsState> emit,
  ) {
    return _loadFirstPage(
      query: state.query,
      emit: emit,
      showLoading: false,
      isRefresh: true,
    );
  }

  Future<void> _loadFirstPage({
    required String query,
    required Emitter<PostsState> emit,
    bool showLoading = true,
    bool isRefresh = false,
  }) async {
    emit(state.copyWith(
      status: showLoading ? PostsStatus.loading : state.status,
      query: query,
      isLoadingMore: false,
      isRefreshing: isRefresh,
      clearFailure: true,
      clearPaginationFailure: true,
    ),);

    final result = await _repository.fetchPosts(limit: _limit, skip: 0, query: query);

    result.fold(
      onSuccess: (page) => emit(state.copyWith(
        status: PostsStatus.success,
        posts: page.posts,
        total: page.total,
        hasReachedEnd: page.hasReachedEnd,
        isLoadingMore: false,
        isRefreshing: false,
        clearFailure: true,
      ),),
      onFailure: (failure) => emit(state.copyWith(
        status: PostsStatus.failure,
        posts: const <Post>[],
        failure: failure,
        isLoadingMore: false,
        isRefreshing: false,
      ),),
    );
  }

  Future<void> _onNextPageRequested(
    PostsNextPageRequested event,
    Emitter<PostsState> emit,
  ) async {
    if (state.hasReachedEnd || state.isLoadingMore) return;
    if (state.status != PostsStatus.success) return;

    emit(state.copyWith(isLoadingMore: true, clearPaginationFailure: true));

    final result = await _repository.fetchPosts(
      limit: _limit,
      skip: state.posts.length,
      query: state.query,
    );

    result.fold(
      onSuccess: (page) => emit(state.copyWith(
        posts: <Post>[...state.posts, ...page.posts],
        total: page.total,
        hasReachedEnd: page.posts.isEmpty ||
            (state.posts.length + page.posts.length) >= page.total,
        isLoadingMore: false,
      ),),
      onFailure: (failure) => emit(state.copyWith(
        isLoadingMore: false,
        paginationFailure: failure,
      ),),
    );
  }
}
