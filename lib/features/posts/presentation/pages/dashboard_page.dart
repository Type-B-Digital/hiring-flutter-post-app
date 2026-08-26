import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:newsbay/core/constants/app_dimens.dart';
import 'package:newsbay/core/constants/app_strings.dart';
import 'package:newsbay/core/presentation/widgets/app_bottom_nav.dart';
import 'package:newsbay/core/theme/app_colors.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:newsbay/features/auth/presentation/bloc/auth_state.dart';
import 'package:newsbay/features/auth/presentation/pages/login_page.dart';
import 'package:newsbay/features/auth/presentation/pages/profile_page.dart';
import 'package:newsbay/features/posts/domain/entities/post.dart';
import 'package:newsbay/features/posts/presentation/bloc/posts_bloc.dart';
import 'package:newsbay/features/posts/presentation/bloc/posts_event.dart';
import 'package:newsbay/features/posts/presentation/bloc/posts_state.dart';
import 'package:newsbay/features/posts/presentation/pages/post_detail_page.dart';
import 'package:newsbay/features/posts/presentation/widgets/featured_post_card.dart';
import 'package:newsbay/features/posts/presentation/widgets/post_card.dart';
import 'package:newsbay/features/posts/presentation/widgets/posts_search_bar.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _scrollController = ScrollController();
  final _selectedNavIndex = ValueNotifier<int>(0);
  Completer<void>? _refreshCompleter;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    final postsBloc = context.read<PostsBloc>();
    if (postsBloc.state.posts.isEmpty) {
      postsBloc.add(const PostsFetchInitial());
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _selectedNavIndex.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<PostsBloc>().add(const PostsFetchNextPage());
    }
  }

  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppStrings.goodMorning;
    if (hour < 17) return AppStrings.goodAfternoon;
    return AppStrings.goodEvening;
  }

  String _getUserInitials(AuthState authState) {
    if (authState is AuthAuthenticated) {
      final first = authState.user.firstName.isNotEmpty
          ? authState.user.firstName[0].toUpperCase()
          : '';
      final last = authState.user.lastName.isNotEmpty
          ? authState.user.lastName[0].toUpperCase()
          : '';
      final initials = '$first$last';
      return initials.isNotEmpty ? initials : 'EH';
    }
    return 'EH';
  }

  void _navigateToProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ProfilePage(),
      ),
    );
  }

  void _navigateToDetail(BuildContext context, Post post) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PostDetailPage(post: post),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthUnauthenticated) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            }
          },
        ),
        BlocListener<PostsBloc, PostsState>(
          listener: (context, state) {
            if (_refreshCompleter != null &&
                !_refreshCompleter!.isCompleted &&
                state.status != PostsStatus.loading) {
              _refreshCompleter?.complete();
              _refreshCompleter = null;
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: RefreshIndicator(
            color: AppColors.primary1,
            onRefresh: () {
              _refreshCompleter = Completer<void>();
              context.read<PostsBloc>().add(const PostsRefreshRequested());
              return _refreshCompleter!.future;
            },
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.spacingXl,
                    vertical: AppDimens.spacingLg,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildHeader(context),
                      const SizedBox(height: AppDimens.spacingLg),
                      PostsSearchBar(
                        onSearchChanged: (query) {
                          context.read<PostsBloc>().add(
                                PostsSearchRequested(query),
                              );
                        },
                      ),
                    ]),
                  ),
                ),
                BlocBuilder<PostsBloc, PostsState>(
                  builder: (context, state) {
                    if (state.status == PostsStatus.loading &&
                        state.posts.isEmpty) {
                      return const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary1,
                          ),
                        ),
                      );
                    }

                    if (state.status == PostsStatus.failure &&
                        state.posts.isEmpty) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: _buildErrorState(state.errorMessage),
                      );
                    }

                    if (state.posts.isEmpty) {
                      return const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            AppStrings.emptyPosts,
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontSize: AppDimens.fontBody,
                            ),
                          ),
                        ),
                      );
                    }

                    return SliverMainAxisGroup(
                      slivers: [
                        if (state.searchQuery.isEmpty &&
                            state.posts.isNotEmpty) ...[
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.spacingXl,
                              ),
                              child: _buildSectionHeader(
                                title: AppStrings.featuredPosts,
                                onViewAllTap: () {},
                              ),
                            ),
                          ),
                          const SliverToBoxAdapter(
                            child: SizedBox(height: AppDimens.spacingMd),
                          ),
                          SliverToBoxAdapter(
                            child: _buildFeaturedCarousel(state.posts),
                          ),
                          const SliverToBoxAdapter(
                            child: SizedBox(height: AppDimens.spacingXl),
                          ),
                        ],
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimens.spacingXl,
                            ),
                            child: _buildSectionHeader(
                              title: state.searchQuery.isNotEmpty
                                  ? AppStrings.searchResults
                                  : AppStrings.recentPosts,
                              onViewAllTap: () {},
                            ),
                          ),
                        ),
                        const SliverToBoxAdapter(
                          child: SizedBox(height: AppDimens.spacingMd),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimens.spacingXl,
                          ),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final post = state.posts[index];
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppDimens.spacingLg,
                                  ),
                                  child: PostCard(
                                    post: post,
                                    onTap: () => _navigateToDetail(context, post),
                                  ),
                                );
                              },
                              childCount: state.posts.length,
                            ),
                          ),
                        ),
                        if (state.isLoadingMore)
                          const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppDimens.spacingLg,
                              ),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary1,
                                ),
                              ),
                            ),
                          ),
                        const SliverToBoxAdapter(
                          child: SizedBox(height: AppDimens.spacingXl),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _getTimeGreeting(),
              style: const TextStyle(
                fontSize: AppDimens.fontTitle,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
            GestureDetector(
              onTap: () => _navigateToProfile(context),
              child: CircleAvatar(
                radius: AppDimens.iconMd,
                backgroundColor: AppColors.primary1,
                child: Text(
                  _getUserInitials(authState),
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: AppDimens.fontCaption,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onViewAllTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: AppDimens.fontSubhead,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        TextButton(
          onPressed: onViewAllTap,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            AppStrings.viewAll,
            style: TextStyle(
              fontSize: AppDimens.fontBodySm,
              color: AppColors.primary1,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedCarousel(List<Post> posts) {
    final featuredItems = posts.take(5).toList();

    return SizedBox(
      height: AppDimens.featuredCarouselHeight,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.spacingXl,
        ),
        scrollDirection: Axis.horizontal,
        itemCount: featuredItems.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: AppDimens.spacingLg),
        itemBuilder: (context, index) {
          final post = featuredItems[index];
          return FeaturedPostCard(
            post: post,
            onTap: () => _navigateToDetail(context, post),
          );
        },
      ),
    );
  }

  Widget _buildErrorState(String? message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: AppDimens.iconXl,
              color: AppColors.critical,
            ),
            const SizedBox(height: AppDimens.spacingMd),
            Text(
              message ?? AppStrings.errorUnknown,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: AppDimens.fontBody,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(height: AppDimens.spacingLg),
            ElevatedButton(
              onPressed: () {
                context.read<PostsBloc>().add(const PostsFetchInitial());
              },
              child: const Text(AppStrings.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return ValueListenableBuilder<int>(
      valueListenable: _selectedNavIndex,
      builder: (context, selectedIndex, _) {
        return AppBottomNav(
          currentIndex: selectedIndex,
          onTap: (index) {
            if (index == 4) {
              _navigateToProfile(context);
            } else if (index == 0) {
              _selectedNavIndex.value = 0;
            }
          },
        );
      },
    );
  }
}

