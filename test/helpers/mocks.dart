import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mocktail/mocktail.dart';
import 'package:posts_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:posts_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:posts_app/features/auth/data/models/auth_session_model.dart';
import 'package:posts_app/features/auth/data/models/user_model.dart';
import 'package:posts_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:posts_app/features/posts/data/datasources/posts_local_data_source.dart';
import 'package:posts_app/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:posts_app/features/posts/data/models/post_model.dart';
import 'package:posts_app/features/posts/domain/repositories/posts_repository.dart';

class MockDio extends Mock implements Dio {}

class MockSecureStorage extends Mock implements FlutterSecureStorage {}

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class MockAuthRepository extends Mock implements AuthRepository {}

class MockPostsRemoteDataSource extends Mock implements PostsRemoteDataSource {}

class MockPostsLocalDataSource extends Mock implements PostsLocalDataSource {}

class MockPostsRepository extends Mock implements PostsRepository {}

/// mocktail needs a fallback instance for every non-nullable custom type used
/// with `any()` / `captureAny()`. Registering them all in one place keeps the
/// suites from failing with an opaque `StateError` when a new matcher is added.
///
/// Safe to call from multiple `setUpAll`s — re-registering is a no-op overwrite.
void registerCommonFallbacks() {
  registerFallbackValue('');
  registerFallbackValue(0);
  registerFallbackValue(Options());
  registerFallbackValue(RequestOptions(path: '/'));
  registerFallbackValue(<String, dynamic>{});
  registerFallbackValue(<PostModel>[]);
  registerFallbackValue(_fallbackSession);
}

const UserModel _fallbackUser = UserModel(
  id: 0,
  username: '',
  email: '',
  firstName: '',
  lastName: '',
);

const AuthSessionModel _fallbackSession = AuthSessionModel(
  user: _fallbackUser,
  accessToken: '',
);
