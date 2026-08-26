import 'package:flutter_test/flutter_test.dart';
import 'package:newsbay/features/posts/data/models/post_model.dart';
import 'package:newsbay/features/posts/domain/entities/post.dart';

void main() {
  const tReactionsModel = PostReactionsModel(likes: 192, dislikes: 25);
  const tPostModel = PostModel(
    id: 1,
    title: 'His mother had always taught him',
    body: 'His mother had always taught him not to ever think of himself...',
    tags: ['history', 'american', 'crime'],
    reactions: tReactionsModel,
    views: 305,
    userId: 121,
  );

  final tPostJson = {
    'id': 1,
    'title': 'His mother had always taught him',
    'body': 'His mother had always taught him not to ever think of himself...',
    'tags': ['history', 'american', 'crime'],
    'reactions': {
      'likes': 192,
      'dislikes': 25,
    },
    'views': 305,
    'userId': 121,
  };

  group('PostReactionsModel', () {
    test('subclass_isSubclassOfPostReactionsEntity_returnsTrue', () {
      expect(tReactionsModel, isA<PostReactions>());
    });

    test('fromJson_withMapJson_returnsCorrectModel', () {
      final json = {'likes': 192, 'dislikes': 25};
      final result = PostReactionsModel.fromJson(json);

      expect(result.likes, 192);
      expect(result.dislikes, 25);
    });

    test('fromJson_withNullOrInvalidJson_returnsZeroReactions', () {
      final result = PostReactionsModel.fromJson(null);

      expect(result.likes, 0);
      expect(result.dislikes, 0);
    });


    test('toJson_withModel_returnsExpectedMap', () {
      final result = tReactionsModel.toJson();

      expect(result, {'likes': 192, 'dislikes': 25});
    });

    test('fromEntity_withPostReactions_returnsMatchingModel', () {
      const entity = PostReactions(likes: 50, dislikes: 5);
      final result = PostReactionsModel.fromEntity(entity);

      expect(result.likes, 50);
      expect(result.dislikes, 5);
    });
  });

  group('PostModel', () {
    test('subclass_isSubclassOfPostEntity_returnsTrue', () {
      expect(tPostModel, isA<Post>());
    });

    test('fromJson_withCompleteValidJson_returnsCorrectPostModel', () {
      final result = PostModel.fromJson(tPostJson);

      expect(result, equals(tPostModel));
      expect(result.id, 1);
      expect(result.title, 'His mother had always taught him');
      expect(result.tags, ['history', 'american', 'crime']);
      expect(result.reactions.likes, 192);
      expect(result.views, 305);
      expect(result.userId, 121);
    });

    test('fromJson_withEmptyOrNullFields_returnsPostModelWithDefaultValues', () {
      final emptyJson = <String, dynamic>{};
      final result = PostModel.fromJson(emptyJson);

      expect(result.id, 0);
      expect(result.title, '');
      expect(result.body, '');
      expect(result.tags, isEmpty);
      expect(result.reactions.likes, 0);
      expect(result.views, 0);
      expect(result.userId, 0);
    });

    test('toJson_withPostModel_returnsExpectedJsonMap', () {
      final result = tPostModel.toJson();

      expect(result, equals(tPostJson));
    });

    test('fromEntity_withPostEntity_returnsMatchingPostModel', () {
      const postEntity = Post(
        id: 2,
        title: 'Title 2',
        body: 'Body 2',
        tags: ['tech'],
        reactions: PostReactions(likes: 10, dislikes: 1),
        views: 100,
        userId: 42,
      );

      final result = PostModel.fromEntity(postEntity);

      expect(result.id, 2);
      expect(result.title, 'Title 2');
      expect(result.userId, 42);
    });
  });

  group('PaginatedPostsModel', () {
    const tPaginatedModel = PaginatedPostsModel(
      posts: [tPostModel],
      total: 251,
      skip: 0,
      limit: 10,
    );

    final tPaginatedJson = {
      'posts': [tPostJson],
      'total': 251,
      'skip': 0,
      'limit': 10,
    };

    test('subclass_isSubclassOfPaginatedPostsEntity_returnsTrue', () {
      expect(tPaginatedModel, isA<PaginatedPosts>());
    });

    test('fromJson_withValidJson_returnsCorrectPaginatedPostsModel', () {
      final result = PaginatedPostsModel.fromJson(tPaginatedJson);

      expect(result.posts.length, 1);
      expect(result.total, 251);
      expect(result.skip, 0);
      expect(result.limit, 10);
      expect(result.hasMore, true);
    });

    test('hasMore_whenAllPostsFetched_returnsFalse', () {
      const completedModel = PaginatedPostsModel(
        posts: [tPostModel],
        total: 1,
        skip: 0,
        limit: 10,
      );

      expect(completedModel.hasMore, false);
    });

    test('hasMore_whenSkipPlusPostsExceedsOrEqualsTotal_returnsFalse', () {
      const completedModel = PaginatedPostsModel(
        posts: [tPostModel],
        total: 10,
        skip: 9,
        limit: 10,
      );

      expect(completedModel.hasMore, false);
    });

    test('toJson_withPaginatedPostsModel_returnsExpectedJsonMap', () {
      final result = tPaginatedModel.toJson();

      expect(result, equals(tPaginatedJson));
    });
  });
}
