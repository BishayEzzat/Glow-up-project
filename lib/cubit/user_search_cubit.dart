import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/user_return_dto.dart';
import '../api/user_service.dart';

abstract class UserSearchState {}
class UserSearchInitial extends UserSearchState {}
class UserSearchLoading extends UserSearchState {}
class UserSearchLoaded extends UserSearchState {
  final List<UserReturnDto> users;
  UserSearchLoaded(this.users);
}
class UserSearchError extends UserSearchState {
  final String message;
  UserSearchError(this.message);
}

class UserSearchCubit extends Cubit<UserSearchState> {
  final UserService _service;
  UserSearchCubit(this._service) : super(UserSearchInitial());

  Future<void> searchUsers(String searchTerm) async {
    emit(UserSearchLoading());
    try {
      final users = await _service.searchUsers(searchTerm);
      emit(UserSearchLoaded(users));
    } catch (e) {
      emit(UserSearchError('Failed to search users'));
    }
  }

  Future<void> getAllUsers() async {
    emit(UserSearchLoading());
    try {
      final users = await _service.getAllUsers();
      emit(UserSearchLoaded(users));
    } catch (e) {
      emit(UserSearchError('Failed to load users'));
    }
  }

  Future<void> followUser(int followerId, int followeeId) async {
    await _service.followUser(followerId, followeeId);
    await getAllUsers();
  }

  Future<void> unfollowUser(int followerId, int followeeId) async {
    await _service.unfollowUser(followerId, followeeId);
    await getAllUsers();
  }
} 