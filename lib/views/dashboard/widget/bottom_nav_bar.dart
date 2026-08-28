import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:news_bay/library.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final navigationProvider = context.watch<NavigationProvider>();

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: navigationProvider.selectedIndex,
      onTap: (index) {
        navigationProvider.setIndex(index);
        if (index == 0) {
          debugPrint("Home tapped");
        } else if (index == 4) {
          debugPrint("Profile tapped");
        }
      },
      selectedItemColor: AppColors.primary1,
      unselectedItemColor: AppColors.secondary,
      backgroundColor: AppColors.white,
      elevation: 24,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined, size: 28),
          activeIcon: Icon(Icons.home, size: 28),
          label: "Home",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.star_border, size: 28),
          activeIcon: Icon(Icons.star, size: 28),
          label: "Top Rate",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bookmark_outline_outlined, size: 28),
          activeIcon: Icon(Icons.bookmark, size: 28),
          label: "News",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.message_outlined, size: 28),
          activeIcon: Icon(Icons.message, size: 28),
          label: "Chat",
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline_outlined, size: 28),
          activeIcon: Icon(Icons.person, size: 28),
          label: "Profile",
        ),
      ],
    );
  }
}
