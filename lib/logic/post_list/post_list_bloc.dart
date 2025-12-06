import 'package:flutter_bloc/flutter_bloc.dart';
import 'post_list_event.dart';
import 'post_list_state.dart';
import '../../data/repositories/posts_repository.dart';

class PostListBloc extends Bloc<PostListEvent, PostListState> {
  final PostsRepository repository;

  PostListBloc({required this.repository}) : super(PostListInitial()) {
    on<LoadPostsFromCache>(_onLoadPostsFromCache);
    on<FetchPostsFromApi>(_onFetchPostsFromApi);
    on<MarkPostAsRead>(_onMarkPostAsRead);
    on<RefreshPosts>(_onRefreshPosts);
  }

  Future<void> _onLoadPostsFromCache(
    LoadPostsFromCache event,
    Emitter<PostListState> emit,
  ) async {
    emit(PostListLoading());

    final result = await repository.getCachedPosts();

    result.fold(
      (failure) {
        // If no cached data, try to fetch from API
        add(FetchPostsFromApi());
      },
      (posts) {
        if (posts.isEmpty) {
          // If cache is empty, fetch from API
          add(FetchPostsFromApi());
        } else {
          emit(PostListLoaded(posts: posts));
          // Fetch fresh data in background
          add(FetchPostsFromApi());
        }
      },
    );
  }

  Future<void> _onFetchPostsFromApi(
    FetchPostsFromApi event,
    Emitter<PostListState> emit,
  ) async {
    // Show loading only if no posts are currently displayed
    final currentState = state;
    if (currentState is! PostListLoaded) {
      emit(PostListLoading());
    } else {
      emit(currentState.copyWith(isRefreshing: true));
    }

    final result = await repository.getPosts();

    result.fold(
      (failure) {
        if (currentState is PostListLoaded) {
          // Keep showing cached data with error message
          emit(PostListError(
            message: failure.message,
            cachedPosts: currentState.posts,
          ),);
        } else {
          emit(PostListError(message: failure.message));
        }
      },
      (posts) {
        emit(PostListLoaded(posts: posts, isRefreshing: false));
      },
    );
  }

  Future<void> _onMarkPostAsRead(
    MarkPostAsRead event,
    Emitter<PostListState> emit,
  ) async {
    await repository.markPostAsRead(event.postId);

    // Reload posts from cache to reflect the change
    final result = await repository.getCachedPosts();
    result.fold(
      (failure) {
        // Keep current state if marking as read fails
      },
      (posts) {
        emit(PostListLoaded(posts: posts));
      },
    );
  }

  Future<void> _onRefreshPosts(
    RefreshPosts event,
    Emitter<PostListState> emit,
  ) async {
    final currentState = state;
    if (currentState is PostListLoaded) {
      emit(currentState.copyWith(isRefreshing: true));
    }

    final result = await repository.getPosts();

    result.fold(
      (failure) {
        if (currentState is PostListLoaded) {
          emit(PostListError(
            message: failure.message,
            cachedPosts: currentState.posts,
          ),);
        } else {
          emit(PostListError(message: failure.message));
        }
      },
      (posts) {
        emit(PostListLoaded(posts: posts, isRefreshing: false));
      },
    );
  }
}
