import 'package:flutter/material.dart';
import '../../../core/models/user_model.dart';
import '../../../theme/app_theme.dart';
import '../auth/profile_screen.dart';
import 'dashboard_screen.dart';

class MainLayoutScreen extends StatefulWidget {
  final User user;

  const MainLayoutScreen({super.key, required this.user});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      DashboardScreen(
        user: widget.user,
        onNavigateToProfile: () => _onItemTapped(4),
        hideBottomNavBar: true,
      ),
      _buildPlaceholderTab('Top Rated Posts', Icons.star_outline_rounded),
      _buildPlaceholderTab('News Feed', Icons.newspaper_outlined),
      _buildPlaceholderTab('Chat & Messages', Icons.chat_bubble_outline_rounded),
      ProfileScreen(
        user: widget.user,
        onBackToHome: () => _onItemTapped(0),
      ),
    ];

    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: AppTheme.line, width: 1),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
                _buildNavItem(1, Icons.star_outline_rounded, Icons.star_rounded, 'Top Rate'),
                _buildNavItem(2, Icons.newspaper_outlined, Icons.newspaper_rounded, 'News'),
                _buildNavItem(3, Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'Chat'),
                _buildNavItem(4, Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData outlineIcon, IconData filledIcon, String label) {
    final isSelected = _selectedIndex == index;
    final color = isSelected ? AppTheme.primary1 : const Color(0xFF8E8E93);

    return InkWell(
      onTap: () => _onItemTapped(index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? filledIcon : outlineIcon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderTab(String title, IconData icon) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: AppTheme.secondary),
            const SizedBox(height: 16),
            Text(
              '$title feature coming soon',
              style: const TextStyle(fontSize: 16, color: AppTheme.secondary),
            ),
          ],
        ),
      ),
    );
  }
}
