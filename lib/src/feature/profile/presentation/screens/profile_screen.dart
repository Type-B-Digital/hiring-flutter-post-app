import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_bay/src/core/constants/app_colors.dart';
import 'package:news_bay/src/core/presentation/widgets/user_avatar_widget.dart';
import 'package:news_bay/src/core/router/route.constants.dart';
import 'package:news_bay/src/feature/authentication/presentation/bloc/auth/auth_bloc.dart';
import 'package:news_bay/src/feature/authentication/presentation/bloc/auth/auth_event.dart';
import 'package:news_bay/src/feature/profile/presentation/widgets/profile_item_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  Future<void> _logout(BuildContext context) async {
    context.read<AuthBloc>().add(const AuthLogoutRequested());
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(RouteConstants.loginScreen, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.white,
              scrolledUnderElevation: 0,
              title: Text("Profile"),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: SizedBox(
                    height: 105,
                    width: 105,
                    child: Stack(
                      children: [
                        UserAvatarWidget(size: 100),
                        Align(
                          alignment: AlignmentGeometry.bottomRight,
                          child: IconButton(
                            onPressed: () {},
                            visualDensity: VisualDensity.compact,
                            icon: CircleAvatar(
                              radius: 15,
                              backgroundColor: AppColors.onSurface.withOpacity(
                                0.8,
                              ),
                              child: Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    ProfileItemWidget(
                      icon: Icons.settings_outlined,
                      title: "Settings",
                    ),
                    ProfileItemWidget(
                      icon: CupertinoIcons.person_2,
                      title: "My Friends",
                    ),
                    ProfileItemWidget(
                      icon: Icons.favorite_border,
                      title: "My Favourite",
                    ),
                    ProfileItemWidget(
                      icon: Icons.star_border,
                      title: "Latest Reviews",
                    ),
                    ProfileItemWidget(icon: Icons.rss_feed, title: "Followers"),
                  ],
                ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              fillOverscroll: false,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 24,
                    ),
                    child: ProfileItemWidget(
                      onTap: () {
                        _logout(context);
                      },
                      icon: CupertinoIcons.power,
                      iconColor: AppColors.critical,
                      title: "Log Out",
                      titleColor: AppColors.critical,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
