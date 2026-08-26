import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:newsbay/core/constants/app_assets.dart';
import 'package:newsbay/core/constants/app_dimens.dart';
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/theme/app_colors.dart';

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  Widget _buildNavIcon({
    required String assetPath,
    required bool isSelected,
  }) {
    return SvgPicture.asset(
      assetPath,
      width: AppDimens.iconMd,
      height: AppDimens.iconMd,
      colorFilter: ColorFilter.mode(
        isSelected ? AppColors.primary1 : AppColors.secondary,
        BlendMode.srcIn,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (index) {
        if (index == 0 || index == 4) {
          onTap(index);
        }
      },
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.white,
      selectedItemColor: AppColors.primary1,
      unselectedItemColor: AppColors.secondary,
      selectedLabelStyle: const TextStyle(
        fontSize: AppDimens.fontCaption,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: AppDimens.fontCaption,
        fontWeight: FontWeight.w400,
      ),
      selectedFontSize: AppDimens.fontCaption,
      unselectedFontSize: AppDimens.fontCaption,
      items: [
        BottomNavigationBarItem(
          icon: _buildNavIcon(
            assetPath: AppAssets.iconNavHome,
            isSelected: currentIndex == 0,
          ),
          label: AppStrings.navHome,
        ),
        BottomNavigationBarItem(
          icon: _buildNavIcon(
            assetPath: AppAssets.iconNavRate,
            isSelected: currentIndex == 1,
          ),
          label: AppStrings.navTopRate,
        ),
        BottomNavigationBarItem(
          icon: _buildNavIcon(
            assetPath: AppAssets.iconNavNews,
            isSelected: currentIndex == 2,
          ),
          label: AppStrings.navNews,
        ),
        BottomNavigationBarItem(
          icon: _buildNavIcon(
            assetPath: AppAssets.iconNavChat,
            isSelected: currentIndex == 3,
          ),
          label: AppStrings.navChat,
        ),
        BottomNavigationBarItem(
          icon: _buildNavIcon(
            assetPath: AppAssets.iconNavProfile,
            isSelected: currentIndex == 4,
          ),
          label: AppStrings.navProfile,
        ),
      ],
    );
  }
}
