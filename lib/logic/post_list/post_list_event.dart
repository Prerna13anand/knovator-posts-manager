import 'package:equatable/equatable.dart';

abstract class PostListEvent extends Equatable {
  const PostListEvent();

  @override
  List<Object> get props => [];
}

class LoadPostsFromCache extends PostListEvent {}

class FetchPostsFromApi extends PostListEvent {}

class MarkPostAsRead extends PostListEvent {
  final int postId;

  const MarkPostAsRead(this.postId);

  @override
  List<Object> get props => [postId];
}

class RefreshPosts extends PostListEvent {}
