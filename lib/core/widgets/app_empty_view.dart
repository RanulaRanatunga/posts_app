import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    super.key,
  });

  final String title;
  final String? message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 44.r, color: AppColors.line),
            SizedBox(height: AppSpacing.md.h),
            Text(title, style: AppTextStyles.sectionTitle, textAlign: TextAlign.center),
            if (message != null) ...<Widget>[
              SizedBox(height: AppSpacing.xs.h),
              Text(message!, style: AppTextStyles.body, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}
