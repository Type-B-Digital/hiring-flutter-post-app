import 'package:flutter/material.dart';
import 'package:news_bay/library.dart';

class RecentPostCard extends StatelessWidget {
  const RecentPostCard({super.key, required this.post});

  final PostModel post;

  String _initialsFor(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  String _timeAgo(DateTime publishedAt) {
    final diff = DateTime.now().difference(publishedAt);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()}mo ago';
    return '${(diff.inDays / 365).floor()}y ago';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.12),
            offset: const Offset(0, 2),
            blurRadius: 10,
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 16,
        crossAxisAlignment: .start,
        mainAxisSize: .min,
        children: [
          Row(
            spacing: 8,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.line,
                child: AppText(
                  _initialsFor(post.publisherName),
                  style: AppTextStyle.text14,
                  color: AppColors.secondary,
                ),
              ),
              AppText(post.publisherName, style: AppTextStyle.text16Bk),
            ],
          ),
          AppText(
            post.postHeading,
            style: AppTextStyle.text18boldBk,
            maxLines: 2,
            overflow: .ellipsis,
          ),
          AppText(
            post.postContent,
            style: AppTextStyle.text18Bk,
            color: AppColors.secondary,
            maxLines: 2,
            overflow: .ellipsis,
          ),
          Row(
            spacing: 12,
            children: [
              AppText(
                "❤️ ${post.likes}",
                fontWeight: AppFontWeight.regular,
                color: AppColors.secondary,
              ),
              AppText(
                "💬 ${post.comments}",
                fontWeight: AppFontWeight.regular,
                color: AppColors.secondary,
              ),
              AppText(
                "🕒 ${_timeAgo(post.publishedAt)}",
                fontWeight: AppFontWeight.regular,
                color: AppColors.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
