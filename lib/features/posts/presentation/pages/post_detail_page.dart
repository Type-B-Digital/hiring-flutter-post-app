import 'package:flutter/material.dart';
import 'package:newsbay/core/constants/app_dimens.dart';
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/theme/app_colors.dart';
import 'package:newsbay/features/posts/domain/entities/post.dart';

class PostDetailPage extends StatelessWidget {
  final Post post;

  const PostDetailPage({
    super.key,
    required this.post,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.onSurface,
            size: AppDimens.iconMd,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          AppStrings.postDetails,
          style: TextStyle(
            fontSize: AppDimens.fontSubhead,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.spacingXl,
          vertical: AppDimens.spacingLg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: AppDimens.featuredBannerHeight,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primary1,
                borderRadius: BorderRadius.circular(AppDimens.radiusXl),
              ),
              child: const Center(
                child: Text(
                  '📖',
                  style: TextStyle(
                    fontSize: AppDimens.fontEmoji,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppDimens.spacingLg),
            Text(
              post.title,
              style: const TextStyle(
                fontSize: AppDimens.fontTitle,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
                height: 1.3,
              ),
            ),
            const SizedBox(height: AppDimens.spacingMd),
            Row(
              children: [
                CircleAvatar(
                  radius: AppDimens.iconSm,
                  backgroundColor: AppColors.surface,
                  child: Text(
                    'U${post.userId}',
                    style: const TextStyle(
                      fontSize: AppDimens.fontCaption,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimens.spacingSm),
                Text(
                  'User ${post.userId}',
                  style: const TextStyle(
                    fontSize: AppDimens.fontBody,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
            if (post.tags.isNotEmpty) ...[
              const SizedBox(height: AppDimens.spacingLg),
              Wrap(
                spacing: AppDimens.spacingSm,
                runSpacing: AppDimens.spacingSm,
                children: post.tags.map((tag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.spacingMd,
                      vertical: AppDimens.spacingXs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                    ),
                    child: Text(
                      '#$tag',
                      style: const TextStyle(
                        fontSize: AppDimens.fontCaption,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary1,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: AppDimens.spacingLg),
            const Divider(color: AppColors.line),
            const SizedBox(height: AppDimens.spacingLg),
            Text(
              post.body,
              style: const TextStyle(
                fontSize: AppDimens.fontBody,
                color: AppColors.onSurface,
                height: 1.6,
              ),
            ),
            const SizedBox(height: AppDimens.spacingXxl),
            Container(
              padding: const EdgeInsets.all(AppDimens.spacingLg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimens.radiusXl),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildReactionMetric(
                    icon: Icons.favorite,
                    iconColor: AppColors.critical,
                    label: '${post.reactions.likes} Likes',
                  ),
                  _buildReactionMetric(
                    icon: Icons.thumb_down_rounded,
                    iconColor: AppColors.secondary,
                    label: '${post.reactions.dislikes} Dislikes',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.spacingXl),
          ],
        ),
      ),
    );
  }

  Widget _buildReactionMetric({
    required IconData icon,
    required Color iconColor,
    required String label,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: AppDimens.iconMd,
          color: iconColor,
        ),
        const SizedBox(width: AppDimens.spacingXs),
        Text(
          label,
          style: const TextStyle(
            fontSize: AppDimens.fontBodySm,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        ),
      ],
    );
  }
}
