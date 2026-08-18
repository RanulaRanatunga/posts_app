import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/config/app_config.dart';
import 'package:posts_app/core/error/failures.dart';
import 'package:posts_app/core/error/result.dart';
import 'package:posts_app/features/posts/domain/entities/post.dart';
import 'package:posts_app/features/posts/domain/entities/posts_page.dart';
import 'package:posts_app/features/posts/presentation/bloc/posts_bloc.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockPostsRepository repository;

  // A short debounce keeps the suite fast while still exercising the real
  // transformer rather than a test-only code path.
  const config = AppConfig(
    environment: Environment.dev,
    appName: 'Posts Test',
    apiBaseUrl: 'https://dummyjson.com',
    paginationLimit: 10,
    searchDebounceMs: 50,
  );

  const debounceWait = Duration(milliseconds: 200);

  List<Post> postsRange(int start, int count) => List<Post>.generate(
        count,
        (index) => Post(id: start + index, title: 'Title ${start + index}', body: 'Body'),
      );

  PostsPage pageOf({
    required int start,
    required int count,
    required int total,
    int skip = 0,
  }) =>
      PostsPage(posts: postsRange(start, count), total: total, skip: skip, limit: 10);

  setUpAll(registerCommonFallbacks);

  setUp(() => repository = MockPostsRepository());

  PostsBloc buildBloc() => PostsBloc(repository: repository, config: config);

  void stubFetch(PostsPage page) {
    when(() => repository.fetchPosts(
          limit: any(named: 'limit'),
          skip: any(named: 'skip'),
          query: any(named: 'query'),
        ),).thenAnswer((_) async => Success<PostsPage>(page));
  }

  void stubFetchFailure(Failure failure) {
    when(() => repository.fetchPosts(
          limit: any(named: 'limit'),
          skip: any(named: 'skip'),
          query: any(named: 'query'),
        ),).thenAnswer((_) async => ResultFailure<PostsPage>(failure));
  }

  group('PostsStarted', () {
    blocTest<PostsBloc, PostsState>(
      'started_onSuccess_emitsLoadingThenSuccessWithPosts',
      setUp: () => stubFetch(pageOf(start: 1, count: 10, total: 251)),
      build: buildBloc,
      act: (bloc) => bloc.add(const PostsStarted()),
      expect: () => <Matcher>[
        isA<PostsState>().having((s) => s.status, 'status', PostsStatus.loading),
        isA<PostsState>()
            .having((s) => s.status, 'status', PostsStatus.success)
            .having((s) => s.posts, 'posts', hasLength(10))
            .having((s) => s.total, 'total', 251)
            .having((s) => s.hasReachedEnd, 'hasReachedEnd', isFalse),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'started_usesThePaginationLimitFromTheEnvironmentConfig',
      setUp: () => stubFetch(pageOf(start: 1, count: 10, total: 251)),
      build: buildBloc,
      act: (bloc) => bloc.add(const PostsStarted()),
      verify: (_) => verify(
        () => repository.fetchPosts(limit: 10, skip: 0, query: ''),
      ).called(1),
    );

    blocTest<PostsBloc, PostsState>(
      'started_onNetworkFailure_emitsFailureWithNoPosts',
      setUp: () => stubFetchFailure(const NetworkFailure()),
      build: buildBloc,
      act: (bloc) => bloc.add(const PostsStarted()),
      expect: () => <Matcher>[
        isA<PostsState>().having((s) => s.status, 'status', PostsStatus.loading),
        isA<PostsState>()
            .having((s) => s.status, 'status', PostsStatus.failure)
            .having((s) => s.failure, 'failure', isA<NetworkFailure>())
            .having((s) => s.posts, 'posts', isEmpty),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'started_withAnEmptyResult_emitsSuccessWithTheEmptyFlagSet',
      setUp: () => stubFetch(const PostsPage(posts: <Post>[], total: 0, skip: 0, limit: 10)),
      build: buildBloc,
      act: (bloc) => bloc.add(const PostsStarted()),
      skip: 1,
      expect: () => <Matcher>[
        isA<PostsState>()
            .having((s) => s.status, 'status', PostsStatus.success)
            .having((s) => s.isEmpty, 'isEmpty', isTrue)
            .having((s) => s.hasReachedEnd, 'hasReachedEnd', isTrue),
      ],
    );
  });

  group('PostsSearchQueryChanged — debounce', () {
    blocTest<PostsBloc, PostsState>(
      'search_withRapidKeystrokes_onlyQueriesTheBackendOnceWithTheFinalTerm',
      setUp: () => stubFetch(pageOf(start: 1, count: 2, total: 2)),
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const PostsSearchQueryChanged('l'))
        ..add(const PostsSearchQueryChanged('lo'))
        ..add(const PostsSearchQueryChanged('lov'))
        ..add(const PostsSearchQueryChanged('love')),
      wait: debounceWait,
      verify: (_) {
        verify(() => repository.fetchPosts(limit: 10, skip: 0, query: 'love')).called(1);
        verifyNever(() => repository.fetchPosts(limit: 10, skip: 0, query: 'l'));
        verifyNever(() => repository.fetchPosts(limit: 10, skip: 0, query: 'lo'));
        verifyNever(() => repository.fetchPosts(limit: 10, skip: 0, query: 'lov'));
      },
    );

    blocTest<PostsBloc, PostsState>(
      'search_withKeystrokesSpacedBeyondTheDebounce_queriesForEach',
      setUp: () => stubFetch(pageOf(start: 1, count: 2, total: 2)),
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const PostsSearchQueryChanged('cat'));
        await Future<void>.delayed(const Duration(milliseconds: 120));
        bloc.add(const PostsSearchQueryChanged('dog'));
        await Future<void>.delayed(const Duration(milliseconds: 120));
      },
      wait: debounceWait,
      verify: (_) {
        verify(() => repository.fetchPosts(limit: 10, skip: 0, query: 'cat')).called(1);
        verify(() => repository.fetchPosts(limit: 10, skip: 0, query: 'dog')).called(1);
      },
    );

    blocTest<PostsBloc, PostsState>(
      'search_storesTheTrimmedQueryOnTheState',
      setUp: () => stubFetch(pageOf(start: 1, count: 2, total: 2)),
      build: buildBloc,
      act: (bloc) => bloc.add(const PostsSearchQueryChanged('  love  ')),
      wait: debounceWait,
      verify: (bloc) {
        expect(bloc.state.query, 'love');
        expect(bloc.state.isSearching, isTrue);
      },
    );

    blocTest<PostsBloc, PostsState>(
      'search_clearedBackToEmpty_returnsToBrowsingTheFullList',
      setUp: () => stubFetch(pageOf(start: 1, count: 10, total: 251)),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 2),
        query: 'love',
        total: 2,
      ),
      act: (bloc) => bloc.add(const PostsSearchQueryChanged('')),
      wait: debounceWait,
      verify: (bloc) {
        expect(bloc.state.query, isEmpty);
        expect(bloc.state.isSearching, isFalse);
        verify(() => repository.fetchPosts(limit: 10, skip: 0, query: '')).called(1);
      },
    );

    blocTest<PostsBloc, PostsState>(
      'search_repeatingTheCurrentQuery_doesNotRefetch',
      setUp: () => stubFetch(pageOf(start: 1, count: 2, total: 2)),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 2),
        query: 'love',
        total: 2,
      ),
      act: (bloc) => bloc.add(const PostsSearchQueryChanged('love')),
      wait: debounceWait,
      expect: () => <Matcher>[],
      verify: (_) => verifyNever(
        () => repository.fetchPosts(
          limit: any(named: 'limit'),
          skip: any(named: 'skip'),
          query: any(named: 'query'),
        ),
      ),
    );

    blocTest<PostsBloc, PostsState>(
      'search_onFailure_emitsFailureAndDropsStaleResults',
      setUp: () => stubFetchFailure(const ServerFailure('Boom', 500)),
      build: buildBloc,
      seed: () => PostsState(status: PostsStatus.success, posts: postsRange(1, 5), total: 5),
      act: (bloc) => bloc.add(const PostsSearchQueryChanged('love')),
      wait: debounceWait,
      verify: (bloc) {
        expect(bloc.state.status, PostsStatus.failure);
        expect(bloc.state.posts, isEmpty);
        expect(bloc.state.failure, isA<ServerFailure>());
      },
    );
  });

  group('PostsNextPageRequested — pagination', () {
    blocTest<PostsBloc, PostsState>(
      'nextPage_onSuccess_appendsToTheExistingList',
      setUp: () => stubFetch(pageOf(start: 11, count: 10, total: 251, skip: 10)),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 10),
        total: 251,
      ),
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      expect: () => <Matcher>[
        isA<PostsState>().having((s) => s.isLoadingMore, 'isLoadingMore', isTrue),
        isA<PostsState>()
            .having((s) => s.posts, 'posts', hasLength(20))
            .having((s) => s.isLoadingMore, 'isLoadingMore', isFalse)
            .having((s) => s.hasReachedEnd, 'hasReachedEnd', isFalse),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'nextPage_sendsSkipEqualToTheNumberOfLoadedPosts',
      setUp: () => stubFetch(pageOf(start: 11, count: 10, total: 251, skip: 10)),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 10),
        total: 251,
      ),
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      verify: (_) => verify(
        () => repository.fetchPosts(limit: 10, skip: 10, query: ''),
      ).called(1),
    );

    blocTest<PostsBloc, PostsState>(
      'nextPage_whileSearching_paginatesWithinTheSearchResults',
      setUp: () => stubFetch(pageOf(start: 11, count: 5, total: 40, skip: 10)),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 10),
        query: 'love',
        total: 40,
      ),
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      verify: (_) => verify(
        () => repository.fetchPosts(limit: 10, skip: 10, query: 'love'),
      ).called(1),
    );

    blocTest<PostsBloc, PostsState>(
      'nextPage_whenTheFinalPageArrives_marksTheListExhausted',
      setUp: () => stubFetch(pageOf(start: 11, count: 5, total: 15, skip: 10)),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 10),
        total: 15,
      ),
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      skip: 1,
      expect: () => <Matcher>[
        isA<PostsState>()
            .having((s) => s.posts, 'posts', hasLength(15))
            .having((s) => s.hasReachedEnd, 'hasReachedEnd', isTrue),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'nextPage_whenAlreadyExhausted_isIgnored',
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 10),
        total: 10,
        hasReachedEnd: true,
      ),
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      expect: () => <Matcher>[],
      verify: (_) => verifyNever(
        () => repository.fetchPosts(
          limit: any(named: 'limit'),
          skip: any(named: 'skip'),
          query: any(named: 'query'),
        ),
      ),
    );

    blocTest<PostsBloc, PostsState>(
      'nextPage_beforeTheFirstPageLoads_isIgnored',
      build: buildBloc,
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      expect: () => <Matcher>[],
      verify: (_) => verifyNever(
        () => repository.fetchPosts(
          limit: any(named: 'limit'),
          skip: any(named: 'skip'),
          query: any(named: 'query'),
        ),
      ),
    );

    blocTest<PostsBloc, PostsState>(
      'nextPage_firedTwiceWhileInFlight_onlyLoadsOnePage',
      setUp: () {
        when(() => repository.fetchPosts(
              limit: any(named: 'limit'),
              skip: any(named: 'skip'),
              query: any(named: 'query'),
            ),).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          return Success<PostsPage>(pageOf(start: 11, count: 10, total: 251, skip: 10));
        });
      },
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 10),
        total: 251,
      ),
      act: (bloc) => bloc
        ..add(const PostsNextPageRequested())
        ..add(const PostsNextPageRequested()),
      wait: const Duration(milliseconds: 200),
      verify: (bloc) {
        verify(() => repository.fetchPosts(limit: 10, skip: 10, query: '')).called(1);
        // 20, not 30: the duplicate scroll event was dropped, not queued.
        expect(bloc.state.posts, hasLength(20));
      },
    );

    blocTest<PostsBloc, PostsState>(
      'nextPage_onFailure_keepsTheExistingListAndSetsPaginationFailure',
      setUp: () => stubFetchFailure(const NetworkFailure()),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 10),
        total: 251,
      ),
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      skip: 1,
      expect: () => <Matcher>[
        isA<PostsState>()
            // Still on screen — a failed page must not blank the list.
            .having((s) => s.status, 'status', PostsStatus.success)
            .having((s) => s.posts, 'posts', hasLength(10))
            .having((s) => s.paginationFailure, 'paginationFailure', isA<NetworkFailure>())
            .having((s) => s.failure, 'failure', isNull),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'nextPage_withAnEmptyResponse_marksTheListExhausted',
      setUp: () => stubFetch(
        const PostsPage(posts: <Post>[], total: 999, skip: 10, limit: 10),
      ),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 10),
        total: 999,
      ),
      act: (bloc) => bloc.add(const PostsNextPageRequested()),
      skip: 1,
      expect: () => <Matcher>[
        isA<PostsState>().having((s) => s.hasReachedEnd, 'hasReachedEnd', isTrue),
      ],
    );
  });

  group('PostsRefreshRequested', () {
    blocTest<PostsBloc, PostsState>(
      'refresh_replacesTheListWithoutFlashingTheLoadingState',
      setUp: () => stubFetch(pageOf(start: 1, count: 10, total: 251)),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(100, 3),
        total: 251,
      ),
      act: (bloc) => bloc.add(const PostsRefreshRequested()),
      verify: (bloc) {
        expect(bloc.state.status, PostsStatus.success);
        expect(bloc.state.posts, hasLength(10));
        expect(bloc.state.posts.first.id, 1);
      },
    );

    blocTest<PostsBloc, PostsState>(
      'refresh_neverEmitsTheLoadingStatus',
      setUp: () => stubFetch(pageOf(start: 1, count: 10, total: 251)),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(100, 3),
        total: 251,
      ),
      act: (bloc) => bloc.add(const PostsRefreshRequested()),
      expect: () => <Matcher>[
        isA<PostsState>()
            .having((s) => s.status, 'status', isNot(PostsStatus.loading))
            .having((s) => s.isRefreshing, 'isRefreshing', isTrue),
        isA<PostsState>()
            .having((s) => s.status, 'status', PostsStatus.success)
            .having((s) => s.isRefreshing, 'isRefreshing', isFalse),
      ],
    );

    blocTest<PostsBloc, PostsState>(
      'refresh_withIdenticalData_stillClearsTheRefreshingFlag',
      // Regression guard: without a dedicated flag, bloc de-duplicates the
      // emit when nothing changed and the pull-to-refresh spinner never stops.
      setUp: () => stubFetch(pageOf(start: 1, count: 3, total: 3)),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 3),
        total: 3,
        hasReachedEnd: true,
      ),
      act: (bloc) => bloc.add(const PostsRefreshRequested()),
      verify: (bloc) => expect(bloc.state.isRefreshing, isFalse),
    );

    blocTest<PostsBloc, PostsState>(
      'refresh_onFailure_clearsTheRefreshingFlag',
      setUp: () => stubFetchFailure(const NetworkFailure()),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 10),
        total: 251,
      ),
      act: (bloc) => bloc.add(const PostsRefreshRequested()),
      verify: (bloc) {
        expect(bloc.state.isRefreshing, isFalse);
        expect(bloc.state.status, PostsStatus.failure);
      },
    );

    blocTest<PostsBloc, PostsState>(
      'refresh_preservesTheActiveSearchQuery',
      setUp: () => stubFetch(pageOf(start: 1, count: 2, total: 2)),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 2),
        query: 'love',
        total: 2,
      ),
      act: (bloc) => bloc.add(const PostsRefreshRequested()),
      verify: (bloc) {
        expect(bloc.state.query, 'love');
        verify(() => repository.fetchPosts(limit: 10, skip: 0, query: 'love')).called(1);
      },
    );

    blocTest<PostsBloc, PostsState>(
      'refresh_clearsAPreviousPaginationFailure',
      setUp: () => stubFetch(pageOf(start: 1, count: 10, total: 251)),
      build: buildBloc,
      seed: () => PostsState(
        status: PostsStatus.success,
        posts: postsRange(1, 10),
        total: 251,
        paginationFailure: const NetworkFailure(),
      ),
      act: (bloc) => bloc.add(const PostsRefreshRequested()),
      verify: (bloc) => expect(bloc.state.paginationFailure, isNull),
    );
  });
}
