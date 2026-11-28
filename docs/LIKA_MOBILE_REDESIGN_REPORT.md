# Laporan Final Redesign Mobile-First & Product Polish — LIKA Mobile

**Proyek:** LIKA Mobile (*Layanan Interaktif Kusuma Agro*)  
**Package:** `com.lika.mobile` • **Versi:** `1.0.0+1`  
**Framework:** Flutter `3.50.0` / Dart `3.14.0`  
**Tanggal Laporan:** 28 November 2026  

---

## 1. Ringkasan Eksekutif Redesign

LIKA Mobile telah menjalani evaluasi dan redesain layout menyeluruh dengan pendekatan **mobile-first** menggunakan `TEMPATIN MOBILE` sebagai referensi standar rekayasa (tanpa menyalin identitas visual, palet biru, maupun fitur bisnisnya). Seluruh perbaikan berfokus pada kenyamanan penggunaan satu tangan, konsistensi antarlayar, penghapusan aset mati/beresolusi rendah, penggantian ikon launcher default Flutter dengan identitas brand LIKA khusus (vektor SVG + Android Adaptive Icon + Android 12 Native Splash + iOS AppIcon), serta verifikasi otomatis di lima ukuran viewport (`320dp` hingga tablet `768dp`) dan kompilasi `app-release.apk`.

---

## 2. Hasil Audit & Perbandingan Referensi (`TEMPATIN MOBILE`)

Dokumen audit terperinci disusun sebelum modifikasi kode UI di [LIKA_MOBILE_REDESIGN_AUDIT.md](../docs/LIKA_MOBILE_REDESIGN_AUDIT.md). Temuan utama dibanding standar `TEMPATIN MOBILE`:

- **Navigasi Bawah:** `TEMPATIN MOBILE` memakai `CustomerShell` bertipe docked bar dengan garis pemisah tipis tanpa tumpang tindih; LIKA sebelumnya memakai `extendBody: true` dengan kapsul melayang `68px` yang memaksa padding bawah manual `bottom: 108` di tiap tab.
- **Standarisasi Modal & Dialog:** `TEMPATIN MOBILE` memakai `AppBottomSheet` tunggal; LIKA sebelumnya menduplikasi `showModalBottomSheet` dan `AlertDialog` mentah di enam halaman berbeda.
- **Transisi Rute:** `TEMPATIN MOBILE` mengkonsolidasikan `CustomTransitionPage`; LIKA sebelumnya memakai builder standar tanpa transisi terpadu.
- **Branding & Native Resources:** `TEMPATIN MOBILE` memiliki Adaptive Icon (`mipmap-anydpi-v26`), Android 12 splash (`values-v31/styles.xml`), dan aset launcher lengkap; LIKA sebelumnya masih memakai ikon default biru Flutter `"F"`.

---

## 3. Daftar Halaman yang Diredesain Total & Disempurnakan

