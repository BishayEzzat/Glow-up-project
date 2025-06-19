import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/bh_post_to_return_dto.dart';
import '../models/bh_comment_to_return_dto.dart';
import '../api/blackhat_service.dart';

abstract class BlackHatState {}
class BlackHatInitial extends BlackHatState {}
class BlackHatLoading extends BlackHatState {}
class BlackHatLoaded extends BlackHatState {
  final List<BHPostToReturnDto> posts;
  final List<BHCommentToReturnDto> comments;
  BlackHatLoaded({required this.posts, this.comments = const []});
}
class BlackHatError extends BlackHatState {
  final String message;
  BlackHatError(this.message);
}

class BlackHatCubit extends Cubit<BlackHatState> {
  final BlackHatService _service;
  BlackHatCubit(this._service) : super(BlackHatInitial());

  Future<void> fetchPosts({String? category}) async {
    emit(BlackHatLoading());
    final posts = await _service.getAllPosts(category: category);
    emit(BlackHatLoaded(posts: posts));
  }

  Future<void> addPost(int userId, String caption, String category) async {
    emit(BlackHatLoading());
    final post = await _service.addPost(userId, caption, category, []);
    if (post != null) {
      await fetchPosts(category: category);
    } else {
      emit(BlackHatError('Failed to add post'));
    }
  }

  Future<void> likePost(int postId, int userId) async {
    await _service.likePost(postId, userId);
    await fetchPosts();
  }

  Future<void> unlikePost(int postId, int userId) async {
    await _service.unlikePost(postId, userId);
    await fetchPosts();
  }

  Future<void> fetchComments(int postId) async {
    emit(BlackHatLoading());
    final comments = await _service.getAllComments(postId);
    if (state is BlackHatLoaded) {
      emit(BlackHatLoaded(posts: (state as BlackHatLoaded).posts, comments: comments));
    } else {
      emit(BlackHatLoaded(posts: [], comments: comments));
    }
  }

  Future<void> addComment(int postId, int userId, String text) async {
    emit(BlackHatLoading());
    final comment = await _service.addComment(postId, userId, text);
    if (comment != null) {
      await fetchComments(postId);
    } else {
      emit(BlackHatError('Failed to add comment'));
    }
  }

  Future<void> increaseComment(int commentId, int userId, int postId) async {
    await _service.increaseComment(commentId, userId);
    await fetchComments(postId);
  }

  Future<void> decreaseComment(int commentId, int userId, int postId) async {
    await _service.decreaseComment(commentId, userId);
    await fetchComments(postId);
  }
} 