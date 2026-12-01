import 'package:equatable/equatable.dart';

/// Exhaustive sealed failure hierarchy (Dart 3) for predictable error handling
/// across Data, Domain, and Presentation layers.
sealed class AppFailure extends Equatable {
  const AppFailure({
    required this.message,
    this.code,
  });

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure({
    super.message = 'Sin conexión con el servidor bancario. Verifica tu red.',
    super.code = 'NETWORK_ERROR',
  });
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure({
    super.message = 'Tu sesión expiró. Inicia sesión nuevamente.',
    super.code = 'UNAUTHORIZED',
  });
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure({
    required super.message,
    super.code = 'VALIDATION_ERROR',
  });
}

final class BusinessRuleFailure extends AppFailure {
  const BusinessRuleFailure({
    required super.message,
    required super.code,
  });
}

final class SecurityFailure extends AppFailure {
  const SecurityFailure({
    super.message = 'Confirmación de seguridad cancelada o inválida.',
    super.code = 'SECURITY_CHECK_FAILED',
  });
}

final class CacheFailure extends AppFailure {
  const CacheFailure({
    super.message = 'No se pudo acceder al almacenamiento en caché local.',
    super.code = 'CACHE_ERROR',
  });
}

final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure({
    super.message = 'Ocurrió un error inesperado. Intenta nuevamente.',
    super.code = 'UNEXPECTED_ERROR',
  });
}