### Redesign Struktur Besar
1. **`MainShell`** (`lib/app/router/main_shell.dart`): Docked mobile navigation bar (`SafeArea`, border atas `1px`, active green pill, badge live keranjang & pesanan aktif, bebas overlap).
2. **`HomeScreen`** (`lib/features/home/presentation/screens/home_screen.dart`): `AppBar` terpadu dengan `LikaLogo.horizontal`, profil `AppBottomSheet`, search lokal lintas modul, banner `16:8.2`, grid responsif `LayoutBuilder` (3 kolom ponsel / 6 kolom tablet), Pesanan Aktif, **Rekomendasi Kebun**, shortcut **Digro AI**, dan **Momen Wisata**.
3. **`AgroTourismScreen`** (`lib/features/agro_tourism/presentation/screens/agro_tourism_screen.dart`): `AppBar` dengan aksi Peta & Promo, filter kategori, kartu destinasi `16:9` responsif (1 kolom ponsel / 2 kolom tablet), dan Tips Digro.
4. **`PackageDetailScreen`** (`lib/features/agro_tourism/presentation/screens/package_detail_screen.dart`): `CustomScrollView` + `SliverAppBar` collapsible hero carousel, pill tab (`Tentang Paket`, `Fasilitas`, `Ulasan`, `Diskusi`), `AppBottomSheet` ulasan & tanya pengelola, dan sticky bar bawah.
5. **`MarketScreen` & `ProductDetailScreen`** (`lib/features/market/presentation/screens/market_screens.dart`): Kartu komoditas dilengkapi tombol tambah cepat (`+`), serta penghapusan hack `Matrix4.translationValues(0, -24, 0)` pada `ProductDetailScreen` menjadi `CustomScrollView` + `SliverAppBar` + bottom checkout bar aman viewport sempit.
6. **`OrdersScreen` & `OrderTrackingScreen`** (`lib/features/orders/presentation/screens/orders_screens.dart`): Penghapusan pembagian kaku `flex: 5 / flex: 6` & timeline horizontal sempit pada `OrderTrackingScreen`, diganti scrollable layout dengan peta proporsional (`220dp` ponsel / `280dp` tablet), salin resi, dan **timeline vertikal mobile**.
7. **`UmkmDashboardScreen`** (`lib/features/umkm/presentation/screens/umkm_dashboard_screen.dart`): Penghapusan KPI grid `2.15` ala desktop & kotak aksi `150px`, diganti kartu profil mitra, strip statistik scrollable horizontal, dua CTA seimbang, kartu pesanan aktif, dan daftar Pengaturan & Akun terstruktur.
8. **`GamesHomeScreen` & `CatchApelmonScreen`** (`lib/features/games/presentation/screens/games_screens.dart`): Seluruh layar dibuat scrollable (`ListView` / `SingleChildScrollView` + `ConstrainedBox`), mengganti gambar maskot kecil yang sebelumnya direnggangkan `200x200` dengan visual resolusi tinggi (`mascot_lika.png`) dan logo LIKA.
9. **`DonationScreen`** (`lib/features/donation/presentation/screens/donation_screen.dart`): Penggantian `GridView.count(childAspectRatio: 2.9)` dengan `Wrap` chip nominal adaptif (`Rp10.000`–`Rp250.000`), `AppBottomSheet` metode bayar, dan `AppDialog` konfirmasi.
10. **`AgroAiScreen`** (`lib/features/agro_ai/presentation/screens/agro_ai_screen.dart`): Kartu pengantar Digro, gelembung chat directional dengan radius adaptif, prompt chip horizontal, dan composer sticky aman keyboard.

### Penyempurnaan Konsistensi & Responsivitas
- `SplashScreen`, `OnboardingScreen`, `WelcomeScreen`, `LoginScreen`, `RegisterScreen`, `RegisterSuccessScreen`, `ForgotPasswordScreen`, `VerifyEmailScreen`, `CreatePasswordScreen`, `AgroMapScreen`, `PromoPackagesScreen`, `PaymentMethodScreen`, `BookingSuccessScreen`, `MarketCartScreen`, `MarketSuccessScreen`, `GameArenaScreen`, `GameBasketScreen`.

---

## 4. Perbaikan Layout Mobile-First & Responsivitas

- **Breakpoint & Max Content Width:** `AppBreakpoints` (`compactPhone: 360`, `mediumPhone: 412`, `tablet: 600`, `maxContentWidth: 680`) via widget `ResponsiveContent` (`lib/core/widgets/responsive_layout.dart`).
- **Pencegahan Overflow:** Pada `WelcomeScreen` (`320x568`), `logoSize` dan jarak vertikal beradaptasi ketika tinggi layar `< 640dp` agar tombol `Daftar Akun Baru` dan `Sign In` tetap mudah dijangkau. Seluruh baris ringkasan harga (`Total Harga`, `Subtotal`, `Diskon Voucher`, `Total Pembayaran`) memakai `Expanded` + `TextOverflow.ellipsis` agar tidak meluap saat `textScaler` atau font test lebar aktif.
- **SafeArea & Keyboard:** Seluruh formulir memakai `SingleChildScrollView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag)`, `AppBottomSheet` menerapkan `MediaQuery.viewInsetsOf(ctx).bottom`, dan action bar bawah selalu berada dalam `SafeArea(top: false)`.

