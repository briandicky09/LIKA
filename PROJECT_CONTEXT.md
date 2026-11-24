# PROJECT CONTEXT: LIKA MOBILE

> **Dokumentasi Konteks Komprehensif Proyek Aplikasi Mobile Cross-Platform LIKA (Layanan Interaktif Kusuma Agro — Flutter & Dart — Android & iOS)**
>
> *Terakhir diperbarui: 24 November 2026 | Status Proyek: **Final Polish Selesai — 100% Offline-First, Bundled Fonts, OfflineAwareMap, CTA System Lengkap, 11/11 Tests Pass, & Debug APK Terverifikasi***

---

## 1. Ikhtisar Proyek & Visi Bisnis

**LIKA MOBILE** (*Layanan Interaktif Kusuma Agro*) adalah aplikasi mobile cross-platform (**Android & iOS**) berbasis **Flutter** untuk ekosistem agrowisata, pasar hasil bumi, gamifikasi petualangan kebun, donasi petani, dan pemberdayaan UMKM apel di **Desa Bumiaji, Kota Batu & Malang**.

Aplikasi ini dibangun dengan menyamakan standar rekayasa, arsitektur *feature-first*, manajemen state **Riverpod**, dan deklaratif routing **GoRouter** dari proyek referensi `TEMPATIN MOBILE`, namun seluruh halaman, branding, palet warna, aset visual, dan pengalaman pengguna mengacu langsung pada desain Figma **LIKA** (`fileKey: JORSAqCUH1gvt9oE7vpZS0`).

### Prinsip Utama Proyek
1. **Clean Feature-First & Decoupled State**: Seluruh UI membaca state melalui Riverpod `NotifierProvider` (`authSessionProvider`, `agroTourismProvider`, `marketProvider`, `ordersProvider`, `gamesProvider`, `donationProvider`, `agroAiProvider`) sehingga integrasi backend REST API di masa depan dapat dilakukan pada layer provider tanpa mengubah widget UI.
2. **Fidelity Desain Figma**: 26 aset PNG diunduh langsung dari Figma ke `assets/images/` (tanpa meninggalkan URL sementara Figma di dalam kode Dart) dengan palet warna, tipografi, dan komponen yang konsisten.
3. **Target Platform & Prioritas**: Android dan iOS, dengan konfigurasi build, pengujian, dan instalasi langsung pada **perangkat Android fisik** (teruji di **TECNO LJ6** via ADB).

---

## 2. Status Progres & Cakupan Implementasi

