import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/core_providers.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(ref.watch(dioProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    tokenStorage: ref.watch(secureTokenStorageProvider),
    cacheService: ref.watch(localCacheServiceProvider),
  );
});

final loginUseCaseProvider = Provider<LoginUseCase>(
  (ref) => LoginUseCase(ref.watch(authRepositoryProvider)),
);

final registerUseCaseProvider = Provider<RegisterUseCase>(
  (ref) => RegisterUseCase(ref.watch(authRepositoryProvider)),
);

final restoreSessionUseCaseProvider = Provider<RestoreSessionUseCase>(
  (ref) => RestoreSessionUseCase(ref.watch(authRepositoryProvider)),
);

final logoutUseCaseProvider = Provider<LogoutUseCase>(
  (ref) => LogoutUseCase(ref.watch(authRepositoryProvider)),
);

final verifySecurityPinUseCaseProvider = Provider<VerifySecurityPinUseCase>(
  (ref) => VerifySecurityPinUseCase(ref.watch(authRepositoryProvider)),
);

enum AuthStatus { initializing, authenticated, unauthenticated }

final class AuthState extends Equatable {
  const AuthState({
    required this.status,
    this.user,
    this.isSubmitting = false,
    this.errorMessage,
  });

  const AuthState.initializing() : this(status: AuthStatus.initializing);

  const AuthState.authenticated(AuthUser user)
      : this(status: AuthStatus.authenticated, user: user);

  const AuthState.unauthenticated({String? errorMessage})
      : this(
          status: AuthStatus.unauthenticated,
          errorMessage: errorMessage,
        );

  final AuthStatus status;
  final AuthUser? user;
  final bool isSubmitting;
  final String? errorMessage;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, user, isSubmitting, errorMessage];
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    ref.listen<int>(sessionExpiredSignalProvider, (prev, next) {
      if (prev != null && next > prev) {
        state = const AuthState.unauthenticated(
          errorMessage: 'Tu sesión expiró por seguridad. Inicia sesión nuevamente.',
        );
      }
    });

    Future<void>.microtask(_restoreSession);
    return const AuthState.initializing();
  }

  Future<void> _restoreSession() async {
    final result = await ref.read(restoreSessionUseCaseProvider).call();
    result.when(
      success: (user) {
        if (user != null) {
          state = AuthState.authenticated(user);
        } else {
          state = const AuthState.unauthenticated();
        }
      },
      failure: (failure) {
        state = AuthState.unauthenticated(errorMessage: failure.message);
      },
    );
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    final result = await ref.read(loginUseCaseProvider).call(
          email: email,
          password: password,
        );
    return result.when(
      success: (user) {
        state = AuthState.authenticated(user);
        return true;
      },
      failure: (failure) {
        state = AuthState(
          status: AuthStatus.unauthenticated,
          isSubmitting: false,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    final result = await ref.read(registerUseCaseProvider).call(
          fullName: fullName,
          email: email,
          password: password,
        );
    return result.when(
      success: (user) {
        state = AuthState.authenticated(user);
        return true;
      },
      failure: (failure) {
        state = AuthState(
          status: AuthStatus.unauthenticated,
          isSubmitting: false,
          errorMessage: failure.message,
        );
        return false;
      },
    );
  }

  Future<void> logout() async {
    await ref.read(logoutUseCaseProvider).call();
    state = const AuthState.unauthenticated();
  }

  Future<bool> verifySecurityPin(String pin) async {
    final result = await ref.read(verifySecurityPinUseCaseProvider).call(pin);
    return result.when(
      success: (ok) => ok,
      failure: (_) => false,
    );
  }
}

final authNotifierProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
