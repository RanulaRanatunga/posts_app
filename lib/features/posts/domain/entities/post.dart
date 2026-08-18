import 'package:equatable/equatable.dart';

class Post extends Equatable {
  const Post({
    required this.id,
    required this.title,
    required this.body,
    this.tags = const <String>[],
    this.likes = 0,
    this.dislikes = 0,
    this.views = 0,
    this.userId,
  });

  final int id;
  final String title;
  final String body;
  final List<String> tags;
  final int likes;
  final int dislikes;
  final int views;
  final int? userId;

  String get authorLabel => userId == null ? 'Unknown author' : 'User $userId';

  String get authorInitials => userId == null ? '?' : 'U';

  @override
  List<Object?> get props =>
      <Object?>[id, title, body, tags, likes, dislikes, views, userId];
}
