import 'package:news_bay/library.dart';

class PostPage {
  const PostPage({
    required this.posts,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<PostModel> posts;
  final int total;
  final int skip;
  final int limit;

  bool get hasMore => skip + posts.length < total;
}

abstract class PostRepository {
  Future<PostPage> fetchPosts({int limit = 10, int skip = 0});
  Future<PostPage> searchPosts({required String query, int limit = 10, int skip = 0});
}

/// In-memory stand-in for the real `/posts` and `/posts/search` endpoints.
/// [networkDelay] defaults to a small artificial delay for UI realism in the
/// app; pass `Duration.zero` (the default used in tests) to keep tests fast.
class InMemoryPostRepository implements PostRepository {
  InMemoryPostRepository({List<Map<String, dynamic>>? seedData, this.networkDelay = Duration.zero})
    : _allPosts = (seedData ?? mockPostsData).map(PostModel.fromJson).toList();

  final List<PostModel> _allPosts;
  final Duration networkDelay;

  @override
  Future<PostPage> fetchPosts({int limit = 10, int skip = 0}) async {
    if (networkDelay > Duration.zero) await Future.delayed(networkDelay);
    return _paginate(_allPosts, limit: limit, skip: skip);
  }

  @override
  Future<PostPage> searchPosts({required String query, int limit = 10, int skip = 0}) async {
    if (networkDelay > Duration.zero) await Future.delayed(networkDelay);

    final q = query.trim().toLowerCase();
    final matches = q.isEmpty
        ? _allPosts
        : _allPosts
              .where(
                (p) =>
                    p.postHeading.toLowerCase().contains(q) ||
                    p.postContent.toLowerCase().contains(q) ||
                    p.publisherName.toLowerCase().contains(q),
              )
              .toList();

    return _paginate(matches, limit: limit, skip: skip);
  }

  PostPage _paginate(List<PostModel> source, {required int limit, required int skip}) {
    final total = source.length;
    final start = skip.clamp(0, total);
    final end = (skip + limit).clamp(0, total);
    return PostPage(posts: source.sublist(start, end), total: total, skip: skip, limit: limit);
  }
}
