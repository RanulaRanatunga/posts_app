import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

enum AppTab { home, topRate, news, chat, profile }

extension AppTabX on AppTab {
  String get label => switch (this) {
        AppTab.home => 'Home',
        AppTab.topRate => 'Top Rate',
        AppTab.news => 'News',
        AppTab.chat => 'Chat',
        AppTab.profile => 'Profile',
      };

  IconData get icon => switch (this) {
        AppTab.home => Icons.home_outlined,
        AppTab.topRate => Icons.star_border_rounded,
        AppTab.news => Icons.article_outlined,
        AppTab.chat => Icons.chat_bubble_outline_rounded,
        AppTab.profile => Icons.person_outline_rounded,
      };

  IconData get activeIcon => switch (this) {
        AppTab.home => Icons.home_rounded,
        AppTab.topRate => Icons.star_rounded,
        AppTab.news => Icons.article_rounded,
        AppTab.chat => Icons.chat_bubble_rounded,
        AppTab.profile => Icons.person_rounded,
      };

  bool get isImplemented => this == AppTab.home || this == AppTab.profile;
}

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    required this.currentTab,
    required this.onTabSelected,
    super.key,
  });

  final AppTab currentTab;
  final ValueChanged<AppTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSizes.bottomNavHeight,
          child: Row(
            children: AppTab.values
                .map(
                  (tab) => Expanded(
                    child: _NavItem(
                      tab: tab,
                      isActive: tab == currentTab,
                      onTap: () => onTabSelected(tab),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.isActive,
    required this.onTap,
  });

  final AppTab tab;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primary : AppColors.secondary;

    return Semantics(
      selected: isActive,
      button: true,
      label: tab.label,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(isActive ? tab.activeIcon : tab.icon, size: 22, color: color),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              tab.label,
              style: AppTextStyles.meta.copyWith(
                color: color,
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