---

## 5. Design System & Komponen Reusable Baru

- **Tokens (`lib/app/theme/`):**
  - `app_spacing.dart`: Penambahan `AppBreakpoints` dan `AppRadii.sheetRadius`.
  - `app_motion.dart`: `AppMotion` (`fast`, `normal`, `page`, `entrance`, `reduceMotion`, `durationOrZero`) dan `LikaFadeSlideIn`.
  - `app_theme.dart`: Penambahan konfigurasi `bottomSheetTheme`, `dialogTheme`, `chipTheme`, dan `dividerTheme`.
- **Widgets (`lib/core/widgets/`):**
  - `lika_logo.dart` (`LikaLogo`, `LikaBrandPattern`)
  - `app_bottom_sheet.dart` (`AppBottomSheet.show`)
  - `app_dialog.dart` (`AppDialog.confirm`, `AppDialog.info`)
  - `app_error_state.dart` (`AppErrorState`)
  - `skeletons.dart` (`SkeletonBox`, `LikaCardSkeleton`)
  - `lika_image.dart` (`LikaAssetImage` dengan placeholder fallback)
  - `responsive_layout.dart` (`ResponsiveContent`)

---

## 6. Identitas Brand LIKA (SVG, Android Launcher/Adaptive, Android 12 Splash, iOS AppIcon)

- **Vektor Brand SVG (`assets/branding/`):**
  - `lika_logo_symbol.svg` — monogram apel Batu + daun agro + matahari senja pada tile hijau `#1B5E20`–`#2E7D32`.
  - `lika_logo_horizontal.svg` — logo horizontal untuk `AppBar` & header.
  - `lika_logo_master.svg` — logo vertikal dengan wordmark dan subjudul *Layanan Interaktif Kusuma Agro*.
  - `lika_logo_splash.svg` — varian khusus layar pembuka.
- **Native Launcher & Splash (`tool/generate_brand_icons.py`):**
  - **Android Legacy Launcher:** `mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png` (`48px` s.d. `192px`).
  - **Android Adaptive Icon:** `mipmap-anydpi-v26/ic_launcher.xml`, `values/colors.xml` (`#1B5E20`), `drawable-{mdpi..xxxhdpi}/ic_launcher_foreground.png` (`108px` s.d. `432px`).
  - **Android Splash (Pre-API 31 & Android 12+):** `drawable/launch_background.xml`, `drawable-v21/launch_background.xml`, `drawable/splash_mark.png`, `drawable-{mdpi..xxxhdpi}/android12splash.png`, `values-v31/styles.xml`, dan `values-night-v31/styles.xml`.
  - **iOS AppIcon:** Seluruh 15 berkas ikon di `ios/Runner/Assets.xcassets/AppIcon.appiconset/` dalam format RGB opaque (tanpa alpha channel), terverifikasi hingga `Icon-App-1024x1024@1x.png` (`1024x1024 RGB`).
  - **`assets/images/logo_lika.png`:** Diperbarui dengan render `512x512` logo LIKA baru.

---

## 7. Animasi, Transisi & Reduce Motion

- Seluruh transisi halaman di `lib/app/router/app_router.dart` memakai `_buildPage` dengan `CustomTransitionPage` (fade + subtle slide `260ms`) yang otomatis menjadi `NoTransitionPage` ketika `AppMotion.reduceMotion(context)` bernilai `true`.
- Seluruh micro-interaction (`AnimatedContainer`, `AnimatedScale`, `AnimatedSwitcher`, `TweenAnimationBuilder`) bersifat **finite** tanpa loop tak terbatas sehingga hemat baterai dan menjaga determinisme pengujian UI (`pumpAndSettle`).

---

## 8. Audit & Pembersihan Aset Gambar

