import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({this.glyphSize = 34, super.key});

  final double glyphSize;

  @override
  Widget build(BuildContext context) {
    final double scaledGlyph = glyphSize.r;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: scaledGlyph + 14.r,
          height: scaledGlyph + 14.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.16),
            borderRadius: BorderRadius.circular(AppRadius.md.r),
          ),
          child: Icon(
            Icons.newspaper_rounded,
            size: scaledGlyph,
            color: AppColors.white,
          ),
        ),
        SizedBox(height: AppSpacing.sm.h),
        const Text('NewsBay', style: AppTextStyles.wordmark),
      ],
    );
  }
}
