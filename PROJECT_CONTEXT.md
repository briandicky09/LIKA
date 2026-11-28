# PROJECT CONTEXT: LIKA MOBILE

> **Dokumentasi Konteks Komprehensif Proyek Aplikasi Mobile Cross-Platform LIKA (Layanan Interaktif Kusuma Agro — Flutter & Dart — Android & iOS)**
>
> *Terakhir diperbarui: 28 November 2026 | Status Proyek: **Mobile-First Redesign & Branding Selesai — 100% Offline-First, Custom LIKA SVG & Adaptive Launcher/Splash, 14/14 Tests Pass, & Release APK (`68.3 MB`) Terverifikasi***

---

## 1. Ikhtisar Proyek & Visi Bisnis

**LIKA MOBILE** (*Layanan Interaktif Kusuma Agro*) adalah aplikasi mobile cross-platform (**Android & iOS**) berbasis **Flutter** untuk ekosistem agrowisata, pasar hasil bumi, gamifikasi petualangan kebun, donasi petani, dan pemberdayaan UMKM apel di **Desa Bumiaji, Kota Batu & Malang**.

Aplikasi ini dikembangkan secara *feature-first* menggunakan **Riverpod** dan **GoRouter**, dengan `C:\Users\Thinkpad\Downloads\TEMPATIN MOBILE` sebagai referensi standar kualitas implementasi Flutter (navigasi docked, `AppBottomSheet`, `AppDialog`, `CustomTransitionPage`, `AppBreakpoints`, Adaptive Icons, dan Android 12 Splash), sambil tetap menjaga identitas visual agro hijau khas LIKA dan arsitektur offline-first.

### Prinsip Utama Proyek
1. **Mobile-First & Responsive (`320dp`–Tablet)**: Seluruh layar memakai `ResponsiveContent`, `SafeArea`, scrolling aman keyboard, serta lulus uji widget tanpa `RenderFlex overflow` pada viewport `320x568`, `360x800`, `390x844`, `412x915`, dan `768x1024`.
2. **Clean Feature-First & Decoupled State**: Seluruh UI membaca state melalui 7 Riverpod `NotifierProvider` terpersistensi di `SharedPreferences`.
3. **100% Offline-First**: Font lokal `Plus Jakarta Sans` & `Poppins` (`GoogleFonts.config.allowRuntimeFetching = false`), aset SVG/gambar lokal, dan `OfflineAwareMap` yang tidak menggantung saat offline.

---

## 2. Status Progres & Cakupan Implementasi