| Modul / Fase | Status | Ringkasan Hasil |
| :--- | :--- | :--- |
| **Foundation & Android/iOS** | **Selesai** | Proyek Flutter `3.50.0` + Dart `3.14.0`, `applicationId: com.lika.mobile`, `minSdk >= 23`, `android:label="LIKA"`, izin `INTERNET`, dan `material_ui`. |
| **Figma Asset Extraction** | **Selesai** | 26 file PNG resmi dari Figma diekstrak ke `assets/images/` dan didaftarkan di `AppAssets`. |
| **Design System & Core** | **Selesai** | `AppColors`, `AppSpacing`, `AppRadii`, `AppTypography` (font lokal **Plus Jakarta Sans** & **Poppins** di `assets/fonts/`), `AppTheme`, `OfflineAwareMap`, dan sistem CTA `LikaButton`/`LikaIconButton`/`LikaFab`/`LikaSocialAuthButton`. |
| **Onboarding & Autentikasi** | **Selesai** | `SplashScreen` (animasi masuk), `OnboardingScreen` (5 slide), `WelcomeScreen`, `LoginScreen` (+ validasi password lokal & Masuk Cepat Demo), `RegisterScreen`, `RegisterSuccessScreen`, dan simulasi offline `ForgotPassword` → `VerifyEmail` (`2468`) → `CreatePassword`. |
| **5-Tab Main Shell & Beranda** | **Selesai** | `MainShell` floating rounded bottom nav (`Beranda`, `Jelajah`, `Pasar`, `Pesanan`, `Bisnis`), header sapaan & keranjang, pencarian lokal lintas modul, promo carousel, 6 quick tiles, kartu `PESANAN AKTIF`, dan detail modal `Momen Wisata`. |
| **Agro Tourism (`Jelajah`)** | **Selesai** | Katalog & filter (`Semua`, `Petik Apel`, `Kebun Sayur`), `OfflineAwareMap` (`AgroMapScreen`), promo voucher persisten (`PromoPackagesScreen`), detail paket (`PackageDetailScreen`) + tulis ulasan & tanya pengelola, tanggal kunjungan & diskon voucher (`PaymentMethodScreen`). |
| **Pasar Rakyat (`Pasar`)** | **Selesai** | Pencarian & katalog komoditas, detail produk (`ProductDetailScreen`) dengan stepper `48dp` & aksi `+ Keranjang` / `Pesan Sekarang`, keranjang persisten (`MarketCartScreen`) dengan validasi alamat & dialog hapus item. |
| **Pesanan & Lacak Pengiriman** | **Selesai** | `OrdersScreen` dengan tab filter (`Semua`, `Aktif`, `Selesai`), `OrderTrackingScreen` memakai `OfflineAwareMap`, timeline status lokal, dan dialog konfirmasi anti-duplikasi. |
| **UMKM Kita (`Bisnis`)** | **Selesai** | `UmkmDashboardScreen` dengan ringkasan statistik 2×2 dari data pesanan lokal, ubah alamat pengiriman & profil demo, serta konfirmasi logout. |
| **Games, Donasi & Agro AI** | **Selesai** | `GamesHomeScreen`, `GameArenaScreen` (`OfflineAwareMap`), `CatchApelmonScreen`, `GameBasketScreen` (validasi biaya `xpCost` & reset progres), `DonationScreen` (validasi min. Rp 5.000 & riwayat simulasi), dan chat offline `AgroAiScreen` (*Digro*). |
| **QA, Build & GitHub** | **Selesai** | `flutter analyze` (`0 issues`), `flutter test` (`11/11 passed`), `app-debug.apk` ter-build; build awal terpasang di TECNO LJ6 (re-install build final menunggu koneksi USB device). |

---

## 3. Tech Stack & Dependensi (`pubspec.yaml`)

| Komponen | Teknologi / Paket | Versi Terpasang | Keterangan |
| :--- | :--- | :--- | :--- |
| **Framework & Bahasa** | Flutter & Dart | `3.50.0` (stable) / `^3.14.0` | SDK di `C:\src\flutter` |
| **Material Design System** | `material_ui` | `^1.1.0` | Komponen UI Material 3 standar Flutter `3.50.0` |
| **State Management** | `flutter_riverpod` | `^3.5.0` | `NotifierProvider` & `ProviderScope` |
| **Navigasi** | `go_router` | `^18.1.4` | Declarative routing + `StatefulShellRoute.indexedStack` |
| **Penyimpanan Lokal** | `shared_preferences` | `^2.5.6` | Persistensi sesi, onboarding, favorit, game XP, & donasi |
| **Tipografi & Ikon** | `google_fonts`, `lucide_icons_flutter`, `flutter_svg`, `cupertino_icons` | `^9.0.0`, `^4.0.3`, `^2.4.0`, `^1.0.8` | Plus Jakarta Sans & Poppins, ikon Lucide |
| **Formatting Lokal** | `intl` | `^0.20.3` | Format Rupiah (`Rp 25.000`, `IDR 30.000`) & locale `id_ID` |
| **Peta & Koordinat** | `flutter_map` + `latlong2` | `^8.3.2` / `^0.10.1` | Peta OpenStreetMap untuk kebun Batu, arena game, & rute pengiriman |
| **Testing & Lint** | `flutter_test`, `flutter_lints` | `^6.0.0` | Unit & widget tests + static analysis |

---

## 4. Environment Pengembangan & Workflow Perangkat Fisik

- **OS & IDE**: Windows 10/11 64-bit, **Antigravity IDE** + Android SDK (`platforms\android-36`, `platform-tools` / `adb.exe`).
- **Repository GitHub**: `https://github.com/briandicky09/LIKA` (branch `main`).
- **Konfigurasi Android Project** ([build.gradle.kts](android/app/build.gradle.kts) & [AndroidManifest.xml](android/app/src/main/AndroidManifest.xml)):
  - `applicationId`: `com.lika.mobile`
  - `minSdk`: `>= 23`
  - `android:label`: `LIKA`
  - Permission: `android.permission.INTERNET`
