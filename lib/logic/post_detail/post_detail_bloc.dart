import 'package:flutter_bloc/flutter_bloc.dart';
import 'post_detail_event.dart';
import 'post_detail_state.dart';
import '../../data/repositories/posts_repository.dart';

class PostDetailBloc extends Bloc<PostDetailEvent, PostDetailState> {
  final PostsRepository repository;

  PostDetailBloc({required this.repository}) : super(PostDetailInitial()) {
    on<LoadPostDetail>(_onLoadPostDetail);
  }

  Future<void> _onLoadPostDetail(
    LoadPostDetail event,
    Emitter<PostDetailState> emit,
  ) async {
    emit(PostDetailLoading());

    final result = await repository.getPostById(event.postId);

    result.fold(
      (failure) => emit(PostDetailError(failure.message)),
      (post) => emit(PostDetailLoaded(post)),
    );
  }
}
