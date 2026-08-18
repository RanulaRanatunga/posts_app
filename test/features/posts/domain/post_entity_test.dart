import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/features/posts/domain/entities/post.dart';

void main() {
  group('Post author display', () {
    test('authorLabel_withUserId_rendersTheId', () {
      const post = Post(id: 1, title: 't', body: 'b', userId: 121);
      expect(post.authorLabel, 'User 121');
    });

    test('authorLabel_withoutUserId_fallsBackToUnknown', () {
      const post = Post(id: 1, title: 't', body: 'b');
      expect(post.authorLabel, 'Unknown author');
    });

    test('authorInitials_withoutUserId_returnsAPlaceholder', () {
      const post = Post(id: 1, title: 't', body: 'b');
      expect(post.authorInitials, '?');
    });
  });
}
