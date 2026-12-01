import '../../../../core/error/result.dart';
import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  Future<Result<AuthUser>> login({
    required String email,
    required String password,
  });

  Future<Result<AuthUser>> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Result<AuthUser?>> restoreSession();

  Future<Result<void>> logout();

  Future<Result<bool>> verifySecurityPin(String pin);
}
