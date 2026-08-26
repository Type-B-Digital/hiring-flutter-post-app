import 'package:flutter/material.dart';
import 'package:newsbay/core/constants/app_dimens.dart';
import 'package:newsbay/core/theme/app_colors.dart';
import 'package:newsbay/features/posts/domain/entities/post.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback? onTap;

  const PostCard({
    super.key,
    required this.post,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusXl),
        border: Border.all(
          color: AppColors.line.withValues(alpha: 0.6),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimens.radiusXl),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppDimens.spacingLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                const SizedBox(height: AppDimens.spacingMd),
                Text(
                  post.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppDimens.fontButton,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: AppDimens.spacingXs),
                Text(
                  post.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppDimens.fontBodySm,
                    color: AppColors.secondary,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: AppDimens.spacingMd),
                Row(
                  children: [
                    const Icon(
                      Icons.favorite,
                      size: AppDimens.iconSm,
                      color: AppColors.critical,
                    ),
                    const SizedBox(width: AppDimens.spacingXs),
                    Text(
                      '${post.reactions.likes}',
                      style: const TextStyle(
                        fontSize: AppDimens.fontCaption,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: AppDimens.spacingLg),
                    const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: AppDimens.iconSm,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: AppDimens.spacingXs),
                    Text(
                      '${post.reactions.dislikes}',
                      style: const TextStyle(
                        fontSize: AppDimens.fontCaption,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
