import '../models/post_model.dart';
import '../../core/services/network_service.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/error/exceptions.dart';

abstract class PostsRemoteDataSource {
  Future<List<PostModel>> fetchAllPosts();
  Future<PostModel> fetchPostById(int id);
}

class PostsRemoteDataSourceImpl implements PostsRemoteDataSource {
  final NetworkService networkService;

  PostsRemoteDataSourceImpl({required this.networkService});

  @override
  Future<List<PostModel>> fetchAllPosts() async {
    try {
      final response = await networkService.get(ApiEndpoints.posts);
      
      if (response is List) {
        return response
            .map((json) => PostModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException('Invalid response format');
      }
    } catch (e) {
      if (e is NetworkException || e is ServerException) {
        rethrow;
      }
      throw ServerException('Failed to fetch posts: ${e.toString()}');
    }
  }

  @override
  Future<PostModel> fetchPostById(int id) async {
    try {
      final response = await networkService.get(ApiEndpoints.postDetail(id));
      
      if (response is Map<String, dynamic>) {
        return PostModel.fromJson(response);
      } else {
        throw ServerException('Invalid response format');
      }
    } catch (e) {
      if (e is NetworkException || e is ServerException) {
        rethrow;
      }
      throw ServerException('Failed to fetch post details: ${e.toString()}');
    }
  }
}
