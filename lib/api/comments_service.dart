import 'package:dio/dio.dart';
import '../models/comment_to_return_dto.dart';
import 'api_client.dart';

class CommentsService {
  final ApiClient _client = ApiClient();

  Future<List<CommentToReturnDto>> getCommentsForPost(int postId) async {
    try {
      final response = await _client.dio.get('/api/Comments/GetCommentsForPost/$postId');
      return (response.data as List).map((e) => CommentToReturnDto.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<CommentToReturnDto?> addCommentOnPost(int userId, int postId, String text, {String? mediaPath}) async {
    try {
      final formData = FormData.fromMap({
        'Text': text,
        // TODO: Handle file upload for 'Media'
      });
      final response = await _client.dio.post('/api/Comments/AddCommentOnPost/$userId/$postId', data: formData);
      return CommentToReturnDto.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }

  Future<bool> deleteComment(int commentId) async {
    try {
      await _client.dio.delete('/api/Comments/DeleteComment/$commentId');
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<CommentToReturnDto?> replyToComment(int userId, int postId, String text, {String? mediaPath, int? parentCommentId, int? parentReplyId}) async {
    try {
      final formData = FormData.fromMap({
        'Text': text,
        if (parentCommentId != null) 'ParentCommentId': parentCommentId,
        if (parentReplyId != null) 'ParentReplyId': parentReplyId,
        // TODO: Handle file upload for 'Media'
      });
      final response = await _client.dio.post('/api/Comments/ReplyToComment/$userId/$postId', data: formData);
      return CommentToReturnDto.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }
} 