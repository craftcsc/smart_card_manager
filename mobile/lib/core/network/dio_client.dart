import 'dart:async';
import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../error/app_failure.dart';
import '../security/secure_token_storage.dart';

/// Interceptor that:
/// 1. Injects `Authorization: Bearer <accessToken>` on protected requests.
/// 2. Handles HTTP 401 by performing a single-flight JWT refresh token rotation
///    (prevents parallel refresh races), saves the new token pair, and retries.
/// 3. Invokes [onSessionExpired] when refresh fails so UI navigates to login.
final class JwtAuthInterceptor extends Interceptor {
  JwtAuthInterceptor({
    required Dio dio,
    required SecureTokenStorage tokenStorage,
    this.onSessionExpired,
  })  : _dio = dio,
        _tokenStorage = tokenStorage;

  final Dio _dio;
  final SecureTokenStorage _tokenStorage;
  final void Function()? onSessionExpired;

  Completer<String?>? _refreshCompleter;

  bool _isAuthRoute(String path) {
    return path.contains('/auth/login') ||
        path.contains('/auth/register') ||
        path.contains('/auth/refresh');
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isAuthRoute(options.path)) {
      final token = await _tokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final alreadyRetried = err.requestOptions.extra['_retried'] == true;

    if (statusCode == 401 &&
        !alreadyRetried &&
        !_isAuthRoute(err.requestOptions.path)) {
      final newAccessToken = await _refreshAccessToken();
      if (newAccessToken != null) {
        final retryOptions = err.requestOptions;
        retryOptions.extra['_retried'] = true;
        retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
        try {
          final response = await _dio.fetch<dynamic>(retryOptions);
          handler.resolve(response);
          return;
        } on DioException catch (retryErr) {
          handler.next(retryErr);
          return;
        }
      } else {
        await _tokenStorage.clearTokens();
        onSessionExpired?.call();
      }
    }

    handler.next(err);
  }

  Future<String?> _refreshAccessToken() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        completer.complete(null);
        return null;
      }

      // Use isolated Dio instance to avoid interceptor recursion.
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: _dio.options.baseUrl,
          connectTimeout: AppConfig.connectTimeout,
          receiveTimeout: AppConfig.receiveTimeout,
          headers: const {'Content-Type': 'application/json'},
        ),
      );

      final response = await refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final tokens = response.data?['tokens'] as Map<String, dynamic>?;
      final nextAccess = tokens?['accessToken'] as String?;
      final nextRefresh = tokens?['refreshToken'] as String?;

      if (nextAccess != null && nextRefresh != null) {
        await _tokenStorage.saveTokens(
          accessToken: nextAccess,
          refreshToken: nextRefresh,
        );
        completer.complete(nextAccess);
        return nextAccess;
      }

      completer.complete(null);
      return null;
    } catch (_) {
      completer.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }
}

Dio buildAppDio({
  required SecureTokenStorage tokenStorage,
  String? baseUrl,
  void Function()? onSessionExpired,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    JwtAuthInterceptor(
      dio: dio,
      tokenStorage: tokenStorage,
      onSessionExpired: onSessionExpired,
    ),
  );

  return dio;
}

/// Maps Dio exceptions into domain-level [AppFailure] sealed types.
AppFailure mapDioExceptionToFailure(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.badResponse:
      final status = error.response?.statusCode ?? 500;
      final body = error.response?.data;
      String? message;
      String? code;

      if (body is Map<String, dynamic>) {
        final errObj = body['error'];
        if (errObj is Map<String, dynamic>) {
          message = errObj['message'] as String?;
          code = errObj['code'] as String?;
        } else {
          message = body['message'] as String?;
          code = body['reasonCode'] as String?;
        }
      }

      if (status == 401) {
        return UnauthorizedFailure(
          message: message ?? 'Sesión no válida o expirada.',
          code: code ?? 'UNAUTHORIZED',
        );
      }
      if (status == 400) {
        return ValidationFailure(
          message: message ?? 'Datos inválidos.',
          code: code ?? 'VALIDATION_ERROR',
        );
      }
      if (status == 403 || status == 409 || status == 422) {
        return BusinessRuleFailure(
          message: message ?? 'Operación rechazada por reglas bancarias.',
          code: code ?? 'BUSINESS_RULE_REJECTED',
        );
      }
      return UnexpectedFailure(
        message: message ?? 'Error del servidor ($status).',
        code: code ?? 'HTTP_$status',
      );
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
    default:
      return const NetworkFailure();
  }
}
