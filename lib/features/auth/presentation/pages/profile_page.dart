import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newsbay/core/constants/app_dimens.dart';
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/presentation/widgets/app_bottom_nav.dart';
import 'package:newsbay/core/theme/app_colors.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_event.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_state.dart';
import 'package:newsbay/features/auth/presentation/pages/login_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  String _getUserInitials(AuthState authState) {
    if (authState is AuthAuthenticated) {
      final first = authState.user.firstName.isNotEmpty
          ? authState.user.firstName[0].toUpperCase()
          : '';
      final last = authState.user.lastName.isNotEmpty
          ? authState.user.lastName[0].toUpperCase()
          : '';
      final initials = '$first$last';
      return initials.isNotEmpty ? initials : 'EH';
    }
    return 'EH';
  }

  String _getUserName(AuthState authState) {
    if (authState is AuthAuthenticated) {
      if (authState.user.fullName.isNotEmpty) {
        return authState.user.fullName;
      }
      if (authState.user.firstName.isNotEmpty) {
        return '${authState.user.firstName} ${authState.user.lastName}'.trim();
      }
      return authState.user.username;
    }
    return 'Esther Howard';
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginPage()),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: AppDimens.iconMd,
              color: AppColors.onSurface,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            AppStrings.profile,
            style: TextStyle(
              fontSize: AppDimens.fontHeadline,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.spacingXl,
              ),
              child: Column(
                children: [
                  const SizedBox(height: AppDimens.spacingLg),
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: AppDimens.avatarLarge,
                          backgroundColor: AppColors.primary1,
                          child: Text(
                            _getUserInitials(authState),
                            style: const TextStyle(
                              fontSize: AppDimens.fontAvatar,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 4,
                          child: CircleAvatar(
                            radius: AppDimens.avatarBadge,
                            backgroundColor: AppColors.secondary,
                            child: const Icon(
                              Icons.photo_camera_rounded,
                              size: AppDimens.iconSm,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingLg),
                  Text(
                    _getUserName(authState),
                    style: const TextStyle(
                      fontSize: AppDimens.fontHeadline,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingXxl),
                  _buildMenuItem(
                    icon: Icons.settings_outlined,
                    title: AppStrings.settings,
                    onTap: () {},
                  ),
                  _buildMenuItem(
                    icon: Icons.people_outline_rounded,
                    title: AppStrings.myFriends,
                    onTap: () {},
                  ),
                  _buildMenuItem(
                    icon: Icons.favorite_border_rounded,
                    title: AppStrings.myFavourite,
                    onTap: () {},
                  ),
                  _buildMenuItem(
                    icon: Icons.star_border_rounded,
                    title: AppStrings.latestReviews,
                    onTap: () {},
                  ),
                  _buildMenuItem(
                    icon: Icons.rss_feed_rounded,
                    title: AppStrings.followers,
                    onTap: () {},
                  ),
                  const SizedBox(height: AppDimens.spacingXxl),
                  InkWell(
                    borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                    onTap: () {
                      context.read<AuthBloc>().add(const AuthLogoutRequested());
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimens.spacingMd,
                      ),
                      child: Row(
                        children: const [
                          Icon(
                            Icons.power_settings_new_rounded,
                            size: AppDimens.iconLg,
                            color: AppColors.critical,
                          ),
                          SizedBox(width: AppDimens.spacingMd),
                          Text(
                            AppStrings.logout,
                            style: TextStyle(
                              fontSize: AppDimens.fontButton,
                              fontWeight: FontWeight.w600,
                              color: AppColors.critical,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingXl),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: AppBottomNav(
          currentIndex: 4,
          onTap: (index) {
            if (index == 0) {
              Navigator.pop(context);
            }
          },
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimens.spacingLg,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: AppDimens.iconLg,
              color: AppColors.secondary,
            ),
            const SizedBox(width: AppDimens.spacingLg),
            Text(
              title,
              style: const TextStyle(
                fontSize: AppDimens.fontButton,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
