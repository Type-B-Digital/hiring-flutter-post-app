import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:news_bay/library.dart';

enum PostListStatus { initial, loading, loaded, error }

class PostListProvider extends ChangeNotifier {
  PostListProvider({
    required this._repository,
    this.pageSize = AppConfig.paginationLimit,
    this._searchDebounce = AppConfig.debounceMs,
  });

  final PostRepository _repository;
  final int pageSize;
  final Duration _searchDebounce;

  Timer? _debounceTimer;

  List<PostModel> _posts = [];
  List<PostModel> get posts => List.unmodifiable(_posts);

  int _total = 0;
  int get total => _total;

  bool get hasMore => _posts.length < _total;

  PostListStatus _status = PostListStatus.initial;
  PostListStatus get status => _status;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String _query = '';
  String get query => _query;
  bool get isSearching => _query.isNotEmpty;

  Future<void> loadInitial() async {
    _status = PostListStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final page = await _fetchPage(skip: 0);
      _posts = page.posts;
      _total = page.total;
      _status = PostListStatus.loaded;
    } catch (_) {
      _status = PostListStatus.error;
      _errorMessage = 'Failed to load posts. Pull down to try again.';
    }
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || _status == PostListStatus.loading || !hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final page = await _fetchPage(skip: _posts.length);
      _posts = [..._posts, ...page.posts];
      _total = page.total;
    } catch (_) {}
    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> refresh() => loadInitial();

  void search(String value) {
    _query = value.trim();
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_searchDebounce, loadInitial);
  }

  void clearSearch() {
    _debounceTimer?.cancel();
    _query = '';
    loadInitial();
  }

  Future<PostPage> _fetchPage({required int skip}) {
    return _query.isEmpty
        ? _repository.fetchPosts(limit: pageSize, skip: skip)
        : _repository.searchPosts(query: _query, limit: pageSize, skip: skip);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