- **Perangkat Fisik Teruji**:
  - **TECNO LJ6** (`142965556A102985`, `android-arm64`, Android 16 / API 36) — berhasil diinstal & dijalankan langsung via `adb`.

---

## 5. Pemetaan Desain Figma → Layar Flutter

Sumber desain: `https://www.figma.com/design/JORSAqCUH1gvt9oE7vpZS0/Untitled?node-id=0-1` (`fileKey: JORSAqCUH1gvt9oE7vpZS0`).

| Frame Figma (Node ID) | Layar Flutter | Route Path | File Implementasi |
| :--- | :--- | :--- | :--- |
| `Splash Screen` (`4:2151`) | `SplashScreen` | `/splash` | `lib/features/onboarding/presentation/screens/splash_screen.dart` |
| `Splash 1`–`Splash 5` (`4:2163`–`4:2240`) | `OnboardingScreen` | `/onboarding` | `lib/features/onboarding/presentation/screens/onboarding_screen.dart` |
| `Splash Screen` (`4:361`) | `WelcomeScreen` | `/welcome` | `lib/features/onboarding/presentation/screens/welcome_screen.dart` |
| `LOGIN` (`4:378`) | `LoginScreen` | `/login` | `lib/features/authentication/presentation/screens/auth_screens.dart` |
| `Buat Akun Pengguna` (`4:429`) & `Successfully` (`4:2212`) | `RegisterScreen`, `RegisterSuccessScreen` | `/register`, `/register-success` | `lib/features/authentication/presentation/screens/auth_screens.dart` |
| `Forget Password` (`4:444`), `Verify Email` (`4:457`), `Create Password` (`4:473`) | `ForgotPasswordScreen`, `VerifyEmailScreen`, `CreatePasswordScreen` | `/forgot-password`, `/verify-email`, `/create-password` | `lib/features/authentication/presentation/screens/auth_screens.dart` |
| `Beranda` (`4:1201`) | `HomeScreen` | `/beranda` | `lib/features/home/presentation/screens/home_screen.dart` |
| `Page Agro Tourism` (`4:1402`) | `AgroTourismScreen` | `/jelajah` | `lib/features/agro_tourism/presentation/screens/agro_tourism_screen.dart` |
| `gmaps umkm apel` (`4:1569`) | `AgroMapScreen` | `/jelajah/map` | `lib/features/agro_tourism/presentation/screens/agro_tourism_screen.dart` |
| `Paket promo` (`4:1681`) | `PromoPackagesScreen` | `/jelajah/promo` | `lib/features/agro_tourism/presentation/screens/agro_tourism_screen.dart` |
| `Booking paket` (`4:1815`) | `PackageDetailScreen` | `/jelajah/detail/:id` | `lib/features/agro_tourism/presentation/screens/package_detail_screen.dart` |
| `Pilih Metode Pembayaran` (`4:2026`) & `Market 12` (`4:2921`) | `PaymentMethodScreen`, `BookingSuccessScreen` | `/jelajah/payment/:id`, `/jelajah/booking-success` | `lib/features/agro_tourism/presentation/screens/package_detail_screen.dart` |
| `Market 1` (`4:744`) | `MarketScreen` | `/pasar` | `lib/features/market/presentation/screens/market_screens.dart` |
| `Market 2` (`4:950`) | `ProductDetailScreen` | `/pasar/product/:id` | `lib/features/market/presentation/screens/market_screens.dart` |
| `Market 3`–`Market 14` | `MarketCartScreen`, `MarketSuccessScreen` | `/pasar/cart`, `/pasar/success` | `lib/features/market/presentation/screens/market_screens.dart` |
| `Lacak Pesanan` (`4:2462`) | `OrdersScreen`, `OrderTrackingScreen` | `/pesanan`, `/pesanan/lacak/:resi` | `lib/features/orders/presentation/screens/orders_screens.dart` |
| `UMKM Kita` (`4:2258`) | `UmkmDashboardScreen` | `/bisnis` | `lib/features/umkm/presentation/screens/umkm_dashboard_screen.dart` |
| `Games` (`4:2540`), `Maps Game Arena` (`4:2803`), `Games Tangkep` (`4:2862`), `Keranjang Games` (`4:2650`) | `GamesHomeScreen`, `GameArenaScreen`, `CatchApelmonScreen`, `GameBasketScreen` | `/games`, `/games/arena`, `/games/catch`, `/games/keranjang` | `lib/features/games/presentation/screens/games_screens.dart` |
| `Donasi` (`4:2354`) | `DonationScreen` | `/donasi` | `lib/features/donation/presentation/screens/donation_screen.dart` |
| `Agro AI` (tile Beranda & Tips Digro) | `AgroAiScreen` | `/agro-ai` | `lib/features/agro_ai/presentation/screens/agro_ai_screen.dart` |

