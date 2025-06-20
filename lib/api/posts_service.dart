import 'dart:io';
import 'package:dio/dio.dart';
import '../models/feed_dto.dart';
import '../models/post_to_return_dto.dart';
import 'api_client.dart';

class PostsService {
  final ApiClient _client = ApiClient();

  Future<List<FeedDto>> getAllPosts({
    required int userId,
    String? feel,
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final queryParameters = {
        'userId': userId,
        'feel': feel ?? '',
        'page': page,
        'pageSize': pageSize,
      };
      final response = await _client.dio.get(
        '/api/Posts/GetAllPosts',
        queryParameters: queryParameters,
      );
      return (response.data as List).map((e) => FeedDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<PostToReturnDto?> addNewPost(
      int userId, String caption, List<String> mediaFiles) async {
    try {
      final formData = FormData();
      formData.fields.add(MapEntry('Caption', caption));
      if (mediaFiles.isNotEmpty) {
        for (var path in mediaFiles) {
          formData.files.add(MapEntry(
            'MediaFiles',
            await MultipartFile.fromFile(path, filename: path.split('/').last),
          ));
        }
      }
      final response = await _client.dio
          .post('/api/Posts/AddNewPost/$userId', data: formData);
      return PostToReturnDto.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }

  Future<PostToReturnDto?> deletePost(int postId) async {
    try {
      final response =
          await _client.dio.delete('/api/Posts/DeletePost/$postId');
      return PostToReturnDto.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }

  Future<bool> likePost(int postId, int userId,
      {String reactType = 'like'}) async {
    try {
      await _client.dio.post('/api/Posts/AddReactToPost/$postId', data: {
        'userId': userId,
        'reactType': reactType,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<PostToReturnDto>> postsByUser(int userId) async {
    try {
      final response = await _client.dio.get('/api/Posts/PostsByUser/$userId');
      return (response.data as List)
          .map((e) => PostToReturnDto.fromJson(e))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> addFavoritePost(int userId, int postId) async {
    try {
      await _client.dio.post('/api/Posts/AddFavoritePost/$userId/$postId');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteFavoritePost(int userId, int postId) async {
    try {
      await _client.dio.delete('/api/Posts/FavoritePost/$userId/$postId');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<PostToReturnDto>> favoritePosts(int userId) async {
    try {
      final response =
          await _client.dio.get('/api/Posts/FavoritePosts/$userId');
      return (response.data as List)
          .map((e) => PostToReturnDto.fromJson(e))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> isFavoritePost(int userId, int postId) async {
    try {
      final response =
          await _client.dio.get('/api/Posts/IsFavoritePost/$userId/$postId');
      return response.data == true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> sharePost(int userId, int postId) async {
    try {
      await _client.dio.post('/api/Posts/SharePost/$userId/$postId');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<PostToReturnDto>> sharedPosts(int userId) async {
    try {
      final response = await _client.dio.get('/api/Posts/SharedPosts/$userId');
      return (response.data as List)
          .map((e) => PostToReturnDto.fromJson(e))
          .toList();
    } catch (e) {
      return [];
    }
  }
}
