import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/prefs_storage.dart';

class AuthUser {
  const AuthUser({
    required this.name,
    required this.email,
    required this.phone,
  });

  final String name;
  final String email;
  final String phone;
}

class AuthResult {
  const AuthResult({required this.success, this.message});

  final bool success;
  final String? message;
}

class AuthState {
  const AuthState({
    required this.onboardingDone,
    required this.isAuthenticated,
    this.user,
    this.pendingResetEmail,
    this.pendingOtpCode,
    this.otpVerified = false,
  });

  final bool onboardingDone;
  final bool isAuthenticated;
  final AuthUser? user;
  final String? pendingResetEmail;
  final String? pendingOtpCode;
  final bool otpVerified;

  AuthState copyWith({
    bool? onboardingDone,
    bool? isAuthenticated,
    AuthUser? user,
    String? pendingResetEmail,
    String? pendingOtpCode,
    bool? otpVerified,
    bool clearUser = false,
    bool clearReset = false,
  }) {
    return AuthState(
      onboardingDone: onboardingDone ?? this.onboardingDone,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: clearUser ? null : (user ?? this.user),
      pendingResetEmail:
          clearReset ? null : (pendingResetEmail ?? this.pendingResetEmail),
      pendingOtpCode:
          clearReset ? null : (pendingOtpCode ?? this.pendingOtpCode),
      otpVerified: clearReset ? false : (otpVerified ?? this.otpVerified),
    );
  }
}

class AuthSessionNotifier extends Notifier<AuthState> {
  static const String demoOtpCode = '2468';

  @override
  AuthState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final onboardingDone = prefs.getBool(StorageKeys.onboardingDone) ?? false;
    final keepSignedIn = prefs.getBool(StorageKeys.keepSignedIn) ?? true;
    final email = prefs.getString(StorageKeys.loggedInUserEmail);
    final name = prefs.getString(StorageKeys.loggedInUserName);
    final phone = prefs.getString(StorageKeys.loggedInUserPhone);

    if (keepSignedIn && email != null && email.isNotEmpty) {
      return AuthState(
        onboardingDone: onboardingDone,
        isAuthenticated: true,
        user: AuthUser(
          name: name ?? 'Sobat Agro',
          email: email,
          phone: phone ?? '081234567890',
        ),
      );
    }

