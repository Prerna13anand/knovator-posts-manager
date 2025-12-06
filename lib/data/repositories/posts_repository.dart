import 'package:dartz/dartz.dart';
import '../models/post_model.dart';
import '../datasources/posts_remote_data_source.dart';
import '../datasources/posts_local_data_source.dart';
import '../../core/error/failure.dart';
import '../../core/error/exceptions.dart';

abstract class PostsRepository {
  Future<Either<Failure, List<PostModel>>> getPosts();
  Future<Either<Failure, PostModel>> getPostById(int id);
  Future<Either<Failure, void>> markPostAsRead(int postId);
  Future<Either<Failure, List<PostModel>>> getCachedPosts();
}

class PostsRepositoryImpl implements PostsRepository {
  final PostsRemoteDataSource remoteDataSource;
  final PostsLocalDataSource localDataSource;

  PostsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<PostModel>>> getPosts() async {
    try {
      // Fetch from API
      final remotePosts = await remoteDataSource.fetchAllPosts();
      
      // Cache the posts
      await localDataSource.cachePosts(remotePosts);
      
      // Return cached posts (which now have read status preserved)
      final cachedPosts = await localDataSource.getCachedPosts();
      return Right(cachedPosts);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, PostModel>> getPostById(int id) async {
    try {
      // Try to get from cache first
      final cachedPost = await localDataSource.getCachedPostById(id);
      if (cachedPost != null) {
        return Right(cachedPost);
      }

      // If not in cache, fetch from API
      final remotePost = await remoteDataSource.fetchPostById(id);
      return Right(remotePost);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> markPostAsRead(int postId) async {
    try {
      await localDataSource.markPostAsRead(postId);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to mark as read: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<PostModel>>> getCachedPosts() async {
    try {
      final cachedPosts = await localDataSource.getCachedPosts();
      return Right(cachedPosts);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to load cached posts: ${e.toString()}'));
    }
  }
}
