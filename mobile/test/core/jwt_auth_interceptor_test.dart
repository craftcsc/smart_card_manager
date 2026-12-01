import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_card_manager/core/error/app_failure.dart';
import 'package:smart_card_manager/core/network/dio_client.dart';
import 'package:smart_card_manager/core/security/secure_token_storage.dart';

final class _InMemoryTokenStorage implements SecureTokenStorage {
  String? accessToken;
  String? refreshToken;

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
  }

  @override
  Future<String?> getAccessToken() async => accessToken;

  @override
  Future<String?> getRefreshToken() async => refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }
}

void main() {
  group('JwtAuthInterceptor & error mapping', () {
    test('injects Bearer token on protected routes but skips /auth/login',
        () async {
      final storage = _InMemoryTokenStorage()
        ..accessToken = 'jwt_access_abc';
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000/api/v1'));
      final interceptor = JwtAuthInterceptor(dio: dio, tokenStorage: storage);

      final protectedOpts = RequestOptions(path: '/cards');
      final protectedHandler = _CaptureRequestHandler();
      await interceptor.onRequest(protectedOpts, protectedHandler);
      expect(
        protectedOpts.headers['Authorization'],
        'Bearer jwt_access_abc',
      );

      final loginOpts = RequestOptions(path: '/auth/login');
      final loginHandler = _CaptureRequestHandler();
      await interceptor.onRequest(loginOpts, loginHandler);
      expect(loginOpts.headers['Authorization'], isNull);
    });

    test('triggers onSessionExpired and wipes tokens when 401 has no refresh token',
        () async {
      final storage = _InMemoryTokenStorage()
        ..accessToken = 'expired_access'
        ..refreshToken = null;
      var sessionExpiredCount = 0;

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000/api/v1'));
      final interceptor = JwtAuthInterceptor(
        dio: dio,
        tokenStorage: storage,
        onSessionExpired: () => sessionExpiredCount++,
      );

      final requestOptions = RequestOptions(path: '/cards');
      final err = DioException(
        requestOptions: requestOptions,
        response: Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: 401,
        ),
        type: DioExceptionType.badResponse,
      );

      final errorHandler = _CaptureErrorHandler();
      await interceptor.onError(err, errorHandler);

      expect(sessionExpiredCount, 1);
      expect(await storage.getAccessToken(), isNull);
      expect(errorHandler.nextCalled, isTrue);
    });

    test('maps HTTP 422 banking rule errors into BusinessRuleFailure', () {
      final req = RequestOptions(path: '/cards/card_1/authorize');
      final dioErr = DioException(
        requestOptions: req,
        response: Response<dynamic>(
          requestOptions: req,
          statusCode: 422,
          data: {
            'reasonCode': 'CARD_FROZEN',
            'message': 'Tarjeta congelada temporalmente.',
          },
        ),
        type: DioExceptionType.badResponse,
      );

      final failure = mapDioExceptionToFailure(dioErr);
      expect(failure, isA<BusinessRuleFailure>());
      expect(failure.code, 'CARD_FROZEN');
    });
  });
}

final class _CaptureRequestHandler extends RequestInterceptorHandler {
  @override
  void next(RequestOptions requestOptions) {}
}

final class _CaptureErrorHandler extends ErrorInterceptorHandler {
  bool nextCalled = false;

  @override
  void next(DioException err) {
    nextCalled = true;
  }
}
