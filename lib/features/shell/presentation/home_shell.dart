import 'package:flutter/material.dart';

import '../../posts/presentation/pages/dashboard_page.dart';
import '../../profile/presentation/pages/profile_page.dart';
import 'app_bottom_nav.dart';
import 'coming_soon_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  AppTab _currentTab = AppTab.home;

  void _onTabSelected(AppTab tab) {
    if (tab == _currentTab) return;
    setState(() => _currentTab = tab);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: AppTab.values.indexOf(_currentTab),
        children: <Widget>[
          const DashboardPage(),
          const ComingSoonPage(title: 'Top Rate', icon: Icons.star_border_rounded),
          const ComingSoonPage(title: 'News', icon: Icons.article_outlined),
          const ComingSoonPage(title: 'Chat', icon: Icons.chat_bubble_outline_rounded),
          ProfilePage(onBack: () => _onTabSelected(AppTab.home)),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentTab: _currentTab,
        onTabSelected: _onTabSelected,
      ),
    );
  }
}
