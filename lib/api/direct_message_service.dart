import 'package:dio/dio.dart';
import '../models/message_dto.dart';
import '../models/chat_dto.dart';
import 'api_client.dart';

class DirectMessageService {
  final ApiClient _client = ApiClient();

  Future<MessageDto?> sendMessage(int senderId, int recipientId, String content) async {
    try {
      final data = {'content': content};
      final response = await _client.dio.post(
        '/api/DirectMessage/send/$recipientId',
        queryParameters: {'senderId': senderId},
        data: data,
      );
      return MessageDto.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }

  Future<List<MessageDto>> getMessages(int userId, int otherUserId) async {
    try {
      final response = await _client.dio.get(
        '/api/DirectMessage/messages/$otherUserId',
        queryParameters: {'userId': userId},
      );
      return (response.data as List).map((e) => MessageDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<MessageDto>> getUnread(int userId) async {
    try {
      final response = await _client.dio.get(
        '/api/DirectMessage/unread',
        queryParameters: {'userId': userId},
      );
      return (response.data as List).map((e) => MessageDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<ChatDto>> getChats(int userId) async {
    try {
      final response = await _client.dio.get(
        '/api/DirectMessage/chats',
        queryParameters: {'userId': userId},
      );
      return (response.data as List).map((e) => ChatDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> markAsRead(int userId, int senderId) async {
    try {
      await _client.dio.put(
        '/api/DirectMessage/mark-as-read/$senderId',
        queryParameters: {'userId': userId},
      );
      return true;
    } catch (e) {
      return false;
    }
  }
} 