Aset tak terpakai dan aset dekoratif berlebih dihapus dari `assets/images/` dan `lib/core/constants/app_assets.dart`:
- `apelmon.png` (`849 B`, `0` referensi) — dihapus.
- `apelmon_hero.png` (`1.5 KB`, tidak dipakai di UI) — dihapus.
- `digro_tips.png` (`2.7 KB`, duplikat `agro_ai_avatar.png`) — dihapus.
- `apple_watermark.png` (`1.15 MB`) — dihapus dan digantikan oleh `LikaBrandPattern` (`CustomPainter` vektor murni).

Total pengurangan ukuran aset mentah mencapai **~1,16 MB** tanpa mengurangi kualitas foto produk, destinasi, momen, dan ilustrasi aktif.

---

## 9. Arsitektur Navigasi & Docked `MainShell`

- `StatefulShellRoute.indexedStack` mempertahankan state 5 tab (`Beranda`, `Jelajah`, `Pasar`, `Pesanan`, `Bisnis`).
- `MainShell` kini menggunakan docked bottom navigation bar dengan `SafeArea(top: false)`, indikator pill hijau aktif, serta lencana jumlah item keranjang (`Pasar`) dan jumlah pesanan aktif (`Pesanan`).

---

## 10. Preservasi Fitur Offline-First & 7 Provider Riverpod

Seluruh kontrak state dan persistensi `SharedPreferences` dipertahankan 100%:
- `authSessionProvider`, `agroTourismProvider`, `marketProvider`, `ordersProvider`, `gamesProvider`, `donationProvider`, `agroAiProvider`.
- Tipografi `Plus Jakarta Sans` & `Poppins` tetap dibundel lokal di `assets/fonts/` dengan `GoogleFonts.config.allowRuntimeFetching = false`.
- `OfflineAwareMap` tetap default ke mode tampilan peta offline tanpa loading tile tak berujung.

---

## 11. Hasil Pengujian Otomatis

Seluruh verifikasi dijalankan ulang setelah edit terakhir:

| Pemeriksaan | Perintah | Hasil Observasi |
|---|---|---|
| **Static Analysis** | `flutter analyze` | `No issues found!` (`4.8s` / `5.2s`, 0 error, 0 warning) |
| **Unit, Provider & Responsive Widget Tests** | `flutter test` | `14 / 14` passed (`All tests passed!` dalam `12s`) |
| **Viewport Sweep (Zero Overflow)** | `test/widget_test.dart` | Lolos penuh pada `320x568`, `360x800`, `390x844`, `412x915`, dan `768x1024` |
| **Persisted Provider Tests** | `test/features_test.dart` | 9 skenario persistensi `SharedPreferences`, validasi & flow offline lulus |

---

## 12. Status Build Release APK & Uji Perangkat Fisik

- **`flutter build apk --release`:** Berhasil dalam `373.0s` menghasilkan `build/app/outputs/flutter-apk/app-release.apk` dengan ukuran **68.3 MB** (`71.664.900` bytes). Tree-shaking font ikon berhasil (Lucide reduksi `98.4%`, MaterialIcons `99.5%`, CupertinoIcons `99.7%`).
- **Pengecekan `adb devices`:** Tidak ada perangkat Android fisik yang terhubung saat sesi verifikasi ini (`List of devices attached` kosong). Oleh karena itu, **instalasi dan smoke test langsung `app-release.apk` pada HP fisik TECNO LJ6 belum dapat dijalankan** pada sesi ini.

---

## 13. Rekomendasi Pengembangan Lanjutan

1. Sambungkan perangkat Android fisik (mis. TECNO LJ6) via USB Debugging dan jalankan `adb install -r build/app/outputs/flutter-apk/app-release.apk` untuk memverifikasi visual ikon launcher, Android 12 splash screen, dan performa render langsung di perangkat nyata.
2. Kompres foto-foto PNG besar yang tersisa (`review_photo_1.png` `2.36 MB`, `market_stroberi.png` `1.56 MB`) menjadi WebP/JPEG teroptimasi jika ingin menekan ukuran APK lebih jauh lagi.
3. Tambahkan Golden Test opsional untuk menangkap regresi piksel antarrilis pada mode `320dp` dan tablet.
