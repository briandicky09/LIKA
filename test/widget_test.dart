import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lika_mobile/app/app.dart';
import 'package:lika_mobile/core/storage/prefs_storage.dart';
import 'package:lika_mobile/features/agro_tourism/presentation/screens/agro_tourism_screen.dart';
import 'package:lika_mobile/features/agro_tourism/presentation/screens/package_detail_screen.dart';
import 'package:lika_mobile/features/authentication/presentation/screens/auth_screens.dart';
import 'package:lika_mobile/features/donation/presentation/screens/donation_screen.dart';
import 'package:lika_mobile/features/games/presentation/screens/games_screens.dart';
import 'package:lika_mobile/features/market/presentation/screens/market_screens.dart';
import 'package:lika_mobile/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:lika_mobile/features/orders/presentation/screens/orders_screens.dart';

Future<SharedPreferences> _bootAuthenticatedApp(
  WidgetTester tester,
  Size viewport,
) async {
  tester.view.physicalSize = viewport;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  SharedPreferences.setMockInitialValues({
    StorageKeys.onboardingDone: true,
    StorageKeys.loggedInUserEmail: 'sobat.agro@lika.id',
    StorageKeys.loggedInUserName: 'Sobat Agro',
  });
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const LikaApp(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1050));
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets(
    'Authenticated user navigates 5 tabs, detail flows, tracking timeline, Games, Donasi & Digro AI',
    (WidgetTester tester) async {
      await _bootAuthenticatedApp(tester, const Size(390, 844));

      expect(find.text('Halo, Sobat Agro'), findsOneWidget);
      expect(find.text('Agro Tourism'), findsOneWidget);
      expect(find.text('PESANAN AKTIF'), findsOneWidget);
      expect(find.text('LACAK'), findsOneWidget);

    // Tapping homepage quick-access tile opens AgroTourismScreen as a pushed page
    await tester.tap(find.text('Agro Tourism'));
    await tester.pumpAndSettle();
    expect(find.byType(AgroTourismScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Halo, Sobat Agro'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Momen Wisata'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Momen Wisata'), findsOneWidget);

      // Open Order Tracking and verify vertical mobile timeline
      await tester.scrollUntilVisible(
        find.text('LACAK'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('LACAK'));
      await tester.pumpAndSettle();
      expect(find.byType(OrderTrackingScreen), findsOneWidget);
      expect(find.text('Status Perjalanan'), findsOneWidget);
      expect(find.text('Pesanan Dibuat'), findsOneWidget);
      expect(find.text('Pesanan Diterima'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Switch to Jelajah tab & open PackageDetailScreen
      await tester.tap(find.text('Jelajah'));
      await tester.pumpAndSettle();
      expect(find.text('Jelajah Agrowisata'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Wisata Terpopuler'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(AgroTourismScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Wisata Terpopuler'), findsOneWidget);
      await tester.ensureVisible(find.text('Pesan Sekarang').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pesan Sekarang').first);
      await tester.pumpAndSettle();
      expect(find.byType(PackageDetailScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali').first);
      await tester.pumpAndSettle();

      // Switch to Pasar tab & open ProductDetailScreen + Cart
      await tester.tap(find.text('Pasar'));
      await tester.pumpAndSettle();
      expect(find.text('Pasar Rakyat'), findsOneWidget);
      await tester.tap(find.text('Apel Batu').first);
      await tester.pumpAndSettle();
      expect(find.byType(ProductDetailScreen), findsOneWidget);
      await tester.tap(find.text('+ Keranjang'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Kembali').first);
      await tester.pumpAndSettle();

      // Switch to Pesanan tab
      await tester.tap(find.text('Pesanan'));
      await tester.pumpAndSettle();
      expect(find.text('Pesanan Saya'), findsOneWidget);

      // Switch to Bisnis tab
      await tester.tap(find.text('Bisnis'));
      await tester.pumpAndSettle();
      expect(find.text('Umkm Dashboard'), findsOneWidget);
      expect(find.text('Pengaturan & Akun'), findsOneWidget);
    },
  );

  testWidgets(
    'Small phone viewport (320x568) renders Onboarding, Welcome, Login, Games, Donasi & AI without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const LikaApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1050));
      await tester.pumpAndSettle();

      // Onboarding renders cleanly at 320x568
      expect(find.byType(OnboardingScreen), findsOneWidget);
      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();

      // Welcome renders cleanly at 320x568
      expect(find.text('Daftar Akun Baru'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Masuk Cepat Mode Demo Offline'), findsOneWidget);

      // Register & Login screens render cleanly at 320x568
      await tester.ensureVisible(find.text('Daftar Akun Baru'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Daftar Akun Baru'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Sign In'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.ensureVisible(
        find.text('Masuk Cepat (Akun Demo Sobat Agro)'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Masuk Cepat (Akun Demo Sobat Agro)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Halo, Sobat'), findsOneWidget);

      // Navigate to Games -> Catch Apelmon at 320x568
      await tester.ensureVisible(find.text('Game'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Game'));
      await tester.pumpAndSettle();
      expect(find.byType(GamesHomeScreen), findsOneWidget);
      await tester.ensureVisible(find.text('TANGKAP APELMON'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('TANGKAP APELMON'));
      await tester.pumpAndSettle();
      expect(find.byType(CatchApelmonScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Navigate to Donasi at 320x568
      await tester.ensureVisible(find.text('Donasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Donasi'));
      await tester.pumpAndSettle();
      expect(find.byType(DonationScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Navigate to Agro AI at 320x568
      await tester.ensureVisible(find.text('Agro AI'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Agro AI'));
      await tester.pumpAndSettle();
      expect(find.text('Digro AI'), findsOneWidget);
    },
  );

  for (final size in const [Size(360, 800), Size(412, 915), Size(768, 1024)]) {
    testWidgets(
      'Responsive viewport ${size.width.toInt()}x${size.height.toInt()} renders main tabs without overflow',
      (WidgetTester tester) async {
        await _bootAuthenticatedApp(tester, size);
        expect(find.text('Halo, Sobat Agro'), findsOneWidget);

        await tester.tap(find.text('Jelajah'));
        await tester.pumpAndSettle();
        expect(find.byType(AgroTourismScreen), findsOneWidget);

        await tester.tap(find.text('Pasar'));
        await tester.pumpAndSettle();
        expect(find.byType(MarketScreen), findsOneWidget);

        await tester.tap(find.text('Pesanan'));
        await tester.pumpAndSettle();
        expect(find.byType(OrdersScreen), findsOneWidget);

        await tester.tap(find.text('Bisnis'));
        await tester.pumpAndSettle();
        expect(find.text('Umkm Dashboard'), findsOneWidget);
      },
    );
  }
}
