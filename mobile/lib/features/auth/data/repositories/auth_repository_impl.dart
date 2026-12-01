import 'package:dio/dio.dart';
import '../../../../core/cache/local_cache_service.dart';
import '../../../../core/error/app_failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/security/secure_token_storage.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required SecureTokenStorage tokenStorage,
    required LocalCacheService cacheService,
  })  : _remoteDataSource = remoteDataSource,
        _tokenStorage = tokenStorage,
        _cacheService = cacheService;

  final AuthRemoteDataSource _remoteDataSource;
  final SecureTokenStorage _tokenStorage;
  final LocalCacheService _cacheService;

  @override
  Future<Result<AuthUser>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _remoteDataSource.login(
        email: email,
        password: password,
      );
      await _tokenStorage.saveTokens(
        accessToken: response.tokens.accessToken,
        refreshToken: response.tokens.refreshToken,
      );
      return Success(response.user);
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }

  @override
  Future<Result<AuthUser>> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _remoteDataSource.register(
        fullName: fullName,
        email: email,
        password: password,
      );
      await _tokenStorage.saveTokens(
        accessToken: response.tokens.accessToken,
        refreshToken: response.tokens.refreshToken,
      );
      return Success(response.user);
    } on DioException catch (e) {
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }

  @override
  Future<Result<AuthUser?>> restoreSession() async {
    try {
      final accessToken = await _tokenStorage.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) {
        return const Success(null);
      }
      final user = await _remoteDataSource.fetchCurrentUser();
      return Success(user);
    } on DioException catch (e) {
      final failure = mapDioExceptionToFailure(e);
      if (failure is UnauthorizedFailure) {
        await _tokenStorage.clearTokens();
        return const Success(null);
      }
      return FailureResult(failure);
    } catch (_) {
      return const Success(null);
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      try {
        await _remoteDataSource.logout(refreshToken: refreshToken);
      } catch (_) {
        // Proceed with local token wipe even if server is offline
      }
      await _tokenStorage.clearTokens();
      await _cacheService.clearAllCache();
      return const Success(null);
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }

  @override
  Future<Result<bool>> verifySecurityPin(String pin) async {
    try {
      final verified = await _remoteDataSource.verifyPin(pin);
      return Success(verified);
    } on DioException catch (e) {
      if (e.response?.statusCode == 403) {
        return const Success(false);
      }
      return FailureResult(mapDioExceptionToFailure(e));
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }
}
