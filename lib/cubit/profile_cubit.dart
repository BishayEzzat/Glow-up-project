import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/user_profile_dto.dart';
import '../models/follower_dto.dart';
import '../api/profile_service.dart';

abstract class ProfileState {}
class ProfileInitial extends ProfileState {}
class ProfileLoading extends ProfileState {}
class ProfileUpdateSuccess extends ProfileState {}
class ProfileLoaded extends ProfileState {
  final UserProfileDto profile;
  final List<FollowerDto> followers;
  final List<FollowerDto> followees;
  ProfileLoaded({required this.profile, this.followers = const [], this.followees = const []});
}
class ProfileError extends ProfileState {
  final String message;
  ProfileError(this.message);
}

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileService _profileService;
  ProfileCubit(this._profileService) : super(ProfileInitial());

  Future<void> fetchProfile(int userId) async {
    emit(ProfileLoading());
    final profile = await _profileService.getUserProfile(userId);
    if (profile != null) {
      emit(ProfileLoaded(profile: profile));
    } else {
      emit(ProfileError('Failed to load profile'));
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
      final followers = await _profileService.followersList(userId);
      emit(ProfileLoaded(
        profile: (state as ProfileLoaded).profile,
        followers: followers,
        followees: (state as ProfileLoaded).followees,
      ));
    }
  }

  Future<void> fetchFollowees(int userId) async {
    if (state is ProfileLoaded) {
      final followees = await _profileService.followeesList(userId);
      emit(ProfileLoaded(
        profile: (state as ProfileLoaded).profile,
        followers: (state as ProfileLoaded).followers,
        followees: followees,
      ));
    }
  }
} 