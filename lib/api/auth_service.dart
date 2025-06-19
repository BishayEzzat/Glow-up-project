import 'package:dio/dio.dart';
import '../models/register_dto.dart';
import '../models/login_dto.dart';
import '../models/user.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _client = ApiClient();

  Future<UserDto?> register(RegisterDto dto) async {
    try {
      final response = await _client.dio.post(
        '/api/Account/Register',
        data: dto.toJson(),
      );
      return UserDto.fromJson(response.data);
    } on DioException catch (e) {
      print('Registration error: ${e.message}');
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Connection timeout. Please check your internet connection.');
      }
      throw Exception('Registration failed: ${e.message}');
    } catch (e) {
      print('Unexpected error during registration: $e');
      throw Exception('An unexpected error occurred during registration.');
    }
  }

  Future<UserDto?> login(LoginDto dto) async {
    try {
      final response = await _client.dio.post(
        '/api/Account/Login',
        data: dto.toJson(),
      );
      return UserDto.fromJson(response.data);
    } on DioException catch (e) {
      print('Login error: ${e.message}');
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Connection timeout. Please check your internet connection.');
      }
      if (e.response?.statusCode == 401) {
        throw Exception('Invalid email or password.');
      }
      throw Exception('Login failed: ${e.message}');
    } catch (e) {
      print('Unexpected error during login: $e');
      throw Exception('An unexpected error occurred during login.');
    }
  }
} 