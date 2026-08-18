import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/error/failures.dart';
import 'package:posts_app/core/error/result.dart';
import 'package:posts_app/features/posts/domain/entities/post.dart';
import 'package:posts_app/features/posts/presentation/bloc/post_detail_cubit.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockPostsRepository repository;

  const listItem = Post(id: 1, title: 'From the list', body: 'Truncated body');
  const fullPost = Post(id: 1, title: 'From the API', body: 'The complete body text');

  setUpAll(registerCommonFallbacks);

  setUp(() => repository = MockPostsRepository());

  group('without a pre-loaded post', () {
    blocTest<PostDetailCubit, PostDetailState>(
      'load_onSuccess_emitsLoadingThenSuccess',
      setUp: () => when(() => repository.fetchPostById(any()))
          .thenAnswer((_) async => const Success<Post>(fullPost)),
      build: () => PostDetailCubit(repository: repository),
      act: (cubit) => cubit.load(1),
      expect: () => <Matcher>[
        isA<PostDetailState>().having((s) => s.status, 'status', PostDetailStatus.loading),
        isA<PostDetailState>()
            .having((s) => s.status, 'status', PostDetailStatus.success)
            .having((s) => s.post, 'post', fullPost),
      ],
    );

    blocTest<PostDetailCubit, PostDetailState>(
      'load_onFailure_emitsLoadingThenFailure',
      setUp: () => when(() => repository.fetchPostById(any()))
          .thenAnswer((_) async => const ResultFailure<Post>(NetworkFailure())),
      build: () => PostDetailCubit(repository: repository),
      act: (cubit) => cubit.load(1),
      expect: () => <Matcher>[
        isA<PostDetailState>().having((s) => s.status, 'status', PostDetailStatus.loading),
        isA<PostDetailState>()
            .having((s) => s.status, 'status', PostDetailStatus.failure)
            .having((s) => s.failure, 'failure', isA<NetworkFailure>()),
      ],
    );
  });

  group('with a pre-loaded post', () {
    test('initialState_rendersTheListItemImmediately', () {
      final cubit = PostDetailCubit(repository: repository, initialPost: listItem);

      expect(cubit.state.status, PostDetailStatus.success);
      expect(cubit.state.post, listItem);
    });

    blocTest<PostDetailCubit, PostDetailState>(
      'load_neverShowsASpinnerOverExistingContent',
      setUp: () => when(() => repository.fetchPostById(any()))
          .thenAnswer((_) async => const Success<Post>(fullPost)),
      build: () => PostDetailCubit(repository: repository, initialPost: listItem),
      act: (cubit) => cubit.load(1),
      expect: () => <Matcher>[
        isA<PostDetailState>()
            .having((s) => s.status, 'status', PostDetailStatus.success)
            .having((s) => s.post, 'post', fullPost),
      ],
    );

    blocTest<PostDetailCubit, PostDetailState>(
      'load_onFailure_keepsShowingTheListItemInsteadOfAnError',
      setUp: () => when(() => repository.fetchPostById(any()))
          .thenAnswer((_) async => const ResultFailure<Post>(NetworkFailure())),
      build: () => PostDetailCubit(repository: repository, initialPost: listItem),
      act: (cubit) => cubit.load(1),
      expect: () => <Matcher>[
        isA<PostDetailState>()
            .having((s) => s.status, 'status', PostDetailStatus.success)
            .having((s) => s.post, 'post', listItem),
      ],
    );
  });
}
