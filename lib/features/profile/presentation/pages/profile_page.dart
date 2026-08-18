import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({this.onBack, super.key});

  final VoidCallback? onBack;

  void _comingSoon(BuildContext context, String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label is coming soon.')));
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        title: const Text('Log out?', style: AppTextStyles.sectionTitle),
        content: const Text(
          'You will need to sign in again to see posts.',
          style: AppTextStyles.body,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.critical),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !context.mounted) return;
    context.read<AuthBloc>().add(const AuthLogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc bloc) => bloc.state.user);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        leading: onBack == null
            ? null
            : IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.chevron_left_rounded, size: 28),
                tooltip: 'Back',
              ),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const SizedBox(height: AppSpacing.lg),
            Stack(
              children: <Widget>[
                AppAvatar(
                  initials: user?.initials ?? '?',
                  size: AppSizes.avatarProfile,
                ),
                Positioned(
                  right: 0,
                  bottom: 2,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryDark,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.photo_camera_rounded,
                      size: 13,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(user?.fullName ?? 'Guest', style: AppTextStyles.profileName),
            const SizedBox(height: AppSpacing.xxl),

            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: <Widget>[
                  _MenuRow(
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                    onTap: () => _comingSoon(context, 'Settings'),
                  ),
                  _MenuRow(
                    icon: Icons.groups_outlined,
                    label: 'My Friends',
                    onTap: () => _comingSoon(context, 'My Friends'),
                  ),
                  _MenuRow(
                    icon: Icons.favorite_border_rounded,
                    label: 'My Favourite',
                    onTap: () => _comingSoon(context, 'My Favourite'),
                  ),
                  _MenuRow(
                    icon: Icons.star_border_rounded,
                    label: 'Latest Reviews',
                    onTap: () => _comingSoon(context, 'Latest Reviews'),
                  ),
                  _MenuRow(
                    icon: Icons.rss_feed_rounded,
                    label: 'Followers',
                    onTap: () => _comingSoon(context, 'Followers'),
                  ),
                ],
              ),
            ),

            const Divider(),
            _MenuRow(
              icon: Icons.power_settings_new_rounded,
              label: 'Log Out',
              color: AppColors.critical,
              onTap: () => _confirmLogout(context),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.onSurface,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 21, color: color),
            const SizedBox(width: AppSpacing.md),
            Text(label, style: AppTextStyles.menuItem.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
