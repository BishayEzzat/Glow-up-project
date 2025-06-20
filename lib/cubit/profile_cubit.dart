import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/user_profile_dto.dart';
import '../models/follower_dto.dart';
import '../models/feed_dto.dart';
import '../api/profile_service.dart';

abstract class ProfileState {}
class ProfileInitial extends ProfileState {}
class ProfileLoading extends ProfileState {}
class ProfileUpdateSuccess extends ProfileState {}
class ProfileLoaded extends ProfileState {
  final UserProfileDto profile;
  final List<FollowerDto> followers;
  final List<FollowerDto> followees;
  final List<FeedDto> userPosts;
  final List<FeedDto> favoritePosts;
  final List<FeedDto> sharedPosts;

  ProfileLoaded({
    required this.profile,
    this.followers = const [],
    this.followees = const [],
    this.userPosts = const [],
    this.favoritePosts = const [],
    this.sharedPosts = const [],
  });

  ProfileLoaded copyWith({
    UserProfileDto? profile,
    List<FollowerDto>? followers,
    List<FollowerDto>? followees,
    List<FeedDto>? userPosts,
    List<FeedDto>? favoritePosts,
    List<FeedDto>? sharedPosts,
  }) {
    return ProfileLoaded(
      profile: profile ?? this.profile,
      followers: followers ?? this.followers,
      followees: followees ?? this.followees,
      userPosts: userPosts ?? this.userPosts,
      favoritePosts: favoritePosts ?? this.favoritePosts,
      sharedPosts: sharedPosts ?? this.sharedPosts,
    );
  }
}
class ProfileError extends ProfileState {
  final String message;
  ProfileError(this.message);
}

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileService _profileService;
  ProfileCubit(this._profileService) : super(ProfileInitial());

  Future<void> fetchProfile(int userId) async {
    try {
      emit(ProfileLoading());
      final profile = await _profileService.getUserProfile(userId);
      if (profile != null) {
        emit(ProfileLoaded(profile: profile));
        // Also fetch posts
        fetchUserPosts(userId);
        fetchFavoritePosts(userId);
      } else {
        emit(ProfileError('Failed to load profile'));
      }
    } catch (e) {
      emit(ProfileError('Error fetching profile: ${e.toString()}'));
    }
  }

  Future<void> fetchUserPosts(int userId) async {
    if (state is ProfileLoaded) {
      final currentState = state as ProfileLoaded;
      try {
        final posts = await _profileService.getUserPosts(userId);
        emit(currentState.copyWith(userPosts: posts));
      } catch (e) {
        // Handle error, maybe emit a new error state or log
      }
    }
  }

  Future<void> fetchFavoritePosts(int userId) async {
    if (state is ProfileLoaded) {
      final currentState = state as ProfileLoaded;
      try {
        final posts = await _profileService.getFavoritePosts(userId);
        emit(currentState.copyWith(favoritePosts: posts));
      } catch (e) {
        // Handle error
      }
    }
  }

  Future<void> updateProfile(int userId, Map<String, dynamic> data) async {
    emit(ProfileLoading());
    final success = await _profileService.updateProfile(userId, data);
    if (success) {
      await fetchProfile(userId);
    } else {
      emit(ProfileError('Failed to update profile'));
    }
  }

  Future<void> fetchFollowers(int userId) async {
    if (state is ProfileLoaded) {
      final currentState = state as ProfileLoaded;
      final followers = await _profileService.followersList(userId);
      emit(currentState.copyWith(followers: followers));
    }
  }

  Future<void> fetchFollowees(int userId) async {
    if (state is ProfileLoaded) {
      final currentState = state as ProfileLoaded;
      final followees = await _profileService.followeesList(userId);
      emit(currentState.copyWith(followees: followees));
    }
  }
} 