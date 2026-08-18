import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/config/app_config.dart';
import 'core/di/injector.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/environment_banner.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/splash_page.dart';
import 'features/posts/domain/repositories/posts_repository.dart';
import 'features/posts/presentation/bloc/posts_bloc.dart';
import 'features/shell/presentation/home_shell.dart';

class PostsApp extends StatelessWidget {
  const PostsApp({required this.config, super.key});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => BlocProvider<AuthBloc>(
        create: (_) => AuthBloc(repository: sl<AuthRepository>())
          ..add(const AuthSessionRestoreRequested()),
        child: MaterialApp(
          title: config.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          builder: (context, child) => EnvironmentBanner(
            config: config,
            child: child ?? const SizedBox.shrink(),
          ),
          home: const _AuthGate(),
        ),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) {
        return switch (state.status) {
          AuthStatus.unknown => const SplashPage(),
          AuthStatus.unauthenticated => const LoginPage(),
          AuthStatus.authenticated => BlocProvider<PostsBloc>(
              key: ValueKey<int?>(state.user?.id),
              create: (_) => PostsBloc(
                repository: sl<PostsRepository>(),
                config: sl<AppConfig>(),
              ),
              child: const HomeShell(),
            ),
        };
      },
    );
  }
}
