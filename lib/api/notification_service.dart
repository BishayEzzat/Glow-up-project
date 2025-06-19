import 'package:dio/dio.dart';
import '../models/notification_dto.dart';
import 'api_client.dart';

class NotificationService {
  final ApiClient _client = ApiClient();

  Future<List<NotificationDto>> getNotifications(int userId) async {
    try {
      final response = await _client.dio.get('/api/Notifications/$userId');
      return (response.data as List).map((e) => NotificationDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> markAllAsRead(int userId) async {
    try {
      await _client.dio.put('/api/Notifications/read/$userId');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> markAsRead(int notificationId, int userId) async {
    try {
      await _client.dio.put('/api/Notifications/read/$notificationId/$userId');
      return true;
    } catch (e) {
      return false;
    }
  }
} 