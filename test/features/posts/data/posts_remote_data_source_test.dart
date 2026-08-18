import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/features/posts/data/datasources/posts_remote_data_source.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/mocks.dart';

void main() {
  late MockDio dio;
  late PostsRemoteDataSourceImpl dataSource;

  setUpAll(registerCommonFallbacks);

  setUp(() {
    dio = MockDio();
    dataSource = PostsRemoteDataSourceImpl(dio);
  });

  Response<dynamic> okResponse(Object? data, {String path = '/posts'}) => Response<dynamic>(
        requestOptions: RequestOptions(path: path),
        statusCode: 200,
        data: data,
      );

  void stubGet(Object? data) {
    when(
      () => dio.get<dynamic>(any(), queryParameters: any(named: 'queryParameters')),
    ).thenAnswer((_) async => okResponse(data));
  }

  group('getPosts', () {
    test('getPosts_buildsTheLimitAndSkipQueryParameters', () async {
      stubGet(Fixtures.postsPage());

      await dataSource.getPosts(limit: 15, skip: 30);

      final captured = verify(
        () => dio.get<dynamic>(
          captureAny(),
          queryParameters: captureAny(named: 'queryParameters'),
        ),
      ).captured;

      expect(captured[0], '/posts');
      expect(captured[1], <String, dynamic>{'limit': 15, 'skip': 30});
    });

    test('getPosts_withValidResponse_returnsAParsedPage', () async {
      stubGet(Fixtures.postsPage(count: 3, total: 251));

      final page = await dataSource.getPosts(limit: 10, skip: 0);

      expect(page.posts, hasLength(3));
      expect(page.total, 251);
    });

    test('getPosts_onDioConnectionError_throwsNetworkException', () async {
      when(
        () => dio.get<dynamic>(any(), queryParameters: any(named: 'queryParameters')),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/posts'),
          type: DioExceptionType.connectionError,
        ),
      );

      expect(
        () => dataSource.getPosts(limit: 10, skip: 0),
        throwsA(isA<NetworkException>()),
      );
    });

    test('getPosts_onHttpError_throwsApiExceptionWithStatusCode', () async {
      when(
        () => dio.get<dynamic>(any(), queryParameters: any(named: 'queryParameters')),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/posts'),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/posts'),
            statusCode: 500,
          ),
        ),
      );

      await expectLater(
        dataSource.getPosts(limit: 10, skip: 0),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });

    test('getPosts_onNonObjectBody_throwsParsingException', () async {
      stubGet('a plain string, not JSON');

      expect(
        () => dataSource.getPosts(limit: 10, skip: 0),
        throwsA(isA<ParsingException>()),
      );
    });

    test('getPosts_onMalformedEnvelope_throwsParsingException', () async {
      stubGet(<String, dynamic>{'unexpected': true});

      expect(
        () => dataSource.getPosts(limit: 10, skip: 0),
        throwsA(isA<ParsingException>()),
      );
    });
  });

  group('searchPosts', () {
    test('searchPosts_hitsTheSearchEndpointWithTheQueryParameter', () async {
      stubGet(Fixtures.postsPage());

      await dataSource.searchPosts(query: 'love', limit: 10, skip: 20);

      final captured = verify(
        () => dio.get<dynamic>(
          captureAny(),
          queryParameters: captureAny(named: 'queryParameters'),
        ),
      ).captured;

      expect(captured[0], '/posts/search');
      expect(
        captured[1],
        <String, dynamic>{'q': 'love', 'limit': 10, 'skip': 20},
      );
    });

    test('searchPosts_withNoMatches_returnsAnEmptyPage', () async {
      stubGet(Fixtures.emptyPostsPage());

      final page = await dataSource.searchPosts(query: 'zzzz', limit: 10, skip: 0);

      expect(page.posts, isEmpty);
      expect(page.total, 0);
    });
  });

  group('getPostById', () {
    test('getPostById_buildsThePathFromTheId', () async {
      when(() => dio.get<dynamic>(any()))
          .thenAnswer((_) async => okResponse(Fixtures.post(id: 7), path: '/posts/7'));

      final post = await dataSource.getPostById(7);

      expect(post.id, 7);
      verify(() => dio.get<dynamic>('/posts/7')).called(1);
    });

    test('getPostById_onNotFound_throwsApiExceptionWith404', () async {
      when(() => dio.get<dynamic>(any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/posts/999999'),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/posts/999999'),
            statusCode: 404,
          ),
        ),
      );

      await expectLater(
        dataSource.getPostById(999999),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404)),
      );
    });
  });
}
