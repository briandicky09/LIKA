import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lika_mobile/app/app.dart';
import 'package:lika_mobile/core/storage/prefs_storage.dart';
import 'package:lika_mobile/features/agro_tourism/presentation/screens/agro_tourism_screen.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets(
      'Authenticated user boots to Beranda and switches all 5 tabs cleanly at 393x852',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 852);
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

    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Sobat Agro'), findsOneWidget);
    expect(find.text('Agro Tourism'), findsOneWidget);
    expect(find.text('PESANAN AKTIF'), findsOneWidget);
    expect(find.text('LACAK'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Momen Wisata'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Momen Wisata'), findsOneWidget);

    // Switch to Jelajah tab
    await tester.tap(find.text('Jelajah'));
    await tester.pumpAndSettle();
    expect(find.text('Semua'), findsOneWidget);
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

    // Switch to Pasar tab
    await tester.tap(find.text('Pasar'));
    await tester.pumpAndSettle();
    expect(find.text('Pasar Rakyat'), findsOneWidget);

    // Switch to Pesanan tab
    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Pesanan Saya'), findsOneWidget);

    // Switch to Bisnis tab
    await tester.tap(find.text('Bisnis'));
    await tester.pumpAndSettle();
    expect(find.text('Umkm Dashboard'), findsOneWidget);
  });

  testWidgets('Small phone viewport (320x568) renders WelcomeScreen without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({StorageKeys.onboardingDone: true});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const LikaApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(find.text('Agrowisata Platform'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Masuk Cepat Mode Demo Offline'), findsOneWidget);
  });
}
