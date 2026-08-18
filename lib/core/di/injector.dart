import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/posts/data/datasources/posts_local_data_source.dart';
import '../../features/posts/data/datasources/posts_remote_data_source.dart';
import '../../features/posts/data/repositories/posts_repository_impl.dart';
import '../../features/posts/domain/repositories/posts_repository.dart';
import '../config/app_config.dart';
import '../network/dio_factory.dart';
import '../storage/token_store.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies(AppConfig config) async {
  await Hive.initFlutter();
  final postsBox = await Hive.openBox<String>(HivePostsLocalDataSource.boxName);

  sl
    ..registerSingleton<AppConfig>(config)
    ..registerSingleton<FlutterSecureStorage>(
      const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
        iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
      ),
    )
    ..registerSingleton<Box<String>>(postsBox);

  sl.registerSingleton<AuthLocalDataSource>(
    AuthLocalDataSourceImpl(sl<FlutterSecureStorage>()),
  );
  sl.registerSingleton<TokenStore>(sl<AuthLocalDataSource>());

  sl.registerSingleton<Dio>(
    DioFactory.create(config: config, tokenStore: sl<TokenStore>()),
  );

  sl
    ..registerSingleton<AuthRemoteDataSource>(AuthRemoteDataSourceImpl(sl<Dio>()))
    ..registerSingleton<PostsRemoteDataSource>(PostsRemoteDataSourceImpl(sl<Dio>()))
    ..registerSingleton<PostsLocalDataSource>(
      HivePostsLocalDataSource(sl<Box<String>>()),
    );

  sl
    ..registerSingleton<AuthRepository>(
      AuthRepositoryImpl(
        remote: sl<AuthRemoteDataSource>(),
        local: sl<AuthLocalDataSource>(),
      ),
    )
    ..registerSingleton<PostsRepository>(
      PostsRepositoryImpl(
        remote: sl<PostsRemoteDataSource>(),
        local: sl<PostsLocalDataSource>(),
      ),
    );
}

Future<void> resetDependencies() => sl.reset();
