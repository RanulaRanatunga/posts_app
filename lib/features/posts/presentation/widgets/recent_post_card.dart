import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../domain/entities/post.dart';

class RecentPostCard extends StatelessWidget {
  const RecentPostCard({required this.post, required this.onTap, super.key});

  final Post post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Post: ${post.title}',
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          child: Container(
            padding: EdgeInsets.all(AppSpacing.md.r),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    AppAvatar(
                      initials: post.authorInitials,
                      size: AppSizes.avatarSm,
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.secondary,
                    ),
                    SizedBox(width: AppSpacing.xs.w),
                    Expanded(
                      child: Text(
                        post.authorLabel,
                        style: AppTextStyles.meta.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm.h),
                Text(
                  post.title,
                  style: AppTextStyles.cardTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: AppSpacing.xxs.h),
                Text(
                  post.body,
                  style: AppTextStyles.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: AppSpacing.sm.h),
                Row(
                  children: <Widget>[
                    _Metric(
                      icon: Icons.favorite_rounded,
                      value: '${post.likes}',
                      color: AppColors.critical,
                    ),
                    SizedBox(width: AppSpacing.md.w),
                    _Metric(
                      icon: Icons.chat_bubble_outline_rounded,
                      value: '${post.dislikes}',
                    ),
                    SizedBox(width: AppSpacing.md.w),
                    _Metric(
                      icon: Icons.visibility_outlined,
                      value: '${post.views}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.value,
    this.color = AppColors.secondary,
  });

  final IconData icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14.r, color: color),
        SizedBox(width: AppSpacing.xxs.w),
        Text(value, style: AppTextStyles.meta),
      ],
    );
  }
}
