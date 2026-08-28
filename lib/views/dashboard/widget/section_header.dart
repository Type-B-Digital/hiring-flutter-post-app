import 'package:flutter/material.dart';
import 'package:news_bay/library.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.label, required this.onTap});

  final String label;
  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        AppText(label, style: AppTextStyle.text18Bk),
        GestureDetector(
          onTap: onTap,
          child: const AppText("View All", style: AppTextStyle.text16, color: AppColors.primary1),
        ),
      ],
    );
  }
}
