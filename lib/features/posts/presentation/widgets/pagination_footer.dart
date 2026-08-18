import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

class PaginationFooter extends StatelessWidget {
  const PaginationFooter({
    required this.isLoadingMore,
    required this.hasReachedEnd,
    required this.failure,
    required this.onRetry,
    required this.hasPosts,
    super.key,
  });

  final bool isLoadingMore;
  final bool hasReachedEnd;
  final Failure? failure;
  final VoidCallback onRetry;
  final bool hasPosts;

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg.h),
        child: Center(
          child: SizedBox(
            width: 20.r,
            height: 20.r,
            child: const CircularProgressIndicator(strokeWidth: 2.4),
          ),
        ),
      );
    }

    if (failure != null) {
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg.w,
          vertical: AppSpacing.md.h,
        ),
        child: Column(
          children: <Widget>[
            Text(
              failure!.message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
            SizedBox(height: AppSpacing.xs.h),
            TextButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, size: 18.r),
              label: const Text('Load more'),
            ),
          ],
        ),
      );
    }

    if (hasReachedEnd && hasPosts) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg.h),
        child: const Center(child: Text("That's everything", style: AppTextStyles.meta)),
      );
    }

    return SizedBox(height: AppSpacing.lg.h);
  }
}
