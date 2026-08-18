import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/features/posts/domain/entities/post.dart';
import 'package:posts_app/features/posts/presentation/bloc/posts_bloc.dart';

void main() {
  List<Post> postsOfLength(int length) => List<Post>.generate(
        length,
        (index) => Post(id: index + 1, title: 'Title ${index + 1}', body: 'Body'),
      );

  PostsState stateWith({required int postCount, String query = ''}) => PostsState(
        status: PostsStatus.success,
        posts: postsOfLength(postCount),
        query: query,
        total: postCount,
      );

  group('featured / recent split', () {
    test('featuredPosts_withEnoughPosts_takesTheFirstFive', () {
      final state = stateWith(postCount: 10);

      expect(state.showsFeaturedSection, isTrue);
      expect(state.featuredPosts, hasLength(PostsState.featuredCount));
      expect(state.featuredPosts.first.id, 1);
      expect(state.featuredPosts.last.id, 5);
    });

    test('recentPosts_withEnoughPosts_holdsTheRemainder', () {
      final state = stateWith(postCount: 10);

      expect(state.recentPosts, hasLength(5));
      expect(state.recentPosts.first.id, 6);
    });

    test('featuredAndRecent_together_coverEveryPostExactlyOnce', () {
      final state = stateWith(postCount: 17);

      final combined = <Post>[...state.featuredPosts, ...state.recentPosts];

      expect(combined, hasLength(17));
      expect(
        combined.map((post) => post.id).toSet(),
        state.posts.map((post) => post.id).toSet(),
      );
    });

    test('featuredPosts_atExactlyTheThreshold_isSuppressed', () {
      // Five posts would fill the carousel and leave "Recent Posts" empty.
      final state = stateWith(postCount: PostsState.featuredCount);

      expect(state.showsFeaturedSection, isFalse);
      expect(state.featuredPosts, isEmpty);
      expect(state.recentPosts, hasLength(PostsState.featuredCount));
    });

    test('featuredPosts_withTooFewPosts_isSuppressedAndAllGoToRecent', () {
      final state = stateWith(postCount: 3);

      expect(state.showsFeaturedSection, isFalse);
      expect(state.featuredPosts, isEmpty);
      expect(state.recentPosts, hasLength(3));
    });

    test('featuredPosts_whileSearching_isSuppressed', () {
      // Splitting matches across two sections makes results hard to scan.
      final state = stateWith(postCount: 20, query: 'love');

      expect(state.showsFeaturedSection, isFalse);
      expect(state.featuredPosts, isEmpty);
      expect(state.recentPosts, hasLength(20));
    });

    test('recentPosts_withNoPosts_isEmpty', () {
      const state = PostsState(status: PostsStatus.success);

      expect(state.featuredPosts, isEmpty);
      expect(state.recentPosts, isEmpty);
      expect(state.isEmpty, isTrue);
    });
  });
}
