import 'package:flutter/material.dart';
import 'package:news_bay/views/dashboard/pages/home_page.dart';
import 'package:news_bay/views/dashboard/pages/profile_page.dart';
import 'package:provider/provider.dart';
import 'package:news_bay/library.dart';
import 'package:news_bay/views/dashboard/widget/bottom_nav_bar.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NavigationProvider(),
      child: const _DashboardBody(),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody();

  static const List<Widget?> _pages = [
    HomePage(),
    null,
    null,
    null,
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final selectedIndex = context.watch<NavigationProvider>().selectedIndex;
    final page = _pages[selectedIndex];

    return Scaffold(
      backgroundColor: AppColors.white,
      body: page ?? const SizedBox.shrink(),
      bottomNavigationBar: const BottomNavBar(),
    );
  }
}
