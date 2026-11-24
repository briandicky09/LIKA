import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Must be overridden in [ProviderScope] at app startup.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

/// Keys used for complete offline persistence across LIKA sessions.
abstract final class StorageKeys {
  // Auth & Profile
  static const String onboardingDone = 'lika_onboarding_done';
  static const String loggedInUserEmail = 'lika_user_email';
  static const String loggedInUserName = 'lika_user_name';
  static const String loggedInUserPhone = 'lika_user_phone';
  static const String keepSignedIn = 'lika_keep_signed_in';
  static const String registeredUsersJson = 'lika_registered_users_json';
  static const String deliveryAddress = 'lika_delivery_address';

  // Agro Tourism & Moments
  static const String favoriteIds = 'lika_favorite_ids';
  static const String claimedPromoIds = 'lika_claimed_promo_ids';
  static const String likedMomentIds = 'lika_liked_moment_ids';
  static const String customReviewsJson = 'lika_custom_reviews_json';
  static const String customDiscussionsJson = 'lika_custom_discussions_json';

  // Pasar Rakyat & Orders
  static const String cartJson = 'lika_cart_json';
  static const String ordersJson = 'lika_orders_json';

  // Games
  static const String gameXp = 'lika_game_xp';
  static const String gameLevel = 'lika_game_level';
  static const String gameCollected = 'lika_game_collected';
  static const String gameRewardsJson = 'lika_game_rewards_json';
  static const String gameRedeemedIds = 'lika_game_redeemed_ids';

  // Donation
  static const String donationRaised = 'lika_donation_raised';
  static const String donationHistoryJson = 'lika_donation_history_json';

  // Agro AI (Digro)
  static const String agroAiMessagesJson = 'lika_agro_ai_messages_json';
}
