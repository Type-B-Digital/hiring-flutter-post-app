import 'dart:convert';
import 'package:flutter_post_app/core/data/posts/apis/posts_api_functions.dart';
import 'package:flutter_post_app/core/exeptions/exceptions_and_errors.dart';
import 'package:flutter_post_app/core/models/posts_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late MockHttpClient mockHttpClient;
  late PostsAPIFunctionsData dataSource;
  const baseUrl = 'https://dummyjson.com';

  setUp(() {
    mockHttpClient = MockHttpClient();
    dataSource = PostsAPIFunctionsData(client: mockHttpClient, baseUrl: baseUrl);
    registerFallbackValue(Uri.parse('$baseUrl/posts'));
  });

  group('getPosts', () {
    final tResponseJson = {
      'posts': [
        {
          'id': 1,
          'title': 'Test Post',
          'body': 'Test Body',
          'tags': ['test'],
          'reactions': {'likes': 10, 'dislikes': 1},
          'views': 100,
          'userId': 1,
        }
      ],
      'total': 1,
      'skip': 0,
      'limit': 10,
    };

    test('getPosts_successfulResponse_returnsPostsResponse', () async {
      when(() => mockHttpClient.get(any()))
          .thenAnswer((_) async => http.Response(jsonEncode(tResponseJson), 200));

      final result = await dataSource.getPosts(limit: 10, skip: 0);

      expect(result, isA<PostsResponse>());
      expect(result.posts.first.title, 'Test Post');
    });

    test('getPosts_serverError_throwsServerException', () async {
      when(() => mockHttpClient.get(any()))
          .thenAnswer((_) async => http.Response('Server Error', 500));

      final call = dataSource.getPosts(limit: 10, skip: 0);

      expect(() => call, throwsA(isA<ServerException>()));
    });
  });

  group('searchPosts', () {
    final tSearchResponseJson = {
      'posts': [],
      'total': 0,
      'skip': 0,
      'limit': 10,
    };

    test('searchPosts_withQuery_returnsPaginatedResults', () async {
      when(() => mockHttpClient.get(any()))
          .thenAnswer((_) async => http.Response(jsonEncode(tSearchResponseJson), 200));

      final result = await dataSource.searchPosts(query: 'love', limit: 10, skip: 0);

      expect(result.posts, isEmpty);
      expect(result.total, 0);
    });
  });

  group('getPostById', () {
    final tPostJson = {
      'id': 1,
      'title': 'Single Post',
      'body': 'Single Body',
      'tags': ['single'],
      'reactions': {'likes': 5, 'dislikes': 0},
      'views': 50,
      'userId': 2,
    };

    test('getPostById_existingId_returnsPost', () async {
      when(() => mockHttpClient.get(any()))
          .thenAnswer((_) async => http.Response(jsonEncode(tPostJson), 200));

      final result = await dataSource.getPostById(1);

      expect(result.id, 1);
      expect(result.title, 'Single Post');
    });

    test('getPostById_nonExistingId_throwsServerException', () async {
      when(() => mockHttpClient.get(any()))
          .thenAnswer((_) async => http.Response('Not Found', 404));

      final call = dataSource.getPostById(999);

      expect(() => call, throwsA(isA<ServerException>()));
    });
  });
}
