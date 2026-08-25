import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_bay/src/core/constants/app_colors.dart';
import 'package:news_bay/src/core/di/injector.dart';
import 'package:news_bay/src/core/presentation/widgets/empty_view.dart';
import 'package:news_bay/src/core/presentation/widgets/error_view.dart';
import 'package:news_bay/src/core/presentation/widgets/user_avatar_widget.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/posts/posts_bloc.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/posts/posts_event.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/posts/posts_state.dart';
import 'package:news_bay/src/feature/home/presentation/widgets/featured_post_widget.dart';
import 'package:news_bay/src/feature/home/presentation/widgets/post_card_widget.dart';
import 'package:news_bay/src/feature/home/presentation/widgets/post_interaction_counter_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  String getGreetingMessage() {
    final hour = DateTime.now().hour;

    return switch (hour) {
      >= 0 && < 12 => 'Good Morning!',
      >= 12 && < 17 => 'Good Afternoon!',
      >= 17 && < 21 => 'Good Evening!',
      _ => 'Good Night!',
    };
  }

  @override
  void initState() {
    super.initState();
    context.read<PostsBloc>().add(const PostsRefreshRequested());
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 200;
    if (_scrollController.position.pixels >= threshold) {
      context.read<PostsBloc>().add(const PostsNextPageRequested());
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<PostsBloc>().add(const PostsRefreshRequested());
            await context.read<PostsBloc>().stream.firstWhere(
              (s) => s.status != PostsStatus.refreshing,
            );
          },
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverAppBar(
                floating: true,
                snap: true,
                pinned: false,
                title: Text(getGreetingMessage()),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: UserAvatarWidget(size: 35),
                  ),
                ],
                titleTextStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: AppColors.onSurface,
                ),
                scrolledUnderElevation: 0,
                centerTitle: false,
                backgroundColor: AppColors.white,
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: SearchHeaderDelegate(
                  onChanged: (value) {
                    context.read<PostsBloc>().add(
                      PostsSearchQueryChanged(value),
                    );
                  },
                  onClear: () {
                    _searchController.clear();
                    context.read<PostsBloc>().add(const PostsSearchCleared());
                    setState(() {});
                  },
                  controller: _searchController,
                ),
              ),

              BlocBuilder<PostsBloc, PostsState>(
                builder: (context, state) {
                  if (state.status == PostsStatus.initial ||
                      state.status == PostsStatus.loading) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      fillOverscroll: false,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [CircularProgressIndicator()],
                      ),
                    );
                  }
                  if (state.status == PostsStatus.failure &&
                      state.posts.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      fillOverscroll: false,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ErrorView(
                            isLoading: state.status == PostsStatus.refreshing,
                            message:
                                state.errorMessage ?? 'Something went wrong.',
                            onRetry: () => context.read<PostsBloc>().add(
                              const PostsRefreshRequested(),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  if (state.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      fillOverscroll: false,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          EmptyView(
                            message: state.isSearching
                                ? 'No posts match "${state.query}".'
                                : 'No posts found.',
                          ),
                        ],
                      ),
                    );
                  }
                  return SliverMainAxisGroup(
                    slivers: [
                      SliverVisibility(
                        visible: state.featuredPosts.isNotEmpty,
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                child: Text(
                                  "Featured Posts",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 300,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: state.featuredPosts.length,
                                  padding: EdgeInsets.symmetric(horizontal: 16),
                                  separatorBuilder: (context, index) {
                                    return SizedBox(width: 10);
                                  },
                                  itemBuilder: (context, index) {
                                    return FeaturedPostWidget(
                                      post: state.featuredPosts[index],
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverVisibility(
                        visible: state.featuredPosts.isNotEmpty,
                        sliver: SliverPadding(
                          padding: const EdgeInsets.only(
                            right: 16,
                            left: 16,
                            top: 16,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: Text(
                              "Recent Posts",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        sliver: SliverList.separated(
                          itemCount:
                              state.posts.length + (state.hasMore ? 1 : 0),
                          itemBuilder: (BuildContext context, int index) {
                            if (index >= state.posts.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            return PostCardWidget(post: state.posts[index]);
                          },
                          separatorBuilder: (BuildContext context, int index) {
                            return SizedBox(height: 10);
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Function(String) onChanged;
  final Function() onClear;
  final TextEditingController controller;

  SearchHeaderDelegate({
    required this.onChanged,
    required this.controller,
    required this.onClear,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      alignment: Alignment.center,
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          hintText: 'Search posts...',
          prefixIcon: const Icon(Icons.search, color: AppColors.secondary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(100.0),
            borderSide: BorderSide.none,
          ),
          hintStyle: TextStyle(fontWeight: FontWeight.normal),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(icon: const Icon(Icons.clear), onPressed: onClear),
        ),
        onChanged: onChanged,
      ),
    );
  }

  @override
  double get maxExtent => 64.0;

  @override
  double get minExtent => 64.0;

  @override
  bool shouldRebuild(covariant SearchHeaderDelegate oldDelegate) {
    return oldDelegate.onChanged != onChanged ||
        oldDelegate.controller != controller ||
        oldDelegate.onClear != onClear;
  }
}
