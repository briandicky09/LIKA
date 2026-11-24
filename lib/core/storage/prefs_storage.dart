import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Must be overridden in [ProviderScope] at app startup.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

/// Keys used for local persistence across LIKA sessions.
abstract final class StorageKeys {
  static const String onboardingDone = 'lika_onboarding_done';
  static const String loggedInUserEmail = 'lika_user_email';
  static const String loggedInUserName = 'lika_user_name';
  static const String loggedInUserPhone = 'lika_user_phone';
  static const String keepSignedIn = 'lika_keep_signed_in';
  static const String favoriteIds = 'lika_favorite_ids';
  static const String donationRaised = 'lika_donation_raised';
  static const String gameXp = 'lika_game_xp';
  static const String gameLevel = 'lika_game_level';
  static const String gameCollected = 'lika_game_collected';
}
