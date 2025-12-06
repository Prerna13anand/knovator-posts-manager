import 'package:equatable/equatable.dart';
import '../../data/models/post_model.dart';

abstract class PostListState extends Equatable {
  const PostListState();

  @override
  List<Object> get props => [];
}

class PostListInitial extends PostListState {}

class PostListLoading extends PostListState {}

class PostListLoaded extends PostListState {
  final List<PostModel> posts;
  final bool isRefreshing;

  const PostListLoaded({
    required this.posts,
    this.isRefreshing = false,
  });

  @override
  List<Object> get props => [posts, isRefreshing];

  PostListLoaded copyWith({
    List<PostModel>? posts,
    bool? isRefreshing,
  }) {
    return PostListLoaded(
      posts: posts ?? this.posts,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }
}

class PostListError extends PostListState {
  final String message;
  final List<PostModel>? cachedPosts;

  const PostListError({
    required this.message,
    this.cachedPosts,
  });

  @override
  List<Object> get props => [message, cachedPosts ?? []];
}
