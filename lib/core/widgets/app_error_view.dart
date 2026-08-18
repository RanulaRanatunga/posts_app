import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../error/failures.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

class AppErrorView extends StatelessWidget {
  const AppErrorView({required this.failure, this.onRetry, super.key});

  final Failure failure;
  final VoidCallback? onRetry;

  IconData get _icon => switch (failure) {
        NetworkFailure() => Icons.wifi_off_rounded,
        TimeoutFailure() => Icons.hourglass_empty_rounded,
        UnauthorizedFailure() || InvalidCredentialsFailure() => Icons.lock_outline_rounded,
        ServerFailure() => Icons.cloud_off_rounded,
        ParsingFailure() || CacheFailure() || UnknownFailure() => Icons.error_outline_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xl.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(_icon, size: 44.r, color: AppColors.line),
            SizedBox(height: AppSpacing.md.h),
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
            if (onRetry != null) ...<Widget>[
              SizedBox(height: AppSpacing.md.h),
              TextButton.icon(
                onPressed: onRetry,
                icon: Icon(Icons.refresh_rounded, size: 18.r),
                label: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
