import 'package:flutter/material.dart';
import 'package:news_bay/library.dart';

class ProfileOptions extends StatelessWidget {
  const ProfileOptions({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final Color? color;
  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          spacing: 8,
          crossAxisAlignment: .center,
          children: [
            Icon(icon, size: 24, color: color ?? AppColors.onSurface.withValues(alpha: 0.6)),
            AppText(
              label,
              style: AppTextStyle.text18Bk,
              color: color ?? AppColors.onSurface,
              fontWeight: AppFontWeight.regular,
            ),
          ],
        ),
      ),
    );
  }
}
