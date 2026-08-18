import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/post.dart';

class FeaturedPostCard extends StatelessWidget {
  const FeaturedPostCard({required this.post, required this.onTap, super.key});

  final Post post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.featuredCardWidth.w,
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const _MediaPlaceholder(),
                Padding(
                  padding: EdgeInsets.all(AppSpacing.sm.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SizedBox(
                        height: 40.h,
                        child: Text(
                          post.title,
                          style: AppTextStyles.cardTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs.h),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.person_outline_rounded,
                            size: 14.r,
                            color: AppColors.secondary,
                          ),
                          SizedBox(width: AppSpacing.xxs.w),
                          Expanded(
                            child: Text(
                              post.authorLabel,
                              style: AppTextStyles.meta,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: AppSpacing.xs.w),
                          Icon(
                            Icons.favorite_rounded,
                            size: 14.r,
                            color: AppColors.critical,
                          ),
                          SizedBox(width: AppSpacing.xxs.w),
                          Text('${post.likes}', style: AppTextStyles.meta),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MediaPlaceholder extends StatelessWidget {
  const _MediaPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.featuredMediaHeight.h,
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AppGradients.featuredPlaceholder),
      child: Center(
        child: Icon(
          Icons.menu_book_rounded,
          size: 30.r,
          color: AppColors.white.withOpacity(0.85),
        ),
      ),
    );
  }
}
