import '../../../../core/error/app_failure.dart';
import '../../../../core/error/result.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

final class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthUser>> call({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    if (!cleanEmail.contains('@') || cleanEmail.length < 5) {
      return const FailureResult(
        ValidationFailure(message: 'Ingresa un correo electrónico válido.'),
      );
    }
    if (password.length < 6) {
      return const FailureResult(
        ValidationFailure(
          message: 'La contraseña debe tener al menos 6 caracteres.',
        ),
      );
    }
    return _repository.login(email: cleanEmail, password: password);
  }
}

final class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthUser>> call({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (fullName.trim().length < 3) {
      return const FailureResult(
        ValidationFailure(message: 'Ingresa tu nombre completo.'),
      );
    }
    if (!email.trim().contains('@')) {
      return const FailureResult(
        ValidationFailure(message: 'Ingresa un correo electrónico válido.'),
      );
    }
    if (password.length < 8 ||
        !RegExp(r'[A-Z]').hasMatch(password) ||
        !RegExp(r'[0-9]').hasMatch(password)) {
      return const FailureResult(
        ValidationFailure(
          message:
              'La contraseña requiere 8+ caracteres, una mayúscula y un número.',
        ),
      );
    }
    return _repository.register(
      fullName: fullName.trim(),
      email: email.trim(),
      password: password,
    );
  }
}

final class RestoreSessionUseCase {
  const RestoreSessionUseCase(this._repository);
  final AuthRepository _repository;
  Future<Result<AuthUser?>> call() => _repository.restoreSession();
}

final class LogoutUseCase {
  const LogoutUseCase(this._repository);
  final AuthRepository _repository;
  Future<Result<void>> call() => _repository.logout();
}

final class VerifySecurityPinUseCase {
  const VerifySecurityPinUseCase(this._repository);
  final AuthRepository _repository;
  Future<Result<bool>> call(String pin) => _repository.verifySecurityPin(pin);
}
