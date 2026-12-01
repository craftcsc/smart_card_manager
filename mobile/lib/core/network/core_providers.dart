import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../cache/local_cache_service.dart';
import '../security/biometric_service.dart';
import '../security/secure_token_storage.dart';
import 'dio_client.dart';

/// Overridden at app startup in `main.dart` with the initialized instance.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final localCacheServiceProvider = Provider<LocalCacheService>((ref) {
  return LocalCacheService(ref.watch(sharedPreferencesProvider));
});

final secureTokenStorageProvider = Provider<SecureTokenStorage>((ref) {
  return FlutterSecureTokenStorage();
});

final biometricServiceProvider = Provider<BiometricService>((ref) {
  return LocalAuthBiometricService();
});

/// Signal bumped when JWT refresh fails so AuthNotifier transitions cleanly
/// to unauthenticated without circular provider dependencies.
final sessionExpiredSignalProvider = StateProvider<int>((ref) => 0);

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(secureTokenStorageProvider);
  return buildAppDio(
    tokenStorage: storage,
    onSessionExpired: () {
      ref.read(sessionExpiredSignalProvider.notifier).state++;
    },
  );
});
