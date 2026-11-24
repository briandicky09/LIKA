import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lika_mobile/core/storage/prefs_storage.dart';
import 'package:lika_mobile/core/utils/currency_formatter.dart';
import 'package:lika_mobile/features/donation/presentation/providers/donation_provider.dart';
import 'package:lika_mobile/features/games/presentation/providers/games_provider.dart';
import 'package:lika_mobile/features/market/presentation/providers/market_provider.dart';
import 'package:lika_mobile/features/orders/presentation/providers/orders_provider.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats Rupiah and IDR with Indonesian thousand separators', () {
      expect(CurrencyFormatter.formatRp(25000), 'Rp 25.000');
      expect(CurrencyFormatter.formatRpCompact(10000), 'Rp10.000');
      expect(CurrencyFormatter.formatIdr(30000), 'IDR 30.000');
    });
  });

  group('Riverpod Feature Providers', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    test('MarketNotifier adds items and computes cart totals', () {
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(marketProvider.notifier);
      final apel = container.read(marketProvider).products.first;

      notifier.addToCart(apel, quantity: 2);
      final state = container.read(marketProvider);

      expect(state.totalItems, 2);
      expect(state.totalPrice, apel.price * 2);

      notifier.clearCart();
      expect(container.read(marketProvider).totalItems, 0);
    });

    test('DonationNotifier increments raisedAmount and percent', () async {
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final before = container.read(donationProvider).raisedAmount;
      await container.read(donationProvider.notifier).donate(550000);
      final after = container.read(donationProvider);

      expect(after.raisedAmount, before + 550000);
      expect(after.percentCollected, greaterThanOrEqualTo(65));
    });

    test('GamesNotifier catchApelmon increases XP and collection', () async {
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final before = container.read(gamesProvider);
      await container
          .read(gamesProvider.notifier)
          .catchApelmon(name: 'Apelmon Emas', xpGain: 50);
      final after = container.read(gamesProvider);

      expect(after.xp, before.xp + 50);
      expect(after.collectedCount, before.collectedCount + 1);
    });

    test('OrdersNotifier confirms receipt of active order', () {
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final firstResi = container.read(ordersProvider).first.resiCode;
      container.read(ordersProvider.notifier).confirmReceipt(firstResi);

      final updated = container
          .read(ordersProvider)
          .firstWhere((o) => o.resiCode == firstResi);
      expect(updated.status, OrderStatus.completed);
    });
  });
}
