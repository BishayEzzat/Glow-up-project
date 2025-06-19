import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/user.dart';
import '../models/login_dto.dart';
import '../models/register_dto.dart';
import '../api/auth_service.dart';

abstract class AuthState {}
class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthAuthenticated extends AuthState {
  final UserDto user;
  AuthAuthenticated(this.user);
}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;
  AuthCubit(this._authService) : super(AuthInitial());

  Future<void> login(LoginDto dto) async {
    emit(AuthLoading());
    try {
      final user = await _authService.login(dto);
      if (user != null && user.token != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthError('Login failed - invalid response'));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> register(RegisterDto dto) async {
    emit(AuthLoading());
    try {
      final user = await _authService.register(dto);
      if (user != null && user.token != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthError('Registration failed - invalid response'));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  void logout() {
    emit(AuthInitial());
  }
} 