import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
import 'package:news_bay/src/core/error/failures.dart';
import 'package:news_bay/src/feature/home/domain/entities/post_entity.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/post_detail/post_detail_bloc.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/post_detail/post_detail_event.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/post_detail/post_detail_state.dart';
import '../../../helpers/test_helpers.dart';

void main() {
  late MockPostsRepository postsRepository;

  const tPost = Post(id: 1, title: 'Title', body: 'Body', userId: 9);

  setUp(() {
    postsRepository = MockPostsRepository();
  });

  PostDetailBloc buildBloc() =>
      PostDetailBloc(postsRepository: postsRepository);

  blocTest<PostDetailBloc, PostDetailState>(
    'postDetailRequested_onSuccess_emitsLoadingThenSuccessWithPost',
    build: () {
      when(
        () => postsRepository.getPostById(1),
      ).thenAnswer((_) async => const Right(tPost));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const PostDetailRequested(1)),
    expect: () => [
      const PostDetailState(status: PostDetailStatus.loading),
      const PostDetailState(status: PostDetailStatus.success, post: tPost),
    ],
  );

  blocTest<PostDetailBloc, PostDetailState>(
    'postDetailRequested_onNotFound_emitsFailureWithServerMessage',
    build: () {
      when(() => postsRepository.getPostById(999)).thenAnswer(
        (_) async => const Left(ServerFailure('Not found', statusCode: 404)),
      );
      return buildBloc();
    },
    act: (bloc) => bloc.add(const PostDetailRequested(999)),
    expect: () => [
      const PostDetailState(status: PostDetailStatus.loading),
      const PostDetailState(
        status: PostDetailStatus.failure,
        errorMessage: 'Not found',
      ),
    ],
  );

  blocTest<PostDetailBloc, PostDetailState>(
    'postDetailRequested_onNetworkError_emitsFailureState',
    build: () {
      when(
        () => postsRepository.getPostById(1),
      ).thenAnswer((_) async => const Left(NetworkFailure('no internet')));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const PostDetailRequested(1)),
    expect: () => [
      const PostDetailState(status: PostDetailStatus.loading),
      const PostDetailState(
        status: PostDetailStatus.failure,
        errorMessage: 'no internet',
      ),
    ],
  );

  blocTest<PostDetailBloc, PostDetailState>(
    'retry_afterFailure_reEmitsLoadingThenSuccess',
    build: () {
      when(
        () => postsRepository.getPostById(1),
      ).thenAnswer((_) async => const Left(NetworkFailure('no internet')));
      return buildBloc();
    },
    act: (bloc) async {
      bloc.add(const PostDetailRequested(1));
      await Future.delayed(Duration.zero);
      when(
        () => postsRepository.getPostById(1),
      ).thenAnswer((_) async => const Right(tPost));
      bloc.add(const PostDetailRequested(1));
    },
    expect: () => [
      const PostDetailState(status: PostDetailStatus.loading),
      const PostDetailState(
        status: PostDetailStatus.failure,
        errorMessage: 'no internet',
      ),
      const PostDetailState(status: PostDetailStatus.loading),
      const PostDetailState(status: PostDetailStatus.success, post: tPost),
    ],
  );
}
