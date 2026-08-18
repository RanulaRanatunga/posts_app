import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/posts_repository.dart';
import '../bloc/post_detail_cubit.dart';

class PostDetailPage extends StatelessWidget {
  const PostDetailPage({required this.postId, this.initialPost, super.key});

  final int postId;

  final Post? initialPost;

  static Route<void> route({required Post post}) {
    return MaterialPageRoute<void>(
      builder: (_) => PostDetailPage(postId: post.id, initialPost: post),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PostDetailCubit>(
      create: (_) => PostDetailCubit(
        repository: sl<PostsRepository>(),
        initialPost: initialPost,
      )..load(postId),
      child: _PostDetailView(postId: postId),
    );
  }
}

class _PostDetailView extends StatelessWidget {
  const _PostDetailView({required this.postId});

  final int postId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Post'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          tooltip: 'Back',
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<PostDetailCubit, PostDetailState>(
          builder: (context, state) {
            final post = state.post;

            if (state.status == PostDetailStatus.loading && post == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (post == null) {
              return AppErrorView(
                failure: state.failure ?? const UnknownFailure(),
                onRetry: () => context.read<PostDetailCubit>().load(postId),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    height: 160,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: AppGradients.featuredPlaceholder,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.menu_book_rounded,
                        size: 40,
                        color: AppColors.white.withOpacity(0.85),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  Row(
                    children: <Widget>[
                      AppAvatar(
                        initials: post.authorInitials,
                        size: AppSizes.avatarSm,
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.secondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        post.authorLabel,
                        style: AppTextStyles.meta.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  Text(post.title, style: AppTextStyles.heading),
                  const SizedBox(height: AppSpacing.sm),

                  Row(
                    children: <Widget>[
                      _Stat(
                        icon: Icons.favorite_rounded,
                        label: '${post.likes}',
                        color: AppColors.critical,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      _Stat(
                        icon: Icons.thumb_down_outlined,
                        label: '${post.dislikes}',
                      ),
                      const SizedBox(width: AppSpacing.md),
                      _Stat(
                        icon: Icons.visibility_outlined,
                        label: '${post.views}',
                      ),
                    ],
                  ),

                  if (post.tags.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: post.tags
                          .map((tag) => _TagChip(tag: tag))
                          .toList(growable: false),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.lg),
                  const Divider(),
                  const SizedBox(height: AppSpacing.lg),

                  Text(
                    post.body,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.onSurface,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.tag});

  final String tag;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        '#$tag',
        style: AppTextStyles.meta.copyWith(color: AppColors.primary),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.label,
    this.color = AppColors.secondary,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: color),
        const SizedBox(width: AppSpacing.xxs),
        Text(label, style: AppTextStyles.meta),
      ],
    );
  }
}
