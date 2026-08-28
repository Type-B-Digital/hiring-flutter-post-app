import 'package:flutter/material.dart';
import 'package:news_bay/library.dart';
import 'package:news_bay/views/dashboard/widget/profile_options.dart';
import 'package:news_bay/views/login/login_screen.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _handleLogout(BuildContext context) async {
    await AuthService.instance.logout();
    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final navigationProvider = context.watch<NavigationProvider>();

    return Column(
      children: [
        SizedBox(height: Layout.screenTopPadding(context)),

        // Top bar section
        Padding(
          padding: const EdgeInsetsGeometry.symmetric(vertical: 8),
          child: Row(
            spacing: 8,
            mainAxisAlignment: .spaceBetween,
            children: [
              IconButton(
                onPressed: () => navigationProvider.setIndex(0),
                icon: const Icon(Icons.arrow_back_ios, color: AppColors.secondary),
              ),
              const AppText("Profile", style: AppTextStyle.text20Bk),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.arrow_back_ios, color: AppColors.transparentBlack),
              ),
            ],
          ),
        ),

        // Profile Pic Section
        const Column(
          spacing: 16,
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.primary1,
                  child: AppText("EH", style: AppTextStyle.text28),
                ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.secondary,
                    child: Icon(Icons.camera_alt, color: AppColors.white, size: 14),
                  ),
                ),
              ],
            ),
            AppText("Esther Howard", style: AppTextStyle.text24boldBk),
          ],
        ),

        // Profile Options Section
        Expanded(
          child: Padding(
            padding: const EdgeInsetsGeometry.symmetric(vertical: 40, horizontal: 20),
            child: Column(
              children: [
                ProfileOptions(icon: Icons.settings_outlined, label: "Settings", onTap: () {}),
                ProfileOptions(
                  icon: Icons.people_alt_outlined,
                  label: "My Friends",
                  onTap: () {},
                ),
                ProfileOptions(icon: Icons.favorite_border, label: "My Favorites", onTap: () {}),
                ProfileOptions(icon: Icons.star_border, label: "Latest Reviews", onTap: () {}),
                ProfileOptions(icon: Icons.rss_feed_outlined, label: "Followers", onTap: () {}),
                const Spacer(),
                ProfileOptions(
                  icon: Icons.power_settings_new_outlined,
                  label: "Log Out",
                  color: AppColors.critical,
                  onTap: () => _handleLogout(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
