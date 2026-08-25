import 'package:flutter/material.dart';
import 'package:news_bay/src/core/constants/app_colors.dart';
import 'package:news_bay/src/core/router/route.constants.dart';
import 'package:news_bay/src/feature/home/domain/entities/post_entity.dart';
import 'package:news_bay/src/feature/home/presentation/screen/post_detail_screen.dart';
import 'package:news_bay/src/feature/home/presentation/widgets/post_interaction_counter_widget.dart';

class PostCardWidget extends StatelessWidget {
  final Post post;

  const PostCardWidget({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).pushNamed(
            RouteConstants.postDetailScreen,
            arguments: PostDetailScreen(postId: post.id),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 35,
                    width: 35,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surface,
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: Center(
                      child: Text(
                        "AN",
                        style: const TextStyle(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Author Name",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Text(
                post.title ?? "-",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              SizedBox(height: 10),
              Text(
                post.body ?? "-",
                overflow: TextOverflow.ellipsis,

                maxLines: 2,
                style: TextStyle(fontSize: 15, color: AppColors.secondary),
              ),
              SizedBox(height: 10),
              Wrap(
                spacing: 20,
                children: [
                  PostInteractionCounterWidget(
                    icon: Icons.favorite,
                    count: (post.reactions?.likes ?? 0).toString(),
                    color: Colors.red,
                  ),
                  PostInteractionCounterWidget(
                    icon: Icons.thumb_down_alt_outlined,
                    count: (post.reactions?.dislikes ?? 0).toString(),
                  ),
                  PostInteractionCounterWidget(
                    icon: Icons.visibility_outlined,
                    count: (post.views ?? 0).toString(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
