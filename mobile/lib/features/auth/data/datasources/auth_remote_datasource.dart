import 'package:dio/dio.dart';
import '../../domain/entities/auth_user.dart';
import '../models/auth_response_dto.dart';

final class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AuthResponseDto> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return AuthResponseDto.fromJson(res.data!);
  }

  Future<AuthResponseDto> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'fullName': fullName,
        'email': email,
        'password': password,
      },
    );
    return AuthResponseDto.fromJson(res.data!);
  }

  Future<AuthUser> fetchCurrentUser() async {
    final res = await _dio.get<Map<String, dynamic>>('/auth/me');
    return parseAuthUser(res.data!['user'] as Map<String, dynamic>);
  }

  Future<void> logout({String? refreshToken}) async {
    await _dio.post<void>(
      '/auth/logout',
      data: {'refreshToken': refreshToken},
    );
  }

  Future<bool> verifyPin(String pin) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/verify-pin',
      data: {'pin': pin},
    );
    return res.data?['verified'] == true;
  }
}
