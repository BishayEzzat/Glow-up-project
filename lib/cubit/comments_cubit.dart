import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/comment_to_return_dto.dart';
import '../api/comments_service.dart';

abstract class CommentsState {}
class CommentsInitial extends CommentsState {}
class CommentsLoading extends CommentsState {}
class CommentsLoaded extends CommentsState {
  final List<CommentToReturnDto> comments;
  CommentsLoaded(this.comments);
}
class CommentsError extends CommentsState {
  final String message;
  CommentsError(this.message);
}

class CommentsCubit extends Cubit<CommentsState> {
  final CommentsService _commentsService;
  CommentsCubit(this._commentsService) : super(CommentsInitial());

  Future<void> fetchComments(int postId) async {
    emit(CommentsLoading());
    try {
      final comments = await _commentsService.getCommentsForPost(postId);
      emit(CommentsLoaded(comments));
    } catch (e) {
      emit(CommentsError('Failed to load comments'));
    }
  }

  Future<void> addComment(int userId, int postId, String text) async {
    emit(CommentsLoading());
    final comment = await _commentsService.addCommentOnPost(userId, postId, text);
    if (comment != null) {
      await fetchComments(postId);
    } else {
      emit(CommentsError('Failed to add comment'));
    }
  }

  Future<void> deleteComment(int commentId, int postId) async {
    emit(CommentsLoading());
    final success = await _commentsService.deleteComment(commentId);
    if (success) {
      await fetchComments(postId);
    } else {
      emit(CommentsError('Failed to delete comment'));
    }
  }

  Future<void> replyToComment(int userId, int postId, String text, {int? parentCommentId, int? parentReplyId}) async {
    emit(CommentsLoading());
    final comment = await _commentsService.replyToComment(userId, postId, text, parentCommentId: parentCommentId, parentReplyId: parentReplyId);
    if (comment != null) {
      await fetchComments(postId);
    } else {
      emit(CommentsError('Failed to reply to comment'));
    }
  }
} 