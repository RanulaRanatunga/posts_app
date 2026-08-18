import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/core/error/failures.dart';
import 'package:posts_app/features/posts/data/models/post_model.dart';
import 'package:posts_app/features/posts/data/models/posts_page_model.dart';
import 'package:posts_app/features/posts/data/repositories/posts_repository_impl.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockPostsRemoteDataSource remote;
  late MockPostsLocalDataSource local;
  late PostsRepositoryImpl repository;

  final page = PostsPageModel.fromJson(Fixtures.postsPage(count: 2, total: 251));
  final cachedPosts = <PostModel>[PostModel.fromJson(Fixtures.post(id: 99))];

  setUpAll(registerCommonFallbacks);

  setUp(() {
    remote = MockPostsRemoteDataSource();
    local = MockPostsLocalDataSource();
    repository = PostsRepositoryImpl(remote: remote, local: local);
    when(() => local.cacheFirstPage(any())).thenAnswer((_) async {});
  });

  group('fetchPosts — browsing', () {
    test('fetchPosts_withEmptyQuery_usesTheListEndpoint', () async {
      when(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) async => page);

      final result = await repository.fetchPosts(limit: 10, skip: 0);

      expect(result.valueOrNull?.posts, hasLength(2));
      verify(() => remote.getPosts(limit: 10, skip: 0)).called(1);
      verifyNever(() => remote.searchPosts(
            query: any(named: 'query'),
            limit: any(named: 'limit'),
            skip: any(named: 'skip'),
          ),);
    });

    test('fetchPosts_onTheFirstBrowsePage_cachesTheResult', () async {
      when(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) async => page);

      await repository.fetchPosts(limit: 10, skip: 0);

      verify(() => local.cacheFirstPage(any())).called(1);
    });

    test('fetchPosts_onLaterPages_doesNotOverwriteTheCache', () async {
      when(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) async => page);

      await repository.fetchPosts(limit: 10, skip: 10);

      verifyNever(() => local.cacheFirstPage(any()));
    });

    test('fetchPosts_whenCachingFails_stillReturnsTheFetchedPage', () async {
      // A failed cache write is not the user's problem.
      when(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) async => page);
      when(() => local.cacheFirstPage(any())).thenThrow(const CacheException());

      final result = await repository.fetchPosts(limit: 10, skip: 0);

      expect(result.isSuccess, isTrue);
    });
  });

  group('fetchPosts — searching', () {
    test('fetchPosts_withAQuery_usesTheSearchEndpoint', () async {
      when(() => remote.searchPosts(
            query: any(named: 'query'),
            limit: any(named: 'limit'),
            skip: any(named: 'skip'),
          ),).thenAnswer((_) async => page);

      await repository.fetchPosts(limit: 10, skip: 0, query: 'love');

      verify(() => remote.searchPosts(query: 'love', limit: 10, skip: 0)).called(1);
      verifyNever(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')));
    });

    test('fetchPosts_trimsTheQueryBeforeSending', () async {
      when(() => remote.searchPosts(
            query: any(named: 'query'),
            limit: any(named: 'limit'),
            skip: any(named: 'skip'),
          ),).thenAnswer((_) async => page);

      await repository.fetchPosts(limit: 10, skip: 0, query: '  love  ');

      verify(() => remote.searchPosts(query: 'love', limit: 10, skip: 0)).called(1);
    });

    test('fetchPosts_withAWhitespaceOnlyQuery_isTreatedAsBrowsing', () async {
      when(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenAnswer((_) async => page);

      await repository.fetchPosts(limit: 10, skip: 0, query: '   ');

      verify(() => remote.getPosts(limit: 10, skip: 0)).called(1);
    });

    test('fetchPosts_searchResults_areNotCached', () async {
      when(() => remote.searchPosts(
            query: any(named: 'query'),
            limit: any(named: 'limit'),
            skip: any(named: 'skip'),
          ),).thenAnswer((_) async => page);

      await repository.fetchPosts(limit: 10, skip: 0, query: 'love');

      verifyNever(() => local.cacheFirstPage(any()));
    });
  });

  group('fetchPosts — error mapping', () {
    test('fetchPosts_onNetworkErrorWithNoCache_returnsNetworkFailure', () async {
      when(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenThrow(const NetworkException());
      when(() => local.readCachedPosts()).thenAnswer((_) async => <PostModel>[]);

      final result = await repository.fetchPosts(limit: 10, skip: 0);

      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('fetchPosts_onNetworkErrorWithCache_fallsBackToCachedPosts', () async {
      when(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenThrow(const NetworkException());
      when(() => local.readCachedPosts()).thenAnswer((_) async => cachedPosts);

      final result = await repository.fetchPosts(limit: 10, skip: 0);

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull?.posts.single.id, 99);
      expect(result.valueOrNull?.hasReachedEnd, isTrue);
    });

    test('fetchPosts_onNetworkErrorMidPagination_doesNotUseTheCache', () async {
      when(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenThrow(const NetworkException());

      final result = await repository.fetchPosts(limit: 10, skip: 20);

      expect(result.failureOrNull, isA<NetworkFailure>());
      verifyNever(() => local.readCachedPosts());
    });

    test('fetchPosts_onNetworkErrorWhileSearching_doesNotUseTheCache', () async {
      when(() => remote.searchPosts(
            query: any(named: 'query'),
            limit: any(named: 'limit'),
            skip: any(named: 'skip'),
          ),).thenThrow(const NetworkException());

      final result = await repository.fetchPosts(limit: 10, skip: 0, query: 'love');

      expect(result.failureOrNull, isA<NetworkFailure>());
      verifyNever(() => local.readCachedPosts());
    });

    test('fetchPosts_onTimeout_returnsTimeoutFailure', () async {
      when(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenThrow(const RequestTimeoutException());

      final result = await repository.fetchPosts(limit: 10, skip: 0);

      expect(result.failureOrNull, isA<TimeoutFailure>());
    });

    test('fetchPosts_on401_returnsUnauthorizedFailure', () async {
      when(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenThrow(const ApiException('Unauthorized', statusCode: 401));

      final result = await repository.fetchPosts(limit: 10, skip: 0);

      expect(result.failureOrNull, isA<UnauthorizedFailure>());
    });

    test('fetchPosts_on500_returnsServerFailureWithTheStatusCode', () async {
      when(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenThrow(const ApiException('Boom', statusCode: 502));

      final result = await repository.fetchPosts(limit: 10, skip: 0);

      final failure = result.failureOrNull;
      expect(failure, isA<ServerFailure>());
      expect((failure! as ServerFailure).statusCode, 502);
    });

    test('fetchPosts_onMalformedJson_returnsParsingFailure', () async {
      when(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenThrow(const ParsingException());

      final result = await repository.fetchPosts(limit: 10, skip: 0);

      expect(result.failureOrNull, isA<ParsingFailure>());
    });

    test('fetchPosts_onUnexpectedError_returnsUnknownFailure', () async {
      when(() => remote.getPosts(limit: any(named: 'limit'), skip: any(named: 'skip')))
          .thenThrow(StateError('unexpected'));

      final result = await repository.fetchPosts(limit: 10, skip: 0);

      expect(result.failureOrNull, isA<UnknownFailure>());
    });
  });

  group('fetchPostById', () {
    test('fetchPostById_onSuccess_returnsThePost', () async {
      when(() => remote.getPostById(any()))
          .thenAnswer((_) async => PostModel.fromJson(Fixtures.post(id: 7)));

      final result = await repository.fetchPostById(7);

      expect(result.valueOrNull?.id, 7);
      verify(() => remote.getPostById(7)).called(1);
    });

    test('fetchPostById_on404_returnsServerFailure', () async {
      when(() => remote.getPostById(any()))
          .thenThrow(const ApiException('Not found', statusCode: 404));

      final result = await repository.fetchPostById(999999);

      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('fetchPostById_onNetworkError_returnsNetworkFailure', () async {
      when(() => remote.getPostById(any())).thenThrow(const NetworkException());

      final result = await repository.fetchPostById(1);

      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });
}
