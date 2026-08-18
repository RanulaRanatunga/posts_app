import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/posts_repository.dart';

enum PostDetailStatus { initial, loading, success, failure }

class PostDetailState extends Equatable {
  const PostDetailState({
    this.status = PostDetailStatus.initial,
    this.post,
    this.failure,
  });

  final PostDetailStatus status;
  final Post? post;
  final Failure? failure;

  @override
  List<Object?> get props => <Object?>[status, post, failure];
}

class PostDetailCubit extends Cubit<PostDetailState> {
  PostDetailCubit({required PostsRepository repository, Post? initialPost})
      : _repository = repository,
        super(
          initialPost == null
              ? const PostDetailState()
              : PostDetailState(status: PostDetailStatus.success, post: initialPost),
        );

  final PostsRepository _repository;

  Future<void> load(int id) async {
    final hasContent = state.post != null;
    if (!hasContent) {
      emit(const PostDetailState(status: PostDetailStatus.loading));
    }

    final result = await _repository.fetchPostById(id);

    result.fold(
      onSuccess: (post) => emit(
        PostDetailState(status: PostDetailStatus.success, post: post),
      ),
      onFailure: (failure) => emit(
        hasContent
            ? PostDetailState(status: PostDetailStatus.success, post: state.post)
            : PostDetailState(status: PostDetailStatus.failure, failure: failure),
      ),
    );
  }
}
