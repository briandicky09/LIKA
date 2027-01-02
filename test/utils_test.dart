import 'package:flutter_test/flutter_test.dart';
import 'package:lika_mobile/core/utils/validators.dart';

void main() {
  group('Validators.emailOrPhone edge cases', () {
    test('accepts formatted Indonesian phone numbers with 8-15 digits', () {
      expect(Validators.emailOrPhone('081234567890'), isNull);
      expect(Validators.emailOrPhone('+62 812-3456-7890'), isNull);
      expect(Validators.emailOrPhone('0812 3456 7890'), isNull);
    });

    test('rejects strings with too few/many digits or invalid symbols', () {
      expect(
        Validators.emailOrPhone('12345'),
        'Masukkan email atau nomor telepon yang valid',
      );
      expect(
        Validators.emailOrPhone('+62 812-3456-7890-1234'),
        'Masukkan email atau nomor telepon yang valid',
      );
      expect(
        Validators.emailOrPhone('0812+34567890'),
        'Masukkan email atau nomor telepon yang valid',
      );
      expect(
        Validators.emailOrPhone('--------'),
        'Masukkan email atau nomor telepon yang valid',
      );
    });

    test('trims surrounding whitespace on requiredField and email', () {
      expect(Validators.requiredField('   ', label: 'Nama'), 'Nama wajib diisi');
      expect(Validators.email('  user@lika.id  '), isNull);
    });
  });
}
