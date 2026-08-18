import 'dart:convert';

import 'package:hive/hive.dart';

import '../../../../core/error/exceptions.dart';
import '../models/post_model.dart';

abstract interface class PostsLocalDataSource {
  Future<void> cacheFirstPage(List<PostModel> posts);

  Future<List<PostModel>> readCachedPosts();

  Future<void> clear();
}

class HivePostsLocalDataSource implements PostsLocalDataSource {
  HivePostsLocalDataSource(this._box);

  static const String boxName = 'posts_cache';
  static const String firstPageKey = 'first_page';

  final Box<String> _box;

  @override
  Future<void> cacheFirstPage(List<PostModel> posts) async {
    try {
      final encoded = jsonEncode(
        posts.map((post) => post.toJson()).toList(growable: false),
      );
      await _box.put(firstPageKey, encoded);
    } catch (_) {
      throw const CacheException('Could not cache posts');
    }
  }

  @override
  Future<List<PostModel>> readCachedPosts() async {
    final String? raw;
    try {
      raw = _box.get(firstPageKey);
    } catch (_) {
      throw const CacheException('Could not read cached posts');
    }
    if (raw == null || raw.isEmpty) return const <PostModel>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <PostModel>[];
      return decoded
          .whereType<Map<dynamic, dynamic>>()
          .map((item) => PostModel.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false);
    } catch (_) {
      await clear();
      return const <PostModel>[];
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _box.delete(firstPageKey);
    } catch (_) {
      throw const CacheException('Could not clear the posts cache');
    }
  }
}
