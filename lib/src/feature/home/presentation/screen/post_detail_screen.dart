import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_bay/src/core/presentation/widgets/error_view.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/post_detail/post_detail_bloc.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/post_detail/post_detail_event.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/post_detail/post_detail_state.dart';
import 'package:news_bay/src/feature/home/presentation/widgets/post_interaction_counter_widget.dart';

class PostDetailScreen extends StatefulWidget {
  final int postId;

  const PostDetailScreen({super.key, required this.postId});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PostDetailBloc>().add(PostDetailRequested(widget.postId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post'),
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<PostDetailBloc>().add(
            PostDetailRequested(widget.postId),
          );
        },
        child: BlocBuilder<PostDetailBloc, PostDetailState>(
          builder: (context, state) {
            if (state.status == PostDetailStatus.initial ||
                state.status == PostDetailStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == PostDetailStatus.failure) {
              return ErrorView(
                message: state.errorMessage ?? 'Something went wrong.',
                onRetry: () => context.read<PostDetailBloc>().add(
                  PostDetailRequested(widget.postId),
                ),
              );
            }
            if (state.status == PostDetailStatus.success) {
              final post = state.post!;
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.title ?? "-",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: post.tags
                          .map((t) => Chip(label: Text(t)))
                          .toList(growable: false),
                    ),
                    const SizedBox(height: 16),
                    Text(post.body ?? "-", style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 24),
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
              );
            }

            return ErrorView(
              message: state.errorMessage ?? 'Something went wrong.',
              onRetry: () => context.read<PostDetailBloc>().add(
                PostDetailRequested(widget.postId),
              ),
            );
          },
        ),
      ),
    );
  }
}