| Modul / Fase | Status | Ringkasan Hasil |
| :--- | :--- | :--- |
| **Brand Identity & Native Icons** | **Selesai** | 4 SVG brand di `assets/branding/`, launcher `mipmap-*`, Adaptive Icon (`mipmap-anydpi-v26`), Android 12 splash (`values-v31/styles.xml`), 15 iOS `AppIcon`, dan `logo_lika.png` `512x512` (dibuat via `tool/generate_brand_icons.py`). |
| **Asset Audit & Cleanup** | **Selesai** | Menghapus `apelmon.png`, `apelmon_hero.png`, `digro_tips.png`, dan `apple_watermark.png` (`1.15 MB` -> diganti `LikaBrandPattern` vektor). |
| **Design System & Core Widgets** | **Selesai** | `AppColors`, `AppSpacing` (+ `AppBreakpoints`), `AppMotion` (`LikaFadeSlideIn` & reduce-motion), `AppTypography`, `AppTheme`, `LikaLogo`, `AppBottomSheet`, `AppDialog`, `AppErrorState`, `Skeletons`, `LikaAssetImage`, `ResponsiveContent`, `LikaButton`, `LikaCard`, `OfflineAwareMap`. |
| **Navigation Shell & Router** | **Selesai** | `MainShell` docked white bottom bar (`SafeArea`, hairline border, active green pill, live badges) dan `appRouterProvider` dengan `CustomTransitionPage` hormati `disableAnimations`. |
| **Onboarding & Autentikasi** | **Selesai** | `SplashScreen` (`LikaLogo.splash`), `OnboardingScreen` (5 slide scrollable), `WelcomeScreen` adaptif (`320x568` clean), `LoginScreen`, `RegisterScreen`, `RegisterSuccessScreen`, dan simulasi offline `ForgotPassword` → `VerifyEmail` → `CreatePassword`. |
| **Beranda & Agro Tourism (`Jelajah`)** | **Selesai** | `HomeScreen` (`AppBar` berlogo LIKA, search lokal, banner `16:8.2`, grid `LayoutBuilder`, Pesanan Aktif, Rekomendasi Kebun, Digro AI banner, Momen Wisata) dan `AgroTourismScreen` + `PackageDetailScreen` (`SliverAppBar`, 4 tab, `AppBottomSheet`). |
| **Pasar Rakyat (`Pasar`) & `Pesanan`** | **Selesai** | `MarketScreen` dengan quick add-to-cart, `ProductDetailScreen` (`SliverAppBar`), `MarketCartScreen`, `OrdersScreen`, dan `OrderTrackingScreen` (peta proporsional + **timeline vertikal mobile**). |
| **UMKM (`Bisnis`), Games, Donasi & Digro AI** | **Selesai** | `UmkmDashboardScreen` (profil mitra + horizontal KPI strip + settings), `GamesHomeScreen` & `CatchApelmonScreen` (scrollable bebas overflow), `DonationScreen` (`Wrap` nominal), dan `AgroAiScreen`. |
| **QA & Release Build** | **Selesai** | `flutter analyze` (`0 issues`), `flutter test` (`14/14 passed`), `flutter build apk --release` (`68.3 MB`). Uji fisik TECNO LJ6 belum dilakukan pada build redesign ini karena USB device tidak terhubung (`adb devices` kosong). |

---

## 3. Tech Stack & Dependensi (`pubspec.yaml`)

| Komponen | Teknologi / Paket | Versi Terpasang | Keterangan |
| :--- | :--- | :--- | :--- |
| **Framework & Bahasa** | Flutter & Dart | `3.50.0` (stable) / `^3.14.0` | SDK di `C:\src\flutter` |
| **Material Design System** | `material_ui` | `^1.1.0` | Seluruh file memakai `package:material_ui/material_ui.dart` |
| **State Management** | `flutter_riverpod` | `^3.5.0` | 7 `NotifierProvider` & `ProviderScope` |
| **Navigasi** | `go_router` | `^18.1.4` | `StatefulShellRoute.indexedStack` + `CustomTransitionPage` |
| **Penyimpanan Lokal** | `shared_preferences` | `^2.5.6` | Persistensi penuh lintas sesi |
| **Tipografi, SVG & Ikon** | `google_fonts`, `flutter_svg`, `lucide_icons_flutter` | `^9.0.0`, `^2.4.0`, `^4.0.3` | Plus Jakarta Sans & Poppins lokal + SVG brand |
| **Peta & Format Lokal** | `flutter_map`, `latlong2`, `intl` | `^8.3.2`, `^0.10.1`, `^0.20.3` | `OfflineAwareMap` + format Rupiah/IDR |

---

## 4. Environment & Hasil Verifikasi

- **Repository GitHub:** `https://github.com/briandicky09/LIKA`
- **Package Android:** `com.lika.mobile` (`android/app/src/main/res/` lengkap dengan Adaptive Icon & Android 12 splash)
- **Hasil Verifikasi Terbaru (28 November 2026):**
  - `flutter analyze` → `No issues found!`
  - `flutter test` → `14/14 passed` (`test/features_test.dart` + `test/widget_test.dart`)
  - `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk` (`68.3 MB` / `71.664.900` bytes)
  - `adb devices` → tidak ada perangkat terhubung pada saat build ini selesai.
