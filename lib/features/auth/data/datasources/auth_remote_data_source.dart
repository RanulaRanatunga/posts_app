import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/auth_interceptor.dart';
import '../../../../core/network/dio_exception_mapper.dart';
import '../models/auth_session_model.dart';
import '../models/user_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> login({
    required String username,
    required String password,
  });

  Future<UserModel> fetchCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  static const int _tokenLifetimeMinutes = 30;

  @override
  Future<AuthSessionModel> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        ApiEndpoints.login,
        data: <String, dynamic>{
          'username': username,
          'password': password,
          'expiresInMins': _tokenLifetimeMinutes,
        },
        options: Options(extra: const <String, dynamic>{AuthInterceptor.skipAuthKey: true}),
      );
      return AuthSessionModel.fromLoginResponse(_asMap(response.data));
    } on DioException catch (error) {
      throw mapDioException(error);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ParsingException('Could not read the login response');
    }
  }

  @override
  Future<UserModel> fetchCurrentUser() async {
    try {
      final response = await _dio.get<dynamic>(ApiEndpoints.currentUser);
      return UserModel.fromJson(_asMap(response.data));
    } on DioException catch (error) {
      throw mapDioException(error);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ParsingException('Could not read the current user response');
    }
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw const ParsingException('Expected a JSON object');
  }
}
