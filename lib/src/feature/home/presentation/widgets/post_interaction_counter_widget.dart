import 'package:flutter/material.dart';
import 'package:news_bay/src/core/constants/app_colors.dart';

class PostInteractionCounterWidget extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String count;

  const PostInteractionCounterWidget({
    super.key,
    required this.icon,
    required this.count,
    this.color = AppColors.secondary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 16),
        SizedBox(width: 4),
        Text(
          count,
          maxLines: 1,
          style: TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 10,
            color: AppColors.secondary,
          ),
        ),
      ],
    );
  }
}
