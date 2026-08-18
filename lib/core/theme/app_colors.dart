import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF41AC85);
  static const Color primaryDark = Color(0xFF093726);
  static const Color primaryGradientEnd = Color(0xFF0E7570);
  static const Color white = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFF6C6C78);
  static const Color onSurface = Color(0xFF131317);
  static const Color line = Color(0xFFE5E5E5);
  static const Color surface = Color(0xFFF5F5F5);
  static const Color critical = Color(0xFFEB5A5A);
  static const Color warning = Color(0xFFFABE3C);
  static const Color success = Color(0xFFA4D325);
  static const Color primarySurface = Color(0xFFEAF6F1);
  static const Color criticalSurface = Color(0xFFFDEDED);
  static const Color placeholder = Color(0xFF9E9EA7);
}

abstract final class AppGradients {
  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[AppColors.primary, AppColors.primaryGradientEnd],
  );

  static const LinearGradient featuredPlaceholder = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[AppColors.primary, Color(0xFF2F9A7C)],
  );
}
