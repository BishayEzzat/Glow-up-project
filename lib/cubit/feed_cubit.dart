import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/feed_dto.dart';
import '../api/posts_service.dart';

abstract class FeedState {}

class FeedInitial extends FeedState {}

class FeedLoading extends FeedState {}

class FeedLoaded extends FeedState {
  final List<FeedDto> feed;
  final bool hasReachedMax;
  final int page;

  FeedLoaded({
    required this.feed,
    this.hasReachedMax = false,
    this.page = 1,
  });

  FeedLoaded copyWith({
    List<FeedDto>? feed,
    bool? hasReachedMax,
    int? page,
  }) {
    return FeedLoaded(
      feed: feed ?? this.feed,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      page: page ?? this.page,
    );
  }
}

class FeedError extends FeedState {
  final String message;
  FeedError(this.message);
}

class FeedCubit extends Cubit<FeedState> {
  final PostsService _postsService;
  final int userId;
  final int _pageSize = 10;

  FeedCubit(this._postsService, this.userId) : super(FeedInitial());

  Future<void> fetchFeed({String? feel}) async {
    if (state is FeedLoading && feel == null) return;

    final currentState = state;
    int pageToFetch = 1;
    List<FeedDto> oldPosts = [];
    bool isNewFilter = feel != null;

    if (currentState is FeedLoaded && !isNewFilter) {
      // This is a fetch for the next page
      if (currentState.hasReachedMax) return;
      pageToFetch = currentState.page + 1;
      oldPosts = currentState.feed;
    } else {
      // This is an initial fetch or a refresh/filter change
      emit(FeedLoading());
    }

    try {
      final newPosts = await _postsService.getAllPosts(
        userId: userId,
        feel: feel,
        page: pageToFetch,
        pageSize: _pageSize,
      );
      print('Fetched posts from backend: \\${newPosts.length}');
      final limitedPosts = newPosts.take(_pageSize).toList();
      emit(FeedLoaded(
        feed: oldPosts + limitedPosts,
        hasReachedMax: limitedPosts.length < _pageSize,
        page: pageToFetch,
      ));
    } catch (e) {
      emit(FeedError('Failed to load feed: ${e.toString()}'));
    }
  }

  Future<void> refreshFeed({String? feel}) async {
    // By setting state back to initial, we force a full refresh.
    emit(FeedInitial());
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
      
      emit((state as FeedLoaded).copyWith(feed: updatedFeed));
      
      try {
        await _postsService.likePost(postId, userId);
      } catch (e) {
        emit((state as FeedLoaded).copyWith(feed: currentFeed));
        // Optionally show an error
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
      
      emit((state as FeedLoaded).copyWith(feed: updatedFeed));
      
      try {
        await _postsService.addFavoritePost(userId, postId);
      } catch (e) {
        emit((state as FeedLoaded).copyWith(feed: currentFeed));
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
      
      emit((state as FeedLoaded).copyWith(feed: updatedFeed));
      
      try {
        await _postsService.deleteFavoritePost(userId, postId);
      } catch (e) {
        emit((state as FeedLoaded).copyWith(feed: currentFeed));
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
      
      emit((state as FeedLoaded).copyWith(feed: updatedFeed));
      
      try {
        await _postsService.sharePost(userId, postId);
      } catch (e) {
        emit((state as FeedLoaded).copyWith(feed: currentFeed));
      }
    }
  }
} 