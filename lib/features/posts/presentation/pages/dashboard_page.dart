import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/greeting.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/post.dart';
import '../bloc/posts_bloc.dart';
import '../widgets/featured_post_card.dart';
import '../widgets/pagination_footer.dart';
import '../widgets/posts_search_field.dart';
import '../widgets/recent_post_card.dart';
import 'post_detail_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ScrollController _scrollController = ScrollController();

  static const double _loadMoreThreshold = 400;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<PostsBloc>().add(const PostsStarted());
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      context.read<PostsBloc>().add(const PostsNextPageRequested());
    }
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<PostsBloc>()..add(const PostsRefreshRequested());
    await bloc.stream.firstWhere((state) => !state.isRefreshing);
  }

  void _openPost(Post post) {
    Navigator.of(context).push(PostDetailPage.route(post: post));
  }

  void _comingSoon(String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label is coming soon.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<PostsBloc, PostsState>(
          builder: (context, state) {
            return RefreshIndicator(
              onRefresh: _onRefresh,
              color: AppColors.primary,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: <Widget>[
                  const SliverToBoxAdapter(child: _GreetingHeader()),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.md,
                      ),
                      child: PostsSearchField(
                        initialValue: state.query,
                        onChanged: (query) => context
                            .read<PostsBloc>()
                            .add(PostsSearchQueryChanged(query)),
                      ),
                    ),
                  ),
                  ..._buildContentSlivers(context, state),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildContentSlivers(BuildContext context, PostsState state) {
    if (state.status == PostsStatus.initial ||
        (state.status == PostsStatus.loading && state.posts.isEmpty)) {
      return const <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (state.status == PostsStatus.failure && state.posts.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppErrorView(
            failure: state.failure ?? const UnknownFailure(),
            onRetry: () => context.read<PostsBloc>().add(const PostsStarted()),
          ),
        ),
      ];
    }

    if (state.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppEmptyView(
            icon: state.isSearching
                ? Icons.search_off_rounded
                : Icons.inbox_outlined,
            title: state.isSearching ? 'No matching posts' : 'No posts yet',
            message: state.isSearching
                ? 'Nothing matched "${state.query}". Try a different search.'
                : 'Pull down to refresh.',
          ),
        ),
      ];
    }

    return <Widget>[
      if (state.showsFeaturedSection) ...<Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SectionHeader(
              title: 'Featured Posts',
              actionLabel: 'View All',
              onAction: () => _comingSoon('View All'),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _FeaturedStrip(posts: state.featuredPosts, onTap: _openPost),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
      ],

      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SectionHeader(
            title: state.isSearching ? 'Search Results' : 'Recent Posts',
            actionLabel: state.isSearching ? null : 'View All',
            onAction: state.isSearching ? null : () => _comingSoon('View All'),
          ),
        ),
      ),

      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        sliver: SliverList.separated(
          itemCount: state.recentPosts.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final post = state.recentPosts[index];
            return RecentPostCard(
              key: ValueKey<int>(post.id),
              post: post,
              onTap: () => _openPost(post),
            );
          },
        ),
      ),

      SliverToBoxAdapter(
        child: PaginationFooter(
          isLoadingMore: state.isLoadingMore,
          hasReachedEnd: state.hasReachedEnd,
          failure: state.paginationFailure,
          hasPosts: state.posts.isNotEmpty,
          onRetry: () =>
              context.read<PostsBloc>().add(const PostsNextPageRequested()),
        ),
      ),
    ];
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader();

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc bloc) => bloc.state.user);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Text(
              Greeting.now(),
              style: AppTextStyles.heading,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AppAvatar(initials: user?.initials ?? '?'),
        ],
      ),
    );
  }
}

class _FeaturedStrip extends StatelessWidget {
  const _FeaturedStrip({required this.posts, required this.onTap});

  final List<Post> posts;
  final void Function(Post post) onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: (AppSizes.featuredMediaHeight + 96).h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: posts.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final post = posts[index];
          return FeaturedPostCard(
            key: ValueKey<int>(post.id),
            post: post,
            onTap: () => onTap(post),
          );
        },
      ),
    );
  }
}
