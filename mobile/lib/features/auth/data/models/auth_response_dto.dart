import '../../domain/entities/auth_tokens.dart';
import '../../domain/entities/auth_user.dart';

final class AuthResponseDto {
  const AuthResponseDto({
    required this.user,
    required this.tokens,
  });

  factory AuthResponseDto.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>;
    final tokensJson = json['tokens'] as Map<String, dynamic>;
    return AuthResponseDto(
      user: AuthUser(
        id: userJson['id'] as String,
        email: userJson['email'] as String,
        fullName: userJson['fullName'] as String,
        role: userJson['role'] as String,
      ),
      tokens: AuthTokens(
        accessToken: tokensJson['accessToken'] as String,
        refreshToken: tokensJson['refreshToken'] as String,
        expiresInSeconds: (tokensJson['expiresInSeconds'] as num).toInt(),
      ),
    );
  }

  final AuthUser user;
  final AuthTokens tokens;
}

AuthUser parseAuthUser(Map<String, dynamic> userJson) {
  return AuthUser(
    id: userJson['id'] as String,
    email: userJson['email'] as String,
    fullName: userJson['fullName'] as String,
    role: userJson['role'] as String,
  );
}
