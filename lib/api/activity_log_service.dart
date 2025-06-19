import 'package:dio/dio.dart';
import '../models/activity_log_dto.dart';
import 'api_client.dart';

class ActivityLogService {
  final ApiClient _client = ApiClient();

  Future<List<ActivityLogDto>> getUserActivityLogs(int userId) async {
    try {
      final response = await _client.dio.get('/api/ActivityLogs/user/$userId');
      return (response.data as List).map((e) => ActivityLogDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<ActivityLogDto>> getBlackHatUserActivities(int userId) async {
    try {
      final response = await _client.dio.get('/api/BlackHat/UserActivities/$userId');
      return (response.data as List).map((e) => ActivityLogDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }
} 