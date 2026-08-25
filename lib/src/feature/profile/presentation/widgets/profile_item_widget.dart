import 'package:flutter/material.dart';
import 'package:news_bay/src/core/constants/app_colors.dart';

class ProfileItemWidget extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Color titleColor;
  final Function()? onTap;

  const ProfileItemWidget({
    super.key,
    required this.icon,
    this.iconColor = Colors.grey,
    required this.title,
    this.titleColor = AppColors.onSurface,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 16,
          color: titleColor,
        ),
      ),
    );
  }
}
