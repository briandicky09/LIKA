/// Form validators with Bahasa Indonesia messages matching LIKA UX.
abstract final class Validators {
  static String? requiredField(String? value, {String label = 'Kolom ini'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  static bool _isValidEmail(String trimmed) {
    if (trimmed.length > 254) return false;
    final parts = trimmed.split('@');
    if (parts.length != 2) return false;
    final local = parts[0];
    final domain = parts[1];
    if (local.isEmpty || local.length > 64 || domain.isEmpty) return false;
    if (local.startsWith('.') || local.endsWith('.') || local.contains('..')) {
      return false;
    }
    if (domain.startsWith('.') || domain.endsWith('.') || domain.contains('..')) {
      return false;
    }
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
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
    final isEmail = _isValidEmail(trimmed);
    if (!isPhone && !isEmail) {
      return 'Masukkan email atau nomor telepon yang valid';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi';
    }
    if (!_isValidEmail(value.trim())) {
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

  static String? positiveAmount(String? value, {int min = 1}) {
    if (value == null || value.trim().isEmpty) {
      return 'Nominal wajib diisi';
    }
    final digitsOnly = value.trim().replaceAll(RegExp(r'[.,\s]'), '');
    final parsed = int.tryParse(digitsOnly);
    if (parsed == null || parsed < min) {
      return 'Minimal nominal Rp$min';
    }
    return null;
  }
}
