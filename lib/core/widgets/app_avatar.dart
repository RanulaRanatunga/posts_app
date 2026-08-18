import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    required this.initials,
    this.size = 36,
    this.backgroundColor = AppColors.primary,
    this.foregroundColor = AppColors.white,
    super.key,
  });

  final String initials;
  final double size;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final double scaledSize = size.r;
    return Container(
      width: scaledSize,
      height: scaledSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: Text(
        initials,
        style: TextStyle(
          color: foregroundColor,
          fontSize: (size * 0.36).sp,
          fontWeight: FontWeight.w600,
          height: 1,
        ),
      ),
    );
  }
}
