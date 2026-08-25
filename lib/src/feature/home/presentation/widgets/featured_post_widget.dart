import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:news_bay/src/core/constants/app_colors.dart';
import 'package:news_bay/src/core/router/route.constants.dart';
import 'package:news_bay/src/feature/home/domain/entities/post_entity.dart';
import 'package:news_bay/src/feature/home/presentation/screen/post_detail_screen.dart';
import 'package:news_bay/src/feature/home/presentation/widgets/post_interaction_counter_widget.dart';

class FeaturedPostWidget extends StatelessWidget {
  final Post post;

  const FeaturedPostWidget({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      child: Card(
        color: AppColors.white,
        clipBehavior: Clip.hardEdge,
        child: GestureDetector(
          onTap: () {
            Navigator.of(context).pushNamed(
              RouteConstants.postDetailScreen,
              arguments: PostDetailScreen(postId: post.id),
            );
          },
          child: Column(
            children: [
              Container(
                color: AppColors.primary1,
                height: 200,
                child: Center(
                  child: Icon(CupertinoIcons.book_fill, color: AppColors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 5,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.title ?? "-",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    SizedBox(height: 10),
                    PostInteractionCounterWidget(
                      icon: Icons.favorite,
                      count: (post.reactions?.likes ?? 0).toString(),
                      color: Colors.red,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
