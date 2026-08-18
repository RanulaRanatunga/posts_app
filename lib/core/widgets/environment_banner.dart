import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../theme/app_colors.dart';

class EnvironmentBanner extends StatelessWidget {
  const EnvironmentBanner({required this.config, required this.child, super.key});

  final AppConfig config;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!config.environment.showEnvironmentBanner) return child;

    return Banner(
      message: config.environment.label,
      location: BannerLocation.topEnd,
      color: config.environment == Environment.dev
          ? AppColors.primaryDark
          : AppColors.warning,
      child: child,
    );
  }
}
