import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:newsbay/core/constants/app_dimens.dart';
import 'package:newsbay/core/theme/app_colors.dart';

class SocialOutlineButton extends StatelessWidget {
  final String text;
  final String iconAsset;
  final VoidCallback? onPressed;
  final double height;

  const SocialOutlineButton({
    super.key,
    required this.text,
    required this.iconAsset,
    this.onPressed,
    this.height = AppDimens.buttonHeight,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.secondary,
          side: const BorderSide(color: AppColors.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          ),
        ),
        icon: SvgPicture.asset(
          iconAsset,
          height: AppDimens.iconLg,
          width: AppDimens.iconLg,
        ),
        label: Text(
          text,
          style: const TextStyle(
            fontSize: AppDimens.fontBody,
            fontWeight: FontWeight.w600,
            color: AppColors.secondary,
          ),
        ),
      ),
    );
  }
}