    return AuthState(onboardingDone: onboardingDone, isAuthenticated: false);
  }

  List<Map<String, dynamic>> _loadRegisteredUsers() {
    final prefs = ref.read(sharedPreferencesProvider);
    final raw = prefs.getString(StorageKeys.registeredUsersJson);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveRegisteredUsers(List<Map<String, dynamic>> users) async {
    await ref
        .read(sharedPreferencesProvider)
        .setString(StorageKeys.registeredUsersJson, jsonEncode(users));
  }

  Future<void> completeOnboarding() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(StorageKeys.onboardingDone, true);
    state = state.copyWith(onboardingDone: true);
  }

  Future<AuthResult> signIn({
    required String identifier,
    String? password,
    bool keepSignedIn = true,
  }) async {
    final cleanId = identifier.trim();
    final users = _loadRegisteredUsers();
    final matched = users.where((u) {
      final email = (u['email'] as String? ?? '').toLowerCase();
      final phone = (u['phone'] as String? ?? '');
      return email == cleanId.toLowerCase() || phone == cleanId;
    }).toList();

    if (matched.isNotEmpty && password != null) {
      final savedPass = matched.first['password'] as String? ?? '';
      if (savedPass.isNotEmpty && savedPass != password) {
        return const AuthResult(
          success: false,
          message: 'Kata sandi tidak sesuai dengan akun lokal yang terdaftar.',
        );
      }
    }

    final prefs = ref.read(sharedPreferencesProvider);
    final String resolvedName;
    final String resolvedEmail;
    final String resolvedPhone;

    if (matched.isNotEmpty) {
      resolvedName = matched.first['name'] as String? ?? 'Sobat Agro';
      resolvedEmail = matched.first['email'] as String? ?? cleanId;
      resolvedPhone = matched.first['phone'] as String? ?? '081234567890';
    } else {
      final isEmail = cleanId.contains('@');
      final rawName = isEmail
          ? cleanId.split('@').first.replaceAll('.', ' ')
          : 'Sobat Agro';
      resolvedName = rawName.isEmpty
          ? 'Sobat Agro'
          : rawName[0].toUpperCase() + rawName.substring(1);
      resolvedEmail = cleanId;
      resolvedPhone = isEmail ? '081234567890' : cleanId;
    }

    await prefs.setBool(StorageKeys.onboardingDone, true);
    await prefs.setBool(StorageKeys.keepSignedIn, keepSignedIn);
    if (keepSignedIn) {
      await prefs.setString(StorageKeys.loggedInUserEmail, resolvedEmail);
      await prefs.setString(StorageKeys.loggedInUserName, resolvedName);
      await prefs.setString(StorageKeys.loggedInUserPhone, resolvedPhone);
    } else {
      await prefs.remove(StorageKeys.loggedInUserEmail);
      await prefs.remove(StorageKeys.loggedInUserName);
      await prefs.remove(StorageKeys.loggedInUserPhone);
    }

    state = state.copyWith(
      onboardingDone: true,
      isAuthenticated: true,
      user: AuthUser(
        name: resolvedName,
        email: resolvedEmail,
        phone: resolvedPhone,
      ),
    );
    return const AuthResult(success: true);
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String phone,
    String password = '',
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final users = _loadRegisteredUsers();
    final duplicate = users.any(
      (u) => (u['email'] as String? ?? '').toLowerCase() == cleanEmail,
    );
    if (duplicate) {
      return const AuthResult(
        success: false,
        message: 'Email ini sudah terdaftar di perangkat. Silakan masuk.',
      );
    }

    users.add({
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'password': password,
    });
    await _saveRegisteredUsers(users);

    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(StorageKeys.onboardingDone, true);
    await prefs.setBool(StorageKeys.keepSignedIn, true);
    await prefs.setString(StorageKeys.loggedInUserName, name.trim());
    await prefs.setString(StorageKeys.loggedInUserEmail, email.trim());
    await prefs.setString(StorageKeys.loggedInUserPhone, phone.trim());

    state = state.copyWith(
      onboardingDone: true,
      isAuthenticated: true,
      user: AuthUser(
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
      ),
    );
    return const AuthResult(success: true);
  }

  Future<void> updateDemoProfile({
    required String name,
    required String phone,
  }) async {
    final current = state.user;
    if (current == null) return;
    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    if (cleanName.isEmpty || cleanPhone.isEmpty) return;

    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(StorageKeys.loggedInUserName, cleanName);
    await prefs.setString(StorageKeys.loggedInUserPhone, cleanPhone);

    final users = _loadRegisteredUsers();
    for (var i = 0; i < users.length; i++) {
      if ((users[i]['email'] as String? ?? '').toLowerCase() ==
          current.email.toLowerCase()) {
        users[i] = {
          ...users[i],
          'name': cleanName,
          'phone': cleanPhone,
        };
      }
    }
    await _saveRegisteredUsers(users);

    state = state.copyWith(
      user: AuthUser(
        name: cleanName,
        email: current.email,
        phone: cleanPhone,
      ),
    );
  }

  void setPendingResetEmail(String email) {
    state = state.copyWith(
      pendingResetEmail: email.trim(),
      pendingOtpCode: demoOtpCode,
      otpVerified: false,
    );
  }

  bool verifyOtp(String code) {
    final expected = state.pendingOtpCode ?? demoOtpCode;
    final valid = code.trim() == expected;
    if (valid) {
      state = state.copyWith(otpVerified: true);
    }
    return valid;
  }

  Future<void> resetPassword(String newPassword) async {
    final email = state.pendingResetEmail;
    if (email != null && email.isNotEmpty) {
      final users = _loadRegisteredUsers();
      var found = false;
      for (var i = 0; i < users.length; i++) {
        if ((users[i]['email'] as String? ?? '').toLowerCase() ==
            email.toLowerCase()) {
          users[i] = {...users[i], 'password': newPassword};
          found = true;
        }
      }
      if (!found) {
        users.add({
          'name': email.split('@').first,
          'email': email,
          'phone': '081234567890',
          'password': newPassword,
        });
      }
      await _saveRegisteredUsers(users);
    }
    state = state.copyWith(clearReset: true);
  }

  Future<void> signOut() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(StorageKeys.loggedInUserEmail);
    await prefs.remove(StorageKeys.loggedInUserName);
    await prefs.remove(StorageKeys.loggedInUserPhone);
    state = state.copyWith(
      isAuthenticated: false,
      clearUser: true,
      clearReset: true,
    );
  }
}

final authSessionProvider = NotifierProvider<AuthSessionNotifier, AuthState>(
  AuthSessionNotifier.new,
);
