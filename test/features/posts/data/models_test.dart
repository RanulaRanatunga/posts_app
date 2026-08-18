import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/features/posts/data/models/post_model.dart';
import 'package:posts_app/features/posts/data/models/posts_page_model.dart';
import 'package:posts_app/features/posts/domain/entities/post.dart';
import 'package:posts_app/features/posts/domain/entities/posts_page.dart';

import '../../../helpers/fixtures.dart';

void main() {
  group('PostModel', () {
    test('fromJson_withValidPayload_mapsEveryField', () {
      final model = PostModel.fromJson(Fixtures.post());

      expect(model.id, 1);
      expect(model.title, isNotEmpty);
      expect(model.body, isNotEmpty);
      expect(model.tags, <String>['history', 'american', 'crime']);
      expect(model.likes, 192);
      expect(model.dislikes, 25);
      expect(model.views, 305);
      expect(model.userId, 121);
    });

    test('fromJson_withReactionsAsBareInt_treatsItAsTheLikeCount', () {
      // The endpoint previously returned `reactions: 12`. Both shapes must work.
      final json = Fixtures.post()..['reactions'] = 12;

      final model = PostModel.fromJson(json);

      expect(model.likes, 12);
      expect(model.dislikes, 0);
    });

    test('fromJson_withMissingReactions_defaultsToZero', () {
      final json = Fixtures.post()..remove('reactions');

      final model = PostModel.fromJson(json);

      expect(model.likes, 0);
      expect(model.dislikes, 0);
    });

    test('fromJson_withMissingId_throwsParsingException', () {
      final json = Fixtures.post()..remove('id');

      expect(() => PostModel.fromJson(json), throwsA(isA<ParsingException>()));
    });

    test('fromJson_withNonStringTags_skipsThem', () {
      final json = Fixtures.post()..['tags'] = <dynamic>['ok', 42, null];

      expect(PostModel.fromJson(json).tags, <String>['ok']);
    });

    test('fromJson_withTagsNotAList_defaultsToEmpty', () {
      final json = Fixtures.post()..['tags'] = 'history';

      expect(PostModel.fromJson(json).tags, isEmpty);
    });

    test('fromJson_withNumericStringViews_coercesToInt', () {
      final json = Fixtures.post()..['views'] = '77';

      expect(PostModel.fromJson(json).views, 77);
    });

    test('fromJson_withNullUserId_leavesItNull', () {
      final json = Fixtures.post()..['userId'] = null;

      expect(PostModel.fromJson(json).userId, isNull);
    });

    test('toJson_thenFromJson_roundTripsWithoutLoss', () {
      final original = PostModel.fromJson(Fixtures.post());
      final restored = PostModel.fromJson(original.toJson());

      expect(restored, equals(original));
    });

    test('equality_isValueBased', () {
      expect(
        PostModel.fromJson(Fixtures.post()),
        equals(PostModel.fromJson(Fixtures.post())),
      );
      expect(
        PostModel.fromJson(Fixtures.post(id: 1)),
        isNot(equals(PostModel.fromJson(Fixtures.post(id: 2)))),
      );
    });
  });

  group('PostsPageModel', () {
    test('fromJson_withValidEnvelope_mapsPostsAndPaginationMetadata', () {
      final page = PostsPageModel.fromJson(Fixtures.postsPage(count: 2, total: 251));

      expect(page.posts, hasLength(2));
      expect(page.total, 251);
      expect(page.skip, 0);
      expect(page.limit, 10);
    });

    test('fromJson_withMissingPostsArray_throwsParsingException', () {
      expect(
        () => PostsPageModel.fromJson(const <String, dynamic>{'total': 1}),
        throwsA(isA<ParsingException>()),
      );
    });

    test('fromJson_withNoMatches_returnsAnEmptyPageNotAnError', () {
      // The search endpoint answers "no results" with 200 + an empty array.
      final page = PostsPageModel.fromJson(Fixtures.emptyPostsPage());

      expect(page.posts, isEmpty);
      expect(page.total, 0);
    });

    test('fromJson_withNonObjectEntries_skipsThem', () {
      final json = Fixtures.postsPage(count: 1)
        ..['posts'] = <dynamic>[Fixtures.post(), 'garbage', null];

      expect(PostsPageModel.fromJson(json).posts, hasLength(1));
    });
  });

  group('PostsPage.hasReachedEnd', () {
    List<Post> postsOfLength(int length) => List<Post>.generate(
          length,
          (index) => Post(id: index, title: 't$index', body: 'b$index'),
        );

    test('hasReachedEnd_whenMoreRemain_isFalse', () {
      final page = PostsPage(posts: postsOfLength(10), total: 251, skip: 0, limit: 10);
      expect(page.hasReachedEnd, isFalse);
    });

    test('hasReachedEnd_onTheFinalPage_isTrue', () {
      final page = PostsPage(posts: postsOfLength(1), total: 251, skip: 250, limit: 10);
      expect(page.hasReachedEnd, isTrue);
    });

    test('hasReachedEnd_withAnEmptyPage_isTrueEvenIfTotalDisagrees', () {
      // Guards against paging forever when the server over-reports `total`.
      const page = PostsPage(posts: <Post>[], total: 999, skip: 0, limit: 10);
      expect(page.hasReachedEnd, isTrue);
    });
  });
}
