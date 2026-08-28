import 'package:flutter/material.dart';
import 'package:news_bay/library.dart';
import 'package:news_bay/views/dashboard/widget/recent_post_card.dart';
import 'package:news_bay/widgets/custom_search_bar.dart';
import 'package:provider/provider.dart';

class AllPostsScreen extends StatelessWidget {
  const AllPostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PostListProvider(repository: InMemoryPostRepository())..loadInitial(),
      child: const _AllPostsBody(),
    );
  }
}

class _AllPostsBody extends StatefulWidget {
  const _AllPostsBody();

  @override
  State<_AllPostsBody> createState() => _AllPostsBodyState();
}

class _AllPostsBodyState extends State<_AllPostsBody> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final nearBottom =
        _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200;
    if (nearBottom) context.read<PostListProvider>().loadMore();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsGeometry.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                spacing: 8,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios, color: AppColors.secondary),
                  ),
                  const AppText("All Posts", style: AppTextStyle.text20Bk),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsGeometry.symmetric(horizontal: 20),
              child: CustomSearchBar(
                hintText: "Search posts ... ",
                prefixIcon: const Icon(Icons.search, color: AppColors.secondary),
                onChanged: (value) => context.read<PostListProvider>().search(value),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: _PostListView(scrollController: _scrollController)),
          ],
        ),
      ),
    );
  }
}

class _PostListView extends StatelessWidget {
  const _PostListView({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PostListProvider>();

    if (provider.status == PostListStatus.loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary1));
    }

    if (provider.status == PostListStatus.error && provider.posts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              AppText(
                provider.errorMessage ?? 'Something went wrong.',
                style: AppTextStyle.text16Bk,
                color: AppColors.secondary,
              ),
              PrimaryButton(text: "Retry", onTap: () => context.read<PostListProvider>().refresh()),
            ],
          ),
        ),
      );
    }

    if (provider.posts.isEmpty) {
      return Center(
        child: AppText(
          provider.isSearching ? "No posts match your search." : "No posts yet.",
          style: AppTextStyle.text16Bk,
          color: AppColors.secondary,
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary1,
      onRefresh: () => context.read<PostListProvider>().refresh(),
      child: ListView.separated(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        itemCount: provider.posts.length + (provider.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          if (index >= provider.posts.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary1),
                ),
              ),
            );
          }
          return RecentPostCard(post: provider.posts[index]);
        },
      ),
    );
  }
}
