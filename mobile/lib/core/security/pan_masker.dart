/// Banking PAN masking utilities following PCI-DSS display guidelines.
final class PanMasker {
  const PanMasker._();

  /// Masks a card PAN displaying only the last 4 digits.
  /// Example: `4532891234564821` -> `•••• •••• •••• 4821`.
  static String maskFull(String rawPan) {
    final digits = rawPan.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) {
      return '•••• •••• •••• ••••';
    }
    final last4 = digits.substring(digits.length - 4);
    return '•••• •••• •••• $last4';
  }

  /// Displays PCI-safe partial PAN (BIN first 6 + masked middle 6 + last 4)
  /// after biometric confirmation.
  /// Example: BIN `453289` + last4 `4821` -> `4532 89•• •••• 4821`.
  static String formatPartialReveal({
    required String binFirst6,
    required String last4,
  }) {
    final cleanBin = binFirst6.replaceAll(RegExp(r'\D'), '');
    final cleanLast4 = last4.replaceAll(RegExp(r'\D'), '');
    if (cleanBin.length < 6 || cleanLast4.length < 4) {
      return maskFull(cleanLast4);
    }
    final g1 = cleanBin.substring(0, 4);
    final g2 = cleanBin.substring(4, 6);
    final g4 = cleanLast4.substring(cleanLast4.length - 4);
    return '$g1 $g2•• •••• $g4';
  }

  /// Masks an email address for safe UI/log display (`c***@bam.com.gt`).
  static String maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2 || parts.first.isEmpty) {
      return '***';
    }
    final first = parts.first;
    final visible = first.substring(0, first.length > 2 ? 2 : 1);
    return '$visible***@${parts.last}';
  }
}