---

## 6. Arsitektur State Management & Penyimpanan Lokal

Seluruh state reaktif dikelola oleh Riverpod `NotifierProvider`:

| Provider | Tanggung Jawab | Data Seed / Persistensi |
| :--- | :--- | :--- |
| `authSessionProvider` | Status onboarding, sesi login/register, akun aktif, email reset password | `SharedPreferences` (`lika_onboarding_done`, `lika_user_email`, `lika_user_name`, `lika_user_phone`, `lika_keep_signed_in`) |
| `agroTourismProvider` | Daftar kebun Batu/Malang (`Kebun Apel Cak Ka`, `Kebun Cak Bisma`, `Agrowisata Jeruk Madu`), filter kategori, pencarian, favorit, like `Momen Wisata`, & klaim voucher | `SharedPreferences` (`lika_favorite_ids`) |
| `marketProvider` | Daftar komoditas (`Apel Batu`, `Sayur Segar`, `Stroberi Batu`, `Jeruk Madu Malang`), tab (`Komoditas`, `Popular`, `Recommended`), keranjang belanja & kalkulasi total | In-memory cart + checkout langsung membuat order baru di `ordersProvider` |
| `ordersProvider` | Daftar pesanan aktif & selesai (`RESI: 0112345678901234`, `LIKA-TOUR-202611`) + aksi `confirmReceipt` | In-memory reactive list |
| `gamesProvider` | Level, XP, progres koleksi `24/50`, penangkapan Apelmon (`+50 XP`), dan penukaran hadiah voucher | `SharedPreferences` (`lika_game_level`, `lika_game_xp`, `lika_game_collected`) |
| `donationProvider` | Total terkumpul (`Rp 12.450.000` / target `Rp 20.000.000`), nominal pilihan/kustom, metode bayar, toggle tampilkan nama/anonim | `SharedPreferences` (`lika_donation_raised`) |
| `agroAiProvider` | Riwayat percakapan & respons kontekstual Digro (jam terbaik, rekomendasi kebun, tips pilih apel Manalagi, promo aktif) | In-memory chat session |

---

## 7. Sistem Desain LIKA

- **Palet Warna (`AppColors`)**:
  - Primary Dark Agro: `#1B5E20` (`primary`), `#144718` (`primaryDark`)
  - Primary Bright CTA: `#16A34A` (`primaryBright`), `#1A9F0C` → `#26E000` (`bannerGradient`)
  - Splash/Onboarding Gradient: `#31E30E` → `#82FF72` → `#0F8400`
  - Cream CTA Gradient: `#F6FFC4` → `#E3FFD5`
  - Canvas & Surface: `#F8FAF8` (`canvas`), `#FFFFFF` (`surface`), `#F1F5F1` (`surfaceMuted`)
  - Teks & Border: `#191C1B` (`inkPrimary`), `#5C6460` (`inkSecondary`), `#8A948E` (`inkMuted`), `rgba(0,0,0,0.08)` (`borderHairline`)
  - Semantic & Tile Tints: Tile Green `#E8F5E9`, Orange `#FFF3E0`, Mint `#D1FAE5`, Pink `#FCE7F3`, Sky `#BAE6FD`, Warning `#FEF3C7`/`#92400E`, Transit `#FEECE6`/`#B45309`, Danger `#FEE2E2`/`#B91C1C`
- **Tipografi (`AppTypography`)**: `GoogleFonts.plusJakartaSans` (`displaySm 26sp` hingga `caption 11sp`) untuk seluruh konten utama dan `GoogleFonts.poppins` untuk tombol CTA hero.
- **26 Aset Lokal (`assets/images/`)**: `logo_lika.png`, `apple_watermark.png`, `mascot_lika.png`, `promo_banner.png`, `agro_ai_avatar.png`, `momen_apel.png`, `momen_jeruk.png`, `momen_rice.png`, `avatar_ananda.png`, `avatar_petani.png`, `market_apel.png`, `market_sayur.png`, `market_stroberi.png`, `agro_map_preview.png`, `kebun_cakka.png`, `kebun_bisma.png`, `digro_tips.png`, `paket_apel_hero.png`, `review_photo_1.png`, `review_photo_2.png`, `game_orchard_bg.png`, `apelmon.png`, `apelmon_hero.png`, `game_maskot.png`, `game_profil.png`, `donasi_orchard.png`.

