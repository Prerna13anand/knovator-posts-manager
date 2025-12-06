import 'package:hive/hive.dart';
import '../models/post_model.dart';
import '../../core/error/exceptions.dart';

abstract class PostsLocalDataSource {
  Future<List<PostModel>> getCachedPosts();
  Future<void> cachePosts(List<PostModel> posts);
  Future<void> markPostAsRead(int postId);
  Future<PostModel?> getCachedPostById(int postId);
}

class PostsLocalDataSourceImpl implements PostsLocalDataSource {
  static const String postsBoxName = 'posts';

  @override
  Future<List<PostModel>> getCachedPosts() async {
    try {
      final box = await Hive.openBox<PostModel>(postsBoxName);
      return box.values.toList();
    } catch (e) {
      throw CacheException('Failed to load cached posts: ${e.toString()}');
    }
  }

  @override
  Future<void> cachePosts(List<PostModel> posts) async {
    try {
      final box = await Hive.openBox<PostModel>(postsBoxName);
      
      // Create a map of existing posts to preserve read status
      final existingPosts = <int, PostModel>{};
      for (var post in box.values) {
        existingPosts[post.id] = post;
      }
      
      // Clear and re-add posts, preserving read status
      await box.clear();
      for (var post in posts) {
        final existingPost = existingPosts[post.id];
        final postToCache = existingPost != null && existingPost.isRead
            ? post.copyWith(isRead: true)
            : post;
        await box.put(post.id, postToCache);
      }
    } catch (e) {
      throw CacheException('Failed to cache posts: ${e.toString()}');
    }
  }

  @override
  Future<void> markPostAsRead(int postId) async {
    try {
      final box = await Hive.openBox<PostModel>(postsBoxName);
      final post = box.get(postId);
      
      if (post != null) {
        await box.put(postId, post.copyWith(isRead: true));
      }
    } catch (e) {
      throw CacheException('Failed to mark post as read: ${e.toString()}');
    }
  }

  @override
  Future<PostModel?> getCachedPostById(int postId) async {
    try {
      final box = await Hive.openBox<PostModel>(postsBoxName);
      return box.get(postId);
    } catch (e) {
      throw CacheException('Failed to get cached post: ${e.toString()}');
    }
  }
}
