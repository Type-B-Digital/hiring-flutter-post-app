import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:news_bay/src/core/constants/app_colors.dart';
import 'package:news_bay/src/core/presentation/widgets/coming_soon_widget.dart';
import 'package:news_bay/src/feature/home/presentation/screen/home_screen.dart';
import 'package:news_bay/src/feature/profile/presentation/screens/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;
  List<Widget> screens = [
    HomeScreen(),
    ComingSoonWidget(),
    ComingSoonWidget(),
    ComingSoonWidget(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        onTap: (int index) async {
          setState(() {
            currentIndex = index;
          });
        },
        elevation: 10,
        selectedFontSize: 12,
        currentIndex: currentIndex,
        unselectedIconTheme: IconThemeData(color: Colors.grey),
        selectedLabelStyle: TextStyle(color: AppColors.primary1),
        unselectedLabelStyle: TextStyle(color: Colors.grey),
        selectedIconTheme: IconThemeData(color: AppColors.primary1),
        items: [
          BottomNavigationBarItem(
            activeIcon: Icon(Icons.home_filled, color: AppColors.primary1),
            icon: Icon(Icons.home_outlined),
            label: "Home",
          ),
          BottomNavigationBarItem(
            activeIcon: Icon(Icons.star),
            icon: const Icon(Icons.star_border_outlined),
            label: "Top Rate",
          ),
          BottomNavigationBarItem(
            activeIcon: Icon(CupertinoIcons.news_solid),
            icon: const Icon(CupertinoIcons.news),
            label: "News",
          ),
          BottomNavigationBarItem(
            activeIcon: Icon(CupertinoIcons.chat_bubble_text_fill),
            icon: const Icon(CupertinoIcons.chat_bubble_text),
            label: "Chat",
          ),
          BottomNavigationBarItem(
            activeIcon: Icon(CupertinoIcons.person_fill),
            icon: const Icon(CupertinoIcons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
