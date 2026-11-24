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

class AuthState {
  const AuthState({
    required this.onboardingDone,
    required this.isAuthenticated,
    this.user,
    this.pendingResetEmail,
  });

  final bool onboardingDone;
  final bool isAuthenticated;
  final AuthUser? user;
  final String? pendingResetEmail;

  AuthState copyWith({
    bool? onboardingDone,
    bool? isAuthenticated,
    AuthUser? user,
    String? pendingResetEmail,
    bool clearUser = false,
  }) {
    return AuthState(
      onboardingDone: onboardingDone ?? this.onboardingDone,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: clearUser ? null : (user ?? this.user),
      pendingResetEmail: pendingResetEmail ?? this.pendingResetEmail,
    );
  }
}

class AuthSessionNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final onboardingDone = prefs.getBool(StorageKeys.onboardingDone) ?? false;
    final email = prefs.getString(StorageKeys.loggedInUserEmail);
    final name = prefs.getString(StorageKeys.loggedInUserName);
    final phone = prefs.getString(StorageKeys.loggedInUserPhone);

    if (email != null && email.isNotEmpty) {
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

  Future<void> completeOnboarding() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(StorageKeys.onboardingDone, true);
    state = state.copyWith(onboardingDone: true);
  }

  Future<void> signIn({
    required String identifier,
    bool keepSignedIn = true,
  }) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final isEmail = identifier.contains('@');
    final displayName = isEmail
        ? identifier.split('@').first.replaceAll('.', ' ')
        : 'Sobat Agro';
    final normalizedName = displayName.isEmpty
        ? 'Sobat Agro'
        : displayName[0].toUpperCase() + displayName.substring(1);

    await prefs.setBool(StorageKeys.onboardingDone, true);
    await prefs.setBool(StorageKeys.keepSignedIn, keepSignedIn);
    await prefs.setString(StorageKeys.loggedInUserEmail, identifier);
    await prefs.setString(StorageKeys.loggedInUserName, normalizedName);
    await prefs.setString(StorageKeys.loggedInUserPhone, '081234567890');

    state = state.copyWith(
      onboardingDone: true,
      isAuthenticated: true,
      user: AuthUser(
        name: normalizedName,
        email: identifier,
        phone: '081234567890',
      ),
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
  }) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(StorageKeys.onboardingDone, true);
    await prefs.setString(StorageKeys.loggedInUserName, name);
    await prefs.setString(StorageKeys.loggedInUserEmail, email);
    await prefs.setString(StorageKeys.loggedInUserPhone, phone);

    state = state.copyWith(
      onboardingDone: true,
      isAuthenticated: true,
      user: AuthUser(name: name, email: email, phone: phone),
    );
  }

  void setPendingResetEmail(String email) {
    state = state.copyWith(pendingResetEmail: email);
  }

  Future<void> signOut() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(StorageKeys.loggedInUserEmail);
    await prefs.remove(StorageKeys.loggedInUserName);
    await prefs.remove(StorageKeys.loggedInUserPhone);
    state = state.copyWith(isAuthenticated: false, clearUser: true);
  }
}

final authSessionProvider = NotifierProvider<AuthSessionNotifier, AuthState>(
  AuthSessionNotifier.new,
);
