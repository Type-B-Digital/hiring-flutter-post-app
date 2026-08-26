import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:newsbay/core/error/failures.dart';
import 'package:newsbay/core/error/result.dart';
import 'package:newsbay/features/posts/domain/entities/post.dart';
import 'package:newsbay/features/posts/domain/repositories/posts_repository.dart';
import 'package:newsbay/features/posts/domain/usecases/get_post_details_use_case.dart';
import 'package:newsbay/features/posts/domain/usecases/get_posts_use_case.dart';
import 'package:newsbay/features/posts/domain/usecases/search_posts_use_case.dart';

class MockPostsRepository extends Mock implements PostsRepository {}

void main() {
  late MockPostsRepository mockRepository;
  late GetPostsUseCase getPostsUseCase;
  late SearchPostsUseCase searchPostsUseCase;
  late GetPostDetailsUseCase getPostDetailsUseCase;

  setUp(() {
    mockRepository = MockPostsRepository();
    getPostsUseCase = GetPostsUseCase(mockRepository);
    searchPostsUseCase = SearchPostsUseCase(mockRepository);
    getPostDetailsUseCase = GetPostDetailsUseCase(mockRepository);
  });

  const tPost = Post(
    id: 1,
    title: 'Test Post',
    body: 'Test Body',
    tags: ['tech'],
    reactions: PostReactions(likes: 10, dislikes: 1),
    views: 100,
    userId: 5,
  );

  const tPaginatedPosts = PaginatedPosts(
    posts: [tPost],
    total: 50,
    skip: 0,
    limit: 10,
  );

  group('GetPostsUseCase', () {
    test('call_whenRepositorySucceeds_returnsSuccessWithPaginatedPosts', () async {
      when(
        () => mockRepository.getPosts(skip: 0, limit: 10),
      ).thenAnswer((_) async => const Success(tPaginatedPosts));

      final result = await getPostsUseCase(skip: 0, limit: 10);

      expect(result, isA<Success<PaginatedPosts>>());
      expect((result as Success<PaginatedPosts>).data, tPaginatedPosts);
      verify(() => mockRepository.getPosts(skip: 0, limit: 10)).called(1);
    });

    test('call_whenRepositoryFails_returnsErrWithFailure', () async {
      when(
        () => mockRepository.getPosts(skip: 0, limit: 10),
      ).thenAnswer((_) async => const Err(NetworkFailure()));

      final result = await getPostsUseCase(skip: 0, limit: 10);

      expect(result, isA<Err<PaginatedPosts>>());
      expect((result as Err<PaginatedPosts>).failure, isA<NetworkFailure>());
    });
  });

  group('SearchPostsUseCase', () {
    test('call_whenRepositorySucceeds_returnsSuccessWithSearchResults', () async {
      when(
        () => mockRepository.searchPosts(query: 'love', skip: 0, limit: 10),
      ).thenAnswer((_) async => const Success(tPaginatedPosts));

      final result = await searchPostsUseCase(query: 'love', skip: 0, limit: 10);

      expect(result, isA<Success<PaginatedPosts>>());
      expect((result as Success<PaginatedPosts>).data, tPaginatedPosts);
      verify(() => mockRepository.searchPosts(query: 'love', skip: 0, limit: 10)).called(1);
    });

    test('call_whenRepositoryFails_returnsErrWithFailure', () async {
      when(
        () => mockRepository.searchPosts(query: 'love', skip: 0, limit: 10),
      ).thenAnswer((_) async => const Err(ServerFailure()));

      final result = await searchPostsUseCase(query: 'love', skip: 0, limit: 10);

      expect(result, isA<Err<PaginatedPosts>>());
      expect((result as Err<PaginatedPosts>).failure, isA<ServerFailure>());
    });
  });

  group('GetPostDetailsUseCase', () {
    test('call_whenRepositorySucceeds_returnsSuccessWithPost', () async {
      when(
        () => mockRepository.getPostDetails(1),
      ).thenAnswer((_) async => const Success(tPost));

      final result = await getPostDetailsUseCase(1);

      expect(result, isA<Success<Post>>());
      expect((result as Success<Post>).data, tPost);
      verify(() => mockRepository.getPostDetails(1)).called(1);
    });

    test('call_whenRepositoryFails_returnsErrWithFailure', () async {
      when(
        () => mockRepository.getPostDetails(1),
      ).thenAnswer((_) async => const Err(ServerFailure()));

      final result = await getPostDetailsUseCase(1);

      expect(result, isA<Err<Post>>());
      expect((result as Err<Post>).failure, isA<ServerFailure>());
    });
  });
}
