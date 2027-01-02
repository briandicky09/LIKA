import 'package:flutter_test/flutter_test.dart';
import 'package:lika_mobile/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formatRp formats positive, zero, and negative amounts', () {
      expect(CurrencyFormatter.formatRp(0), 'Rp 0');
      expect(CurrencyFormatter.formatRp(15000), 'Rp 15.000');
      expect(CurrencyFormatter.formatRp(1250000), 'Rp 1.250.000');
      expect(CurrencyFormatter.formatRp(-5000), 'Rp -5.000');
    });

    test('formatRpCompact omits space after Rp', () {
      expect(CurrencyFormatter.formatRpCompact(0), 'Rp0');
      expect(CurrencyFormatter.formatRpCompact(75000), 'Rp75.000');
    });

    test('formatIdr uses IDR prefix with Indonesian grouping', () {
      expect(CurrencyFormatter.formatIdr(0), 'IDR 0');
      expect(CurrencyFormatter.formatIdr(250000), 'IDR 250.000');
    });
  });
}
