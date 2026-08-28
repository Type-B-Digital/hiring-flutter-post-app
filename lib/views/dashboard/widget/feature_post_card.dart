import 'package:flutter/material.dart';
import 'package:news_bay/const/_const.dart';
import 'package:news_bay/repo/models/post_model.dart';
import 'package:news_bay/widgets/app_text.dart';

class FeaturePostCard extends StatelessWidget {
  const FeaturePostCard({super.key, required this.post});

  final PostModel post;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: .antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.1),
            offset: const Offset(0, 4),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 280,
            height: 160,
            color: AppColors.primary1,
            alignment: .center,
            child: AppText(post.icon, size: 24),
          ),
          Container(
            color: AppColors.white,
            height: 120,
            width: 280,
            alignment: .center,
            padding: const EdgeInsets.all(16),
            child: Column(
              spacing: 12,
              crossAxisAlignment: .start,
              mainAxisSize: .min,
              children: [
                AppText(
                  post.postHeading,
                  style: AppTextStyle.text18Bk,
                  maxLines: 2,
                  overflow: .ellipsis,
                ),
                Row(
                  spacing: 12,
                  children: [
                    AppText(
                      "👤 ${post.publisherName}",
                      fontWeight: AppFontWeight.regular,
                      color: AppColors.secondary,
                    ),
                    AppText(
                      "❤️ ${post.likes}",
                      fontWeight: AppFontWeight.regular,
                      color: AppColors.secondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
