import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_exception_mapper.dart';
import '../models/post_model.dart';
import '../models/posts_page_model.dart';

abstract interface class PostsRemoteDataSource {
  Future<PostsPageModel> getPosts({required int limit, required int skip});

  Future<PostsPageModel> searchPosts({
    required String query,
    required int limit,
    required int skip,
  });

  Future<PostModel> getPostById(int id);
}

class PostsRemoteDataSourceImpl implements PostsRemoteDataSource {
  PostsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<PostsPageModel> getPosts({required int limit, required int skip}) {
    return _page(
      ApiEndpoints.posts,
      <String, dynamic>{'limit': limit, 'skip': skip},
    );
  }

  @override
  Future<PostsPageModel> searchPosts({
    required String query,
    required int limit,
    required int skip,
  }) {
    return _page(
      ApiEndpoints.searchPosts,
      <String, dynamic>{'q': query, 'limit': limit, 'skip': skip},
    );
  }

  @override
  Future<PostModel> getPostById(int id) async {
    try {
      final response = await _dio.get<dynamic>(ApiEndpoints.postById(id));
      return PostModel.fromJson(_asMap(response.data));
    } on DioException catch (error) {
      throw mapDioException(error);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ParsingException('Could not read the post response');
    }
  }

  Future<PostsPageModel> _page(
    String path,
    Map<String, dynamic> queryParameters,
  ) async {
    try {
      final response = await _dio.get<dynamic>(path, queryParameters: queryParameters);
      return PostsPageModel.fromJson(_asMap(response.data));
    } on DioException catch (error) {
      throw mapDioException(error);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ParsingException('Could not read the posts response');
    }
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const ParsingException('Expected a JSON object');
  }
}