---

## 8. Struktur Direktori Proyek

```text
LIKA/
├── android/                        # Konfigurasi Android (com.lika.mobile, minSdk >= 23, label LIKA)
├── ios/                            # Konfigurasi iOS siap build di macOS/Xcode
├── assets/
│   └── images/                     # 26 aset PNG resmi dari Figma
├── lib/
│   ├── app/
│   │   ├── app.dart                # Root MaterialApp.router + AppTheme.light
│   │   ├── router/
│   │   │   ├── app_router.dart     # GoRouter + 5-tab StatefulShellRoute + sub-routes
│   │   │   ├── main_shell.dart     # Floating rounded bottom navigation bar
│   │   │   └── route_names.dart    # Konstanta RoutePaths
│   │   └── theme/
│   │       ├── app_colors.dart
│   │       ├── app_spacing.dart
│   │       ├── app_typography.dart
│   │       └── app_theme.dart
│   ├── core/
│   │   ├── constants/app_assets.dart
│   │   ├── storage/prefs_storage.dart
│   │   ├── utils/
│   │   │   ├── currency_formatter.dart
│   │   │   └── validators.dart
│   │   └── widgets/
│   │       ├── app_empty_state.dart
│   │       ├── lika_button.dart
│   │       ├── lika_card.dart
│   │       ├── lika_text_field.dart
│   │       └── status_badge.dart
│   ├── features/
│   │   ├── agro_ai/presentation/{providers,screens}/
│   │   ├── agro_tourism/presentation/{providers,screens}/
│   │   ├── authentication/presentation/{providers,screens}/
│   │   ├── donation/presentation/{providers,screens}/
│   │   ├── games/presentation/{providers,screens}/
│   │   ├── home/presentation/screens/
│   │   ├── market/presentation/{providers,screens}/
│   │   ├── onboarding/presentation/screens/
│   │   ├── orders/presentation/{providers,screens}/
│   │   └── umkm/presentation/screens/
│   └── main.dart
├── test/
│   ├── widget_test.dart            # Verifikasi boot Beranda, 5-tab navigation, & Welcome state
│   └── features_test.dart          # Unit test CurrencyFormatter, Market, Donation, Games, & Orders
├── analysis_options.yaml
├── pubspec.yaml
├── README.md
└── PROJECT_CONTEXT.md
```

---

## 9. Kesiapan Integrasi Backend (Roadmap API)

Apabila LIKA nantinya dihubungkan ke backend REST API (misalnya Laravel + Sanctum seperti `TEMPATIN MOBILE`):
1. Tambahkan `dio` + `flutter_secure_storage` untuk Bearer token dan base URL via `--dart-define=API_BASE_URL=...`.
2. Tambahkan layer `data/*_repository.dart` di tiap folder `features/<feature>/data/` dan arahkan `NotifierProvider` memanggil repository tanpa perlu mengubah UI di `presentation/screens/`.
3. Sambungkan payment gateway (mis. Midtrans Snap WebView) pada `PaymentMethodScreen` dan `MarketCartScreen`, serta endpoint tracking kurir real-time pada `OrderTrackingScreen`.

---

## 10. Perintah Penting Development, Testing, ADB & Build

```powershell
# 1. Verifikasi dependensi, analisis statis, & automated tests
flutter pub get
flutter analyze                     # Terverifikasi: No issues found!
flutter test                        # Terverifikasi: 11/11 tests passed

# 2. Jalankan langsung di HP Android fisik (TECNO LJ6 / USB Debugging)
adb devices
flutter devices
flutter run -d 142965556A102985

# 3. Build & instal APK Android
flutter build apk --debug           # Output: build/app/outputs/flutter-apk/app-debug.apk
adb -s 142965556A102985 install -r build/app/outputs/flutter-apk/app-debug.apk
flutter build apk --release
```
