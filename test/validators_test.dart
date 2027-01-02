import 'package:flutter_test/flutter_test.dart';
import 'package:lika_mobile/core/utils/validators.dart';

void main() {
  group('Validators.requiredField', () {
    test('returns error for null, empty, or whitespace-only values', () {
      expect(Validators.requiredField(null), 'Kolom ini wajib diisi');
      expect(Validators.requiredField(''), 'Kolom ini wajib diisi');
      expect(Validators.requiredField('   '), 'Kolom ini wajib diisi');
      expect(
        Validators.requiredField('', label: 'Nama usaha'),
        'Nama usaha wajib diisi',
      );
    });

    test('returns null for non-empty text', () {
      expect(Validators.requiredField('Apel Batu'), isNull);
    });
  });

  group('Validators.emailOrPhone', () {
    test('returns required message when empty or whitespace', () {
      expect(
        Validators.emailOrPhone(null),
        'Email atau nomor telepon wajib diisi',
      );
      expect(
        Validators.emailOrPhone('   '),
        'Email atau nomor telepon wajib diisi',
      );
    });

    test('accepts valid email addresses and 8-15 digit phone numbers', () {
      expect(Validators.emailOrPhone('user@lika.id'), isNull);
      expect(Validators.emailOrPhone('081234567890'), isNull);
      expect(Validators.emailOrPhone('+62 812-3456-7890'), isNull);
      expect(Validators.emailOrPhone('12345678'), isNull);
    });

    test('rejects invalid email and out-of-range phone numbers', () {
      expect(
        Validators.emailOrPhone('invalid-input'),
        'Masukkan email atau nomor telepon yang valid',
      );
      expect(
        Validators.emailOrPhone('1234567'),
        'Masukkan email atau nomor telepon yang valid',
      );
      expect(
        Validators.emailOrPhone('1234567890123456'),
        'Masukkan email atau nomor telepon yang valid',
      );
    });
  });

  group('Validators.email', () {
    test('validates empty, malformed, and valid emails', () {
      expect(Validators.email(null), 'Email wajib diisi');
      expect(Validators.email('  '), 'Email wajib diisi');
      expect(Validators.email('bad@domain'), 'Format email tidak valid');
      expect(Validators.email('bad email@domain.com'), 'Format email tidak valid');
      expect(Validators.email('bad..dots@example.com'), 'Format email tidak valid');
      expect(Validators.email('.leading@example.com'), 'Format email tidak valid');
      expect(Validators.email('user@bad..example.com'), 'Format email tidak valid');
      expect(Validators.email('${'a' * 250}@example.com'), 'Format email tidak valid');
      expect(Validators.email(' owner@example.com '), isNull);
    });
  });

  group('Validators.password', () {
    test('enforces required and minimum 6 characters', () {
      expect(Validators.password(null), 'Kata sandi wajib diisi');
      expect(Validators.password(''), 'Kata sandi wajib diisi');
      expect(Validators.password('12345'), 'Kata sandi minimal 6 karakter');
      expect(Validators.password('123456'), isNull);
    });
  });

  group('Validators.positiveAmount', () {
    test('validates required, numeric, and minimum amount', () {
      expect(Validators.positiveAmount(null), 'Nominal wajib diisi');
      expect(Validators.positiveAmount('   '), 'Nominal wajib diisi');
      expect(Validators.positiveAmount('abc'), 'Minimal nominal Rp1');
      expect(Validators.positiveAmount('0'), 'Minimal nominal Rp1');
      expect(Validators.positiveAmount('5000', min: 10000), 'Minimal nominal Rp10000');
      expect(Validators.positiveAmount('10.000', min: 10000), isNull);
      expect(Validators.positiveAmount('25,000'), isNull);
    });
  });
}
