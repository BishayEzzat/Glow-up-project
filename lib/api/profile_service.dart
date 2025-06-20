import 'package:dio/dio.dart';
import '../models/user_profile_dto.dart';
import '../models/follower_dto.dart';
import '../models/feed_dto.dart';
import 'api_client.dart';

class ProfileService {
  final ApiClient _client = ApiClient();

  Future<UserProfileDto?> getUserProfile(int userId) async {
    try {
      final response = await _client.dio.get('/api/Profile/UserProfile/$userId');
      return UserProfileDto.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }

  Future<bool> updateProfile(int userId, Map<String, dynamic> data) async {
    try {
      final formData = FormData.fromMap(data);
      await _client.dio.put('/api/Profile/$userId', data: formData);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<FollowerDto>> followersList(int userId) async {
    try {
      final response = await _client.dio.get('/api/Users/FollowersList/$userId');
      return (response.data as List).map((e) => FollowerDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<FollowerDto>> followeesList(int userId) async {
    try {
      final response = await _client.dio.get('/api/Users/FolloweesList/$userId');
      return (response.data as List).map((e) => FollowerDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<FeedDto>> getUserPosts(int userId) async {
    try {
      final response = await _client.dio.get('/api/Posts/PostsByUser/$userId');
      return (response.data as List).map((e) => FeedDto.fromJson(e)).toList();
    } catch (e) {
      print('Error fetching user posts: $e');
      return [];
    }
  }

  Future<List<FeedDto>> getFavoritePosts(int userId) async {
    try {
      final response = await _client.dio.get('/api/Posts/FavoritePosts/$userId');
      return (response.data as List).map((e) => FeedDto.fromJson(e)).toList();
    } catch (e) {
      print('Error fetching favorite posts: $e');
      return [];
    }
  }

  Future<List<FeedDto>> getSharedPosts(int userId) async {
    try {
      final response = await _client.dio.get('/api/Posts/SharedPosts/$userId');
      return (response.data as List).map((e) => FeedDto.fromJson(e)).toList();
    } catch (e) {
      print('Error fetching shared posts: $e');
      return [];
    }
  }
} 