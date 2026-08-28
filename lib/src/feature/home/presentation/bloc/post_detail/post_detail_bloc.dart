import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_bay/src/core/error/failures.dart';
import 'package:news_bay/src/feature/home/domain/repositories/posts_repository.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/post_detail/post_detail_event.dart';
import 'package:news_bay/src/feature/home/presentation/bloc/post_detail/post_detail_state.dart';

class PostDetailBloc extends Bloc<PostDetailEvent, PostDetailState> {
  final PostsRepository postsRepository;

  PostDetailBloc({required this.postsRepository})
    : super(const PostDetailState()) {
    on<PostDetailRequested>(_onRequested);
  }

  Future<void> _onRequested(
    PostDetailRequested event,
    Emitter<PostDetailState> emit,
  ) async {
    emit(state.copyWith(status: PostDetailStatus.loading, clearError: true));
    final result = await postsRepository.getPostById(event.postId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PostDetailStatus.failure,
          errorMessage: _messageFor(failure),
        ),
      ),
      (post) => emit(
        state.copyWith(
          status: PostDetailStatus.success,
          post: post,
          clearError: true,
        ),
      ),
    );
  }

  String _messageFor(Failure failure) => failure.message;
}
