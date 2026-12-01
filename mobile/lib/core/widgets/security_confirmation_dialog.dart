import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../network/core_providers.dart';
import '../security/biometric_service.dart';

/// Runs biometric verification first; if device/simulator has no enrolled
/// biometrics, gracefully falls back to a 4-digit security PIN validated
/// against the Node.js backend (`POST /auth/verify-pin`).
Future<bool> confirmSensitiveAction({
  required BuildContext context,
  required WidgetRef ref,
  required Future<bool> Function(String pin) verifyPin,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final biometricService = ref.read(biometricServiceProvider);

  final outcome = await biometricService.authenticate(
    localizedReason: l10n.biometricReason,
  );

  if (outcome == BiometricOutcome.authenticated) {
    return true;
  }

  if (outcome == BiometricOutcome.cancelledOrFailed) {
    return false;
  }

  // Biometric hardware unavailable (e.g., simulator/desktop): ask for PIN
  if (!context.mounted) return false;
  return _showPinDialog(context: context, verifyPin: verifyPin);
}

Future<bool> _showPinDialog({
  required BuildContext context,
  required Future<bool> Function(String pin) verifyPin,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final controller = TextEditingController();
  String? errorText;
  var submitting = false;

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.fingerprint_rounded),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.pinFallbackTitle)),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.pinFallbackSubtitle),
                const SizedBox(height: 14),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 4,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'PIN',
                    errorText: errorText,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: submitting
                    ? null
                    : () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: submitting
                    ? null
                    : () async {
                        final pin = controller.text.trim();
                        if (pin.length != 4) {
                          setState(() => errorText = 'PIN de 4 dígitos');
                          return;
                        }
                        setState(() {
                          submitting = true;
                          errorText = null;
                        });
                        final ok = await verifyPin(pin);
                        if (!dialogContext.mounted) return;
                        if (ok) {
                          Navigator.of(dialogContext).pop(true);
                        } else {
                          setState(() {
                            submitting = false;
                            errorText = 'PIN incorrecto';
                          });
                        }
                      },
                child: submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.confirm),
              ),
            ],
          );
        },
      );
    },
  );

  controller.dispose();
  return result ?? false;
}
