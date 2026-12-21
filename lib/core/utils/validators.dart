/// Form validators with Bahasa Indonesia messages matching LIKA UX.
abstract final class Validators {
  static String? requiredField(String? value, {String label = 'Kolom ini'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  static String? emailOrPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email atau nomor telepon wajib diisi';
    }
    final trimmed = value.trim();
    final hasPhoneChars = RegExp(r'^\+?[0-9\-\s]+$').hasMatch(trimmed);
    final digitsOnly = trimmed.replaceAll(RegExp(r'[\+\-\s]'), '');
    final isPhone =
        hasPhoneChars && digitsOnly.length >= 8 && digitsOnly.length <= 15;
    final isEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
    if (!isPhone && !isEmail) {
      return 'Masukkan email atau nomor telepon yang valid';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }
    return null;
  }
}
