import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';
import '../models/login_dto.dart';
import '../models/register_dto.dart';
import '../api/auth_service.dart';
import '../api/api_client.dart';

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

  Future<void> _saveAuthData(UserDto user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(user.toJson()));
    ApiClient().setToken(user.token);
  }

  Future<void> checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user');
    if (userData != null) {
      final user = UserDto.fromJson(jsonDecode(userData));
      if (user.token != null) {
        ApiClient().setToken(user.token);
        emit(AuthAuthenticated(user));
      }
    }
  }

  Future<void> login(LoginDto dto) async {
    emit(AuthLoading());
    try {
      final user = await _authService.login(dto);
      if (user != null && user.token != null) {
        await _saveAuthData(user);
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
        await _saveAuthData(user);
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthError('Registration failed - invalid response'));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    ApiClient().setToken(null);
    emit(AuthInitial());
  }
} 