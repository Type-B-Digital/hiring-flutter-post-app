import 'package:flutter/material.dart';
import 'package:news_bay/library.dart';
import 'package:news_bay/views/dashboard/widget/feature_post_card.dart';
import 'package:news_bay/views/dashboard/widget/recent_post_card.dart';
import 'package:news_bay/views/dashboard/widget/section_header.dart';
import 'package:news_bay/views/post/all_post_screen.dart';
import 'package:news_bay/widgets/custom_search_bar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsetsGeometry.symmetric(horizontal: 20);

    return SingleChildScrollView(
      padding: EdgeInsets.only(top: Layout.screenTopPadding(context) + 20, bottom: 40),
      child: Column(
        spacing: 32,
        children: [
          // Top section
          const Padding(
            padding: padding,
            child: Column(
              spacing: 12,
              children: [
                Row(
                  spacing: 8,
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    AppText("Good Morning!", style: AppTextStyle.text24boldBk),
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.primary1,
                      child: AppText("EH", style: AppTextStyle.text16),
                    ),
                  ],
                ),
                CustomSearchBar(
                  hintText: "Search posts ... ",
                  prefixIcon: Icon(Icons.search, color: AppColors.secondary),
                ),
              ],
            ),
          ),

          // Feature Posts
          Column(
            spacing: 16,
            children: [
              Padding(
                padding: padding,
                child: SectionHeader(label: "Featured Posts", onTap: () {}),
              ),
              SingleChildScrollView(
                scrollDirection: .horizontal,
                padding: padding,
                clipBehavior: Clip.none,
                child: Row(
                  spacing: 12,
                  children: [
                    FeaturePostCard(
                      post: PostModel(
                        id: 0,
                        icon: "📖",
                        postHeading: "10 Tips for Better iOS Development",
                        postContent:
                            "Learn how to implement SwiftData in your iOS applications with practical examples...",
                        publisherName: "John Doe",
                        likes: "142",
                        comments: "8",
                        publishedAt: DateTime.now(),
                        isFeatured: true,
                      ),
                    ),
                    FeaturePostCard(
                      post: PostModel(
                        id: 0,
                        icon: "📖",
                        postHeading: "10 Tips for Better iOS Development",
                        postContent:
                            "Learn how to implement SwiftData in your iOS applications with practical examples...",
                        publisherName: "John Doe",
                        likes: "142",
                        comments: "8",
                        publishedAt: DateTime.now(),
                        isFeatured: true,
                      ),
                    ),
                    FeaturePostCard(
                      post: PostModel(
                        id: 0,
                        icon: "📖",
                        postHeading: "10 Tips for Better iOS Development",
                        postContent:
                            "Learn how to implement SwiftData in your iOS applications with practical examples...",
                        publisherName: "John Doe",
                        likes: "142",
                        comments: "8",
                        publishedAt: DateTime.now(),
                        isFeatured: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Recent Posts
          Padding(
            padding: padding,
            child: Column(
              spacing: 16,
              children: [
                SectionHeader(
                  label: "Recent Posts",
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AllPostsScreen()),
                    );
                  },
                ),
                Column(
                  spacing: 12,
                  children: [
                    RecentPostCard(
                      post: PostModel(
                        id: 0,
                        icon: "📖",
                        postHeading: "10 Tips for Better iOS Development",
                        postContent:
                            "Learn how to implement SwiftData in your iOS applications with practical examples...",
                        publisherName: "John Doe",
                        likes: "142",
                        comments: "8",
                        publishedAt: DateTime.now(),
                        isFeatured: true,
                      ),
                    ),
                    RecentPostCard(
                      post: PostModel(
                        id: 0,
                        icon: "📖",
                        postHeading: "10 Tips for Better iOS Development",
                        postContent:
                            "Learn how to implement SwiftData in your iOS applications with practical examples...",
                        publisherName: "John Doe",
                        likes: "142",
                        comments: "8",
                        publishedAt: DateTime.now(),
                        isFeatured: true,
                      ),
                    ),
                    RecentPostCard(
                      post: PostModel(
                        id: 0,
                        icon: "📖",
                        postHeading: "10 Tips for Better iOS Development",
                        postContent:
                            "Learn how to implement SwiftData in your iOS applications with practical examples...",
                        publisherName: "John Doe",
                        likes: "142",
                        comments: "8",
                        publishedAt: DateTime.now(),
                        isFeatured: true,
                      ),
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
