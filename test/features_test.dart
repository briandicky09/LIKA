import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lika_mobile/core/storage/prefs_storage.dart';
import 'package:lika_mobile/core/utils/currency_formatter.dart';
import 'package:lika_mobile/core/utils/validators.dart';
import 'package:lika_mobile/features/agro_ai/presentation/providers/agro_ai_provider.dart';
import 'package:lika_mobile/features/agro_tourism/presentation/providers/agro_tourism_provider.dart';
import 'package:lika_mobile/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:lika_mobile/features/donation/presentation/providers/donation_provider.dart';
import 'package:lika_mobile/features/games/presentation/providers/games_provider.dart';
import 'package:lika_mobile/features/market/presentation/providers/market_provider.dart';
import 'package:lika_mobile/features/orders/presentation/providers/orders_provider.dart';

void main() {
  group('CurrencyFormatter & Validators', () {
    test('formats Rupiah and IDR with Indonesian thousand separators', () {
      expect(CurrencyFormatter.formatRp(25000), 'Rp 25.000');
      expect(CurrencyFormatter.formatRpCompact(10000), 'Rp10.000');
      expect(CurrencyFormatter.formatIdr(30000), 'IDR 30.000');
    });

    test('validates email, phone, and password rules', () {
      expect(Validators.email('invalid'), isNotNull);
      expect(Validators.email('budi@lika.id'), isNull);
      expect(Validators.emailOrPhone('08123456789'), isNull);
      expect(Validators.emailOrPhone('--------'), isNotNull);
      expect(Validators.emailOrPhone('+62 812 3456 7890'), isNull);
      expect(Validators.emailOrPhone('123--456'), isNotNull);
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('secret123'), isNull);
    });
  });

  group('Riverpod Offline Providers & Persistence', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test('AuthSessionNotifier registers, verifies OTP, resets password, and logs out',
        () async {
      final c1 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c1.dispose);

      final reg = await c1.read(authSessionProvider.notifier).register(
            name: 'Budi Agro',
            email: 'budi@lika.id',
            phone: '08123456789',
            password: 'password1',
          );
      expect(reg.success, isTrue);
      expect(c1.read(authSessionProvider).isAuthenticated, isTrue);

      // Duplicate registration blocked
      final dup = await c1.read(authSessionProvider.notifier).register(
            name: 'Budi 2',
            email: 'budi@lika.id',
            phone: '08123456789',
            password: 'password1',
          );
      expect(dup.success, isFalse);

      // Sign out and test wrong vs right password + OTP reset
      await c1.read(authSessionProvider.notifier).signOut();
      expect(c1.read(authSessionProvider).isAuthenticated, isFalse);

      final badLogin = await c1.read(authSessionProvider.notifier).signIn(
            identifier: 'budi@lika.id',
            password: 'wrong',
          );
      expect(badLogin.success, isFalse);

      c1.read(authSessionProvider.notifier).setPendingResetEmail('budi@lika.id');
      expect(c1.read(authSessionProvider.notifier).verifyOtp('0000'), isFalse);
      expect(
        c1.read(authSessionProvider.notifier).verifyOtp(
              AuthSessionNotifier.demoOtpCode,
            ),
        isTrue,
      );
      await c1.read(authSessionProvider.notifier).resetPassword('newpass123');

      final okLogin = await c1.read(authSessionProvider.notifier).signIn(
            identifier: 'budi@lika.id',
            password: 'newpass123',
          );
      expect(okLogin.success, isTrue);
    });

    test('MarketNotifier persists cart across restarts and calculates totals',
        () async {
      final c1 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      final apel = c1.read(marketProvider).products.first;
      await c1.read(marketProvider.notifier).addToCart(apel, quantity: 2);
      expect(c1.read(marketProvider).totalItems, 2);
      expect(c1.read(marketProvider).totalPrice, apel.price * 2);
      c1.dispose();

      // Re-instantiate container with same SharedPreferences
      final c2 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c2.dispose);
      expect(c2.read(marketProvider).totalItems, 2);
      expect(c2.read(marketProvider).totalPrice, apel.price * 2);

      await c2.read(marketProvider.notifier).clearCart();
      expect(c2.read(marketProvider).totalItems, 0);
    });

    test('AgroTourismNotifier persists favorites and prevents duplicate promo claims',
        () async {
      final c1 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c1.dispose);

      await c1.read(agroTourismProvider.notifier).toggleFavorite('kebun-cak-ka');
      expect(
        c1.read(agroTourismProvider).favoriteIds.contains('kebun-cak-ka'),
        isTrue,
      );

      final firstClaim =
          await c1.read(agroTourismProvider.notifier).claimPromo('p1');
      final secondClaim =
          await c1.read(agroTourismProvider.notifier).claimPromo('p1');
      expect(firstClaim, isTrue);
      expect(secondClaim, isFalse);
    });

    test('DonationNotifier validates minimum amount, updates total & persists history',
        () async {
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final invalid = await container.read(donationProvider.notifier).donate(1000);
      expect(invalid, isFalse);

      final before = container.read(donationProvider).raisedAmount;
      final ok = await container.read(donationProvider.notifier).donate(550000);
      final after = container.read(donationProvider);

      expect(ok, isTrue);
      expect(after.raisedAmount, before + 550000);
      expect(after.percentCollected, greaterThanOrEqualTo(65));
      expect(after.history, isNotEmpty);
    });

    test('GamesNotifier catches Apelmon, validates XP for vouchers, and prevents duplicates',
        () async {
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final before = container.read(gamesProvider);
      await container
          .read(gamesProvider.notifier)
          .catchApelmon(name: 'Apelmon Emas', xpGain: 50);
      final afterCatch = container.read(gamesProvider);
      expect(afterCatch.xp, before.xp + 50);
      expect(afterCatch.collectedCount, before.collectedCount + 1);

      final redeem1 =
          await container.read(gamesProvider.notifier).redeemReward('ap-1');
      expect(redeem1.success, isTrue);

      final redeemDup =
          await container.read(gamesProvider.notifier).redeemReward('ap-1');
      expect(redeemDup.success, isFalse);

      await container.read(gamesProvider.notifier).resetGameProgress();
      expect(container.read(gamesProvider).xp, 450);
    });

    test('OrdersNotifier persists orders and prevents duplicate confirmation',
        () async {
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final firstResi = container.read(ordersProvider).first.resiCode;
      final firstConfirm = await container
          .read(ordersProvider.notifier)
          .confirmReceipt(firstResi);
      final secondConfirm = await container
          .read(ordersProvider.notifier)
          .confirmReceipt(firstResi);

      expect(firstConfirm, isTrue);
      expect(secondConfirm, isFalse);

      final updated = container
          .read(ordersProvider)
          .firstWhere((o) => o.resiCode == firstResi);
      expect(updated.status, OrderStatus.completed);
    });

    test('AgroAiNotifier returns offline responses for all topics and clears history',
        () async {
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(agroAiProvider.notifier);
      await notifier.sendPrompt('Rekomendasi kebun di Batu', simulateDelay: false);
      await notifier.sendPrompt('Varietas apel Manalagi', simulateDelay: false);
      await notifier.sendPrompt('Promo hari ini', simulateDelay: false);

      final messages = container.read(agroAiProvider).messages;
      expect(messages.length, 7);
      expect(
        messages.any((m) => !m.isUser && m.text.contains('Kebun Apel Cak Ka')),
        isTrue,
      );
      expect(
        messages.any((m) => !m.isUser && m.text.contains('PANEN50')),
        isTrue,
      );

      await notifier.clearConversation();
      expect(container.read(agroAiProvider).messages.length, 1);
    });
  });
}
