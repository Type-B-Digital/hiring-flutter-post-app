import 'package:flutter_test/flutter_test.dart';
import 'package:news_bay/library.dart';

void main() {
  group('fromJson', () {
    test('fromJson_withCompleteJson_mapsAllFields', () {
      final json = {
        'id': 7,
        'icon': '📖',
        'postHeading': 'Heading',
        'postContent': 'Content',
        'publisherName': 'John Doe',
        'likes': '42',
        'comments': '3',
        'publishedAt': '2026-01-15T10:30:00.000Z',
        'isFeatured': true,
      };

      final post = PostModel.fromJson(json);

      expect(post.id, 7);
      expect(post.postHeading, 'Heading');
      expect(post.publisherName, 'John Doe');
      expect(post.likes, '42');
      expect(post.isFeatured, isTrue);
      expect(post.publishedAt, DateTime.parse('2026-01-15T10:30:00.000Z'));
    });

    test('fromJson_withMissingOptionalFields_appliesDefaults', () {
      final json = {'id': 1};

      final post = PostModel.fromJson(json);

      expect(post.postHeading, '');
      expect(post.postContent, '');
      expect(post.publisherName, '');
      expect(post.likes, '');
      expect(post.comments, '');
      expect(post.isFeatured, isFalse);
    });

    test('fromJson_withMalformedPublishedAt_fallsBackToNow', () {
      final json = {'id': 1, 'publishedAt': 'not-a-date'};

      final before = DateTime.now();
      final post = PostModel.fromJson(json);
      final after = DateTime.now();

      expect(
        post.publishedAt.isAfter(before.subtract(const Duration(seconds: 1))) &&
            post.publishedAt.isBefore(after.add(const Duration(seconds: 1))),
        isTrue,
        reason: 'malformed publishedAt should fall back to DateTime.now()',
      );
    });

    test('fromJson_withMissingId_throws', () {
      final json = {'postHeading': 'Heading'};

      expect(() => PostModel.fromJson(json), throwsA(isA<TypeError>()));
    });
  });

  group('toJson', () {
    test('toJson_thenFromJson_roundTripsToEquivalentModel', () {
      final original = PostModel(
        id: 7,
        icon: '📖',
        postHeading: 'Heading',
        postContent: 'Content',
        publisherName: 'John Doe',
        likes: '42',
        comments: '3',
        publishedAt: DateTime.utc(2026, 1, 15, 10, 30),
        isFeatured: true,
      );

      final roundTripped = PostModel.fromJson(original.toJson());

      expect(roundTripped.id, original.id);
      expect(roundTripped.postHeading, original.postHeading);
      expect(roundTripped.publishedAt, original.publishedAt);
      expect(roundTripped.isFeatured, original.isFeatured);
    });
  });
}
