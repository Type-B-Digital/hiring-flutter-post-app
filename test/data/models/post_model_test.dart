import 'package:flutter_test/flutter_test.dart';
import 'package:news_bay/src/core/error/exceptions.dart';
import 'package:news_bay/src/feature/home/data/models/post_model.dart';
import 'package:news_bay/src/feature/home/data/models/posts_response_model.dart';
import 'package:news_bay/src/feature/home/data/models/reactions_model.dart';

void main() {
  group('PostModel', () {
    test('fromJson_withValidJson_returnsPostModel', () {
      final json = {
        'id': 1,
        'title': 'Some title',
        'body': 'Some body',
        'userId': 9,
        'tags': ['history', 'american'],
        'reactions': ReactionsModel(likes: 183, dislikes: 29).toJson(),
        'views': 305,
      };

      final model = PostModel.fromJson(json);

      expect(model.id, 1);
      expect(model.title, 'Some title');
      expect(model.userId, 9);
      expect(model.tags, ['history', 'american']);
      expect(model.reactions, ReactionsModel(likes: 183, dislikes: 29));
      expect(model.views, 305);
    });

    test('fromJson_withMissingOptionalFields_fillsDefaults', () {
      final json = {'id': 5, 'title': 't', 'body': 'b', 'userId': 1};

      final model = PostModel.fromJson(json);

      expect(model.tags, isEmpty);
      expect(model.reactions, null);
      expect(model.views, 0);
    });

    test('fromJson_withMalformedJson_throwsParsingException', () {
      final json = {'title': 't', 'body': 'b'};

      expect(() => PostModel.fromJson(json), throwsA(isA<ParsingException>()));
    });
  });

  group('PostsResponseModel', () {
    test('fromJson_withValidEnvelope_returnsAllFields', () {
      final json = {
        'posts': [
          {'id': 1, 'title': 't1', 'body': 'b1', 'userId': 1},
          {'id': 2, 'title': 't2', 'body': 'b2', 'userId': 1},
        ],
        'total': 251,
        'skip': 0,
        'limit': 10,
      };

      final model = PostsResponseModel.fromJson(json);

      expect(model.posts.length, 2);
      expect(model.total, 251);
      expect(model.skip, 0);
      expect(model.limit, 10);
    });

    test('fromJson_withNoMatches_returnsEmptyListNotError', () {
      final json = {'posts': [], 'total': 0, 'skip': 0, 'limit': 10};

      final model = PostsResponseModel.fromJson(json);

      expect(model.posts, isEmpty);
      expect(model.total, 0);
    });
  });
}
