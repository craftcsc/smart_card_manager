import 'package:flutter/foundation.dart';

/// Centralized runtime configuration.
/// Override via `--dart-define=API_BASE_URL=https://your-api.onrender.com/api/v1`.
final class AppConfig {
  const AppConfig._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      // Android emulator loopback to host machine
      return 'http://10.0.2.2:3000/api/v1';
    }
    return 'http://localhost:3000/api/v1';
  }

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration transactionsCacheTtl = Duration(minutes: 5);
  static const Duration cardsCacheTtl = Duration(minutes: 3);
  static const Duration analyticsCacheTtl = Duration(minutes: 3);
  static const int defaultTransactionsPageSize = 10;
}
