import 'package:dio/dio.dart';
import '../models/bh_post_to_return_dto.dart';
import '../models/bh_comment_to_return_dto.dart';
import 'api_client.dart';

class BlackHatService {
  final ApiClient _client = ApiClient();

  Future<List<BHPostToReturnDto>> getAllPosts({String? category}) async {
    try {
      final response = await _client.dio.get('/api/BlackHat/GetAllPosts', queryParameters: category != null ? {'category': category} : null);
      return (response.data as List).map((e) => BHPostToReturnDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<BHPostToReturnDto?> addPost(int userId, String caption, String category, List<String> mediaFiles) async {
    try {
      final formData = FormData.fromMap({
        'Caption': caption,
        'Category': category,
        // TODO: Handle file uploads for MediaFiles
      });
      final response = await _client.dio.post('/api/BlackHat/AddPost/$userId', data: formData);
      return BHPostToReturnDto.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }

  Future<List<BHCommentToReturnDto>> getAllComments(int postId) async {
    try {
      final response = await _client.dio.get('/api/BlackHat/AllComments/$postId');
      return (response.data as List).map((e) => BHCommentToReturnDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<BHCommentToReturnDto?> addComment(int postId, int userId, String text) async {
    try {
      final data = {
        'userId': userId,
        'text': text,
      };
      final response = await _client.dio.post('/api/BlackHat/AddComment/$postId', data: data);
      return BHCommentToReturnDto.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }

  Future<bool> likePost(int postId, int userId) async {
    try {
      await _client.dio.post('/api/BlackHat/LikePost/$postId', queryParameters: {'userId': userId});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> unlikePost(int postId, int userId) async {
    try {
      await _client.dio.post('/api/BlackHat/UnLikePost/$postId', queryParameters: {'userId': userId});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> increaseComment(int commentId, int userId) async {
    try {
      await _client.dio.post('/api/BlackHat/IncreaseComment/$commentId', queryParameters: {'userId': userId});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> decreaseComment(int commentId, int userId) async {
    try {
      await _client.dio.post('/api/BlackHat/DecreaseComment/$commentId', queryParameters: {'userId': userId});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<BHPostToReturnDto?> mostPopularPostThisDay() async {
    try {
      final response = await _client.dio.get('/api/BlackHat/MostPopularPostThisDay');
      return BHPostToReturnDto.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }

  Future<BHPostToReturnDto?> mostPostReactedThisWeek() async {
    try {
      final response = await _client.dio.get('/api/BlackHat/MostPostReactedThisWeek');
      return BHPostToReturnDto.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }
} 