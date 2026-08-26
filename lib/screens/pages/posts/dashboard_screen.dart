import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/blocs/posts_bloc/posts_bloc.dart';
import '../../../core/blocs/posts_bloc/posts_event.dart';
import '../../../core/blocs/posts_bloc/posts_state.dart';
import '../../../core/models/posts_model.dart';
import '../../../core/models/user_model.dart';
import '../../../theme/app_theme.dart';
import '../auth/profile_screen.dart';
import 'post_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  final User user;
  final VoidCallback? onNavigateToProfile;
  final bool hideBottomNavBar;

  const DashboardScreen({
    super.key,
    required this.user,
    this.onNavigateToProfile,
    this.hideBottomNavBar = false,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<PostsBloc>().add(PostsFetchRequested());
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<PostsBloc>().add(PostsLoadMoreRequested());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    final initials = widget.user.initials.isNotEmpty
        ? widget.user.initials
        : 'EH';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primary1,
          onRefresh: () async {
            context.read<PostsBloc>().add(PostsRefreshRequested());
          },
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'Good Morning!',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.onSurface,
                              letterSpacing: -0.4,
                            ),
                          ),

                          GestureDetector(
                            onTap: () {
                              if (widget.onNavigateToProfile != null) {
                                widget.onNavigateToProfile!();
                              } else {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProfileScreen(user: widget.user),
                                  ),
                                );
                              }
                            },
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                color: AppTheme.primary1,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F4F6),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (query) {
                            context.read<PostsBloc>().add(
                              PostsSearchQueryChanged(query),
                            );
                          },
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.onSurface,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search posts ...',
                            hintStyle: const TextStyle(
                              color: Color(0xFF9E9EA9),
                              fontSize: 13,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: Color(0xFF8C8C9A),
                              size: 20,
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.clear,
                                      size: 18,
                                      color: AppTheme.secondary,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      context.read<PostsBloc>().add(
                                        const PostsSearchQueryChanged(''),
                                      );
                                    },
                                  )
                                : null,
                            fillColor: Colors.transparent,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              BlocBuilder<PostsBloc, PostsState>(
                builder: (context, state) {
                  if (state.status == PostsStatus.loading &&
                      state.posts.isEmpty) {
                    return const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primary1,
                        ),
                      ),
                    );
                  }

                  if (state.status == PostsStatus.failure &&
                      state.posts.isEmpty) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                size: 48,
                                color: AppTheme.critical,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                state.errorMessage ??
                                    'An error occurred while loading posts',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.secondary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  context.read<PostsBloc>().add(
                                    PostsFetchRequested(),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(140, 44),
                                ),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  if (state.posts.isEmpty) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.search_off_rounded,
                              size: 48,
                              color: AppTheme.secondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              state.searchQuery.isNotEmpty
                                  ? 'No posts matching "${state.searchQuery}"'
                                  : 'No posts available',
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppTheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final featuredPosts = state.posts.take(3).toList();
                  final recentPosts = state.posts.skip(3).toList();

                  return SliverMainAxisGroup(
                    slivers: [
                      if (featuredPosts.isNotEmpty &&
                          state.searchQuery.isEmpty) ...[
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Featured Posts',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.onSurface,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {},
                                  child: const Text(
                                    'View All',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.primary1,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 220,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              itemCount: featuredPosts.length,
                              itemBuilder: (context, index) {
                                final post = featuredPosts[index];
                                return _buildFeaturedPostCard(
                                  context,
                                  post,
                                  index,
                                );
                              },
                            ),
                          ),
                        ),
                      ],

                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                state.searchQuery.isNotEmpty
                                    ? 'Search Results'
                                    : 'Recent Posts',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.onSurface,
                                ),
                              ),
                              if (state.searchQuery.isEmpty)
                                const Text(
                                  'View All',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.primary1,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final listToDisplay = state.searchQuery.isNotEmpty
                                ? state.posts
                                : recentPosts;
                            if (index < listToDisplay.length) {
                              final post = listToDisplay[index];
                              return _buildRecentPostCard(context, post, index);
                            } else {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 20.0,
                                ),
                                child: Center(
                                  child: state.hasReachedMax
                                      ? const Text(
                                          'No more posts to load',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.secondary,
                                          ),
                                        )
                                      : const CircularProgressIndicator(
                                          color: AppTheme.primary1,
                                          strokeWidth: 2,
                                        ),
                                ),
                              );
                            }
                          },
                          childCount:
                              (state.searchQuery.isNotEmpty
                                  ? state.posts.length
                                  : recentPosts.length) +
                              (state.hasReachedMax ? 1 : 1),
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

  Widget _buildFeaturedPostCard(BuildContext context, Post post, int index) {
    final displayTitle = index == 0
        ? '10 Tips for Better iOS Development'
        : index == 1
        ? 'SwiftUI Animations Guide'
        : post.title;
    final authorName = index == 0
        ? 'John Doe'
        : index == 1
        ? 'Jessica'
        : 'User ${post.userId}';
    final likesCount = index == 0 ? 142 : post.likes;

    return GestureDetector(
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => PostDetailScreen(post: post)));
      },
      child: Container(
        width: 250,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: AppTheme.primary1,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary1.withOpacity(0.18),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFF36B37E),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: const Center(
                  child: Text('📖', style: TextStyle(fontSize: 32)),
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      displayTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        height: 1.25,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.person,
                          color: Color(0xFF6BAA95),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          authorName,
                          style: const TextStyle(
                            color: Color(0xFF7A7A8A),
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.favorite, color: Colors.red, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          '$likesCount',
                          style: const TextStyle(
                            color: Color(0xFF5A5A6A),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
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
    );
  }

  Widget _buildRecentPostCard(BuildContext context, Post post, int index) {
    final authorInitials = index == 0 ? 'AM' : 'U${post.userId}';
    final authorName = index == 0 ? 'Alice Miller' : 'Author ${post.userId}';
    final title = index == 0
        ? 'Understanding SwiftData Architecture'
        : post.title;
    final body = index == 0
        ? 'Learn how to implement SwiftData in your iOS applications with practical examples...'
        : post.body;
    final likes = index == 0 ? 24 : post.likes;
    final comments = index == 0 ? 8 : (post.views % 12);
    final timeAgo = index == 0 ? '2h ago' : '${(index + 1) * 3}h ago';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => PostDetailScreen(post: post)),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Author Row matching Figma
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE5E7EB),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        authorInitials,
                        style: const TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    authorName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.onSurface,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 6),

              Text(
                body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF71717A),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  const Icon(Icons.favorite, size: 14, color: Colors.red),
                  const SizedBox(width: 4),
                  Text(
                    '$likes',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF71717A),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 14,
                    color: Color(0xFF71717A),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$comments',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF71717A),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    Icons.access_time_rounded,
                    size: 14,
                    color: Color(0xFF71717A),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    timeAgo,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF71717A),
                    ),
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
