import 'package:flutter_test/flutter_test.dart';
import 'package:smart_card_manager/core/security/pan_masker.dart';

void main() {
  group('PanMasker', () {
    test('masks full 16-digit PAN leaving only last 4 digits', () {
      expect(
        PanMasker.maskFull('4532891234564821'),
        '•••• •••• •••• 4821',
      );
    });

    test('handles formatted PAN with spaces/dashes safely', () {
      expect(
        PanMasker.maskFull('4532-8912-3456-9104'),
        '•••• •••• •••• 9104',
      );
    });

    test('returns fully masked fallback for short/invalid PAN', () {
      expect(PanMasker.maskFull('12'), '•••• •••• •••• ••••');
    });

    test('formats PCI-safe partial reveal (BIN + last 4)', () {
      expect(
        PanMasker.formatPartialReveal(binFirst6: '453289', last4: '4821'),
        '4532 89•• •••• 4821',
      );
    });

    test('masks email preserving domain only', () {
      expect(PanMasker.maskEmail('cliente@bam.com.gt'), 'cl***@bam.com.gt');
    });
  });
}
