import 'package:dio/dio.dart';
import '../models/user_return_dto.dart';
import 'api_client.dart';

class UserService {
  final ApiClient _client = ApiClient();

  Future<List<UserReturnDto>> searchUsers(String searchTerm) async {
    try {
      final response = await _client.dio.get('/api/Users/Search', queryParameters: {'searchTerm': searchTerm});
      return (response.data as List).map((e) => UserReturnDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<UserReturnDto>> getAllUsers() async {
    try {
      final response = await _client.dio.get('/api/Users/AllUsers');
      return (response.data as List).map((e) => UserReturnDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> followUser(int followerId, int followeeId) async {
    try {
      await _client.dio.post('/api/Users/FollowUser/$followerId/$followeeId');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> unfollowUser(int followerId, int followeeId) async {
    try {
      await _client.dio.post('/api/Users/UnFollowUser/$followerId/$followeeId');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> isFollowing(int followerId, int followeeId) async {
    try {
      final response = await _client.dio.get('/api/Users/IsFollowing/$followerId/$followeeId');
      return response.data == true;
    } catch (e) {
      return false;
    }
  }
} 