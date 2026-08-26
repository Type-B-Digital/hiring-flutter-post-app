import 'package:flutter/material.dart';
import 'package:newsbay/core/constants/app_dimens.dart';
import 'package:newsbay/core/theme/app_colors.dart';
import 'package:newsbay/features/posts/domain/entities/post.dart';

class FeaturedPostCard extends StatelessWidget {
  final Post post;
  final VoidCallback? onTap;

  const FeaturedPostCard({
    super.key,
    required this.post,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimens.featuredCardWidth,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusXl),
        border: Border.all(
          color: AppColors.line.withValues(alpha: 0.6),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimens.radiusXl),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: AppDimens.featuredBannerHeight,
                  width: double.infinity,
                  color: AppColors.primary1,
                  child: const Center(
                    child: Text(
                      '📖',
                      style: TextStyle(
                        fontSize: AppDimens.fontEmoji,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.spacingMd,
                      AppDimens.spacingMd,
                      AppDimens.featuredCardPaddingRight,
                      AppDimens.spacingMd,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          post.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: AppDimens.fontBody,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: AppDimens.spacingSm),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.person,
                              size: AppDimens.iconSm,
                              color: AppColors.secondary,
                            ),
                            const SizedBox(width: AppDimens.spacingXs),
                            Flexible(
                              child: Text(
                                'User ${post.userId}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: AppDimens.fontCaption,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppDimens.spacingSm),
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
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
