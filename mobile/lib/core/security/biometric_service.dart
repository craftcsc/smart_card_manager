import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

enum BiometricOutcome {
  authenticated,
  unavailable,
  cancelledOrFailed,
}

abstract interface class BiometricService {
  Future<bool> isBiometricAvailable();
  Future<BiometricOutcome> authenticate({required String localizedReason});
}

final class LocalAuthBiometricService implements BiometricService {
  LocalAuthBiometricService([LocalAuthentication? localAuth])
      : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  @override
  Future<bool> isBiometricAvailable() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      return canCheck && isSupported;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<BiometricOutcome> authenticate({
    required String localizedReason,
  }) async {
    final available = await isBiometricAvailable();
    if (!available) {
      return BiometricOutcome.unavailable;
    }

    try {
      final didAuth = await _localAuth.authenticate(
        localizedReason: localizedReason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
      return didAuth
          ? BiometricOutcome.authenticated
          : BiometricOutcome.cancelledOrFailed;
    } on PlatformException {
      return BiometricOutcome.unavailable;
    } catch (_) {
      return BiometricOutcome.cancelledOrFailed;
    }
  }
}
