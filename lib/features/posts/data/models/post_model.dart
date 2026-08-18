import '../../../../core/error/exceptions.dart';
import '../../domain/entities/post.dart';

class PostModel extends Post {
  const PostModel({
    required super.id,
    required super.title,
    required super.body,
    super.tags,
    super.likes,
    super.dislikes,
    super.views,
    super.userId,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! int) {
      throw const ParsingException('Post payload is missing a numeric id');
    }

    final reactions = json['reactions'];
    final int likes;
    final int dislikes;
    if (reactions is Map) {
      likes = _asInt(reactions['likes']);
      dislikes = _asInt(reactions['dislikes']);
    } else {
      likes = _asInt(reactions);
      dislikes = 0;
    }

    return PostModel(
      id: id,
      title: _asString(json['title']),
      body: _asString(json['body']),
      tags: _asStringList(json['tags']),
      likes: likes,
      dislikes: dislikes,
      views: _asInt(json['views']),
      userId: json['userId'] is int ? json['userId'] as int : null,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'body': body,
        'tags': tags,
        'reactions': <String, dynamic>{'likes': likes, 'dislikes': dislikes},
        'views': views,
        'userId': userId,
      };

  static String _asString(Object? value) => value is String ? value : '';

  static int _asInt(Object? value) => switch (value) {
        final int v => v,
        final double v => v.round(),
        final String v => int.tryParse(v) ?? 0,
        _ => 0,
      };

  static List<String> _asStringList(Object? value) {
    if (value is! List) return const <String>[];
    return value.whereType<String>().toList(growable: false);
  }
}
