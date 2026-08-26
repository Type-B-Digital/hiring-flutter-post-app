import 'package:flutter_post_app/core/models/posts_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final tPostJson = {
    'id': 1,
    'title': 'His mother had always taught him...',
    'body': 'His mother had always taught him that how he presented himself...',
    'tags': ['history', 'american'],
    'reactions': {
      'likes': 192,
      'dislikes': 25,
    },
    'views': 305,
    'userId': 121,
  };

  const tPost = Post(
    id: 1,
    title: 'His mother had always taught him...',
    body: 'His mother had always taught him that how he presented himself...',
    tags: ['history', 'american'],
    likes: 192,
    dislikes: 25,
    views: 305,
    userId: 121,
  );

  group('Post Model Serialization', () {
    test('fromJson_validMap_returnsPostEntity', () {
      final result = Post.fromJson(tPostJson);
      expect(result, equals(tPost));
    });

    test('fromJson_integerReactions_handlesGracefully', () {
      final jsonWithIntReactions = Map<String, dynamic>.from(tPostJson);
      jsonWithIntReactions['reactions'] = 192;

      final result = Post.fromJson(jsonWithIntReactions);
      expect(result.likes, 192);
      expect(result.dislikes, 0);
    });

    test('PostsResponse_fromJson_validMap_returnsPostsResponseObject', () {
      final responseJson = {
        'posts': [tPostJson],
        'total': 251,
        'skip': 0,
        'limit': 10,
      };

      final result = PostsResponse.fromJson(responseJson);

      expect(result.posts.length, 1);
      expect(result.total, 251);
      expect(result.hasReachedMax, false);
    });
  });
}
