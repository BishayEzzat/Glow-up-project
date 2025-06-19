import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/feed_dto.dart';
import '../api/posts_service.dart';

abstract class FeedState {}
class FeedInitial extends FeedState {}
class FeedLoading extends FeedState {}
class FeedLoaded extends FeedState {
  final List<FeedDto> feed;
  FeedLoaded(this.feed);
}
class FeedError extends FeedState {
  final String message;
  FeedError(this.message);
}

class FeedCubit extends Cubit<FeedState> {
  final PostsService _postsService;
  final int userId;
  FeedCubit(this._postsService, this.userId) : super(FeedInitial());

  Future<void> fetchFeed({String? feel}) async {
    emit(FeedLoading());
    try {
      final feed = await _postsService.getAllPosts(userId: userId, feel: feel);
      emit(FeedLoaded(feed));
    } catch (e) {
      emit(FeedError('Failed to load feed'));
    }
  }

  Future<void> refreshFeed({String? feel}) async {
    await fetchFeed(feel: feel);
  }

  Future<void> likePost(int postId, int userId) async {
    if (state is FeedLoaded) {
      final currentFeed = (state as FeedLoaded).feed;
      final updatedFeed = currentFeed.map((post) {
        if (post.postId == postId) {
          return post.copyWith(reactionsCount: post.reactionsCount + 1);
        }
        return post;
      }).toList();
      
      // Optimistic update
      emit(FeedLoaded(updatedFeed));
      
      try {
        await _postsService.likePost(postId, userId);
      } catch (e) {
        // Revert on error
        emit(FeedLoaded(currentFeed));
        emit(FeedError('Failed to like post'));
      }
    }
  }

  Future<void> favoritePost(int userId, int postId) async {
    if (state is FeedLoaded) {
      final currentFeed = (state as FeedLoaded).feed;
      final updatedFeed = currentFeed.map((post) {
        if (post.postId == postId) {
          return post.copyWith(isShared: true);
        }
        return post;
      }).toList();
      
      // Optimistic update
      emit(FeedLoaded(updatedFeed));
      
      try {
        await _postsService.addFavoritePost(userId, postId);
      } catch (e) {
        // Revert on error
        emit(FeedLoaded(currentFeed));
        emit(FeedError('Failed to add to favorites'));
      }
    }
  }

  Future<void> unfavoritePost(int userId, int postId) async {
    if (state is FeedLoaded) {
      final currentFeed = (state as FeedLoaded).feed;
      final updatedFeed = currentFeed.map((post) {
        if (post.postId == postId) {
          return post.copyWith(isShared: false);
        }
        return post;
      }).toList();
      
      // Optimistic update
      emit(FeedLoaded(updatedFeed));
      
      try {
        await _postsService.deleteFavoritePost(userId, postId);
      } catch (e) {
        // Revert on error
        emit(FeedLoaded(currentFeed));
        emit(FeedError('Failed to remove from favorites'));
      }
    }
  }

  Future<void> sharePost(int userId, int postId) async {
    if (state is FeedLoaded) {
      final currentFeed = (state as FeedLoaded).feed;
      final updatedFeed = currentFeed.map((post) {
        if (post.postId == postId) {
          return post.copyWith(sharesCount: post.sharesCount + 1);
        }
        return post;
      }).toList();
      
      // Optimistic update
      emit(FeedLoaded(updatedFeed));
      
      try {
        await _postsService.sharePost(userId, postId);
      } catch (e) {
        // Revert on error
        emit(FeedLoaded(currentFeed));
        emit(FeedError('Failed to share post'));
      }
    }
  }
} 