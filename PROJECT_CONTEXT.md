# PROJECT CONTEXT: LIKA MOBILE

> **Dokumentasi Proyek Aplikasi Mobile Cross-Platform LIKA (Layanan Interaktif Kusuma Agro — Flutter & Dart)**
>
> *Disusun mengikuti standar arsitektur dan kualitas rekayasa `TEMPATIN MOBILE`, dengan seluruh tampilan dan alur layar mengacu pada desain Figma LIKA.*

---

## 1. Ikhtisar Proyek

**LIKA Mobile** adalah aplikasi mobile agrowisata dan ekosistem UMKM Desa Bumiaji / Kota Batu & Malang berbasis **Flutter 3.50.0 / Dart 3.14.0**. Aplikasi ini menggabungkan:
- **Onboarding & Autentikasi**: Splash, 5-step Onboarding (`Splash 1`–`Splash 5`), Welcome (`Sign Up` / `Sign In`), Login (`Selamat Datang Sobat Agro Malang`), Register, Forgot Password → Verify Email → Create Password.
- **Beranda (`Beranda`)**: Search pill, Promo Banner Carousel, 3×2 Quick Access Tiles (`Agro Tourism`, `Pasar`, `Game`, `UMKM Kita`, `Donasi`, `Agro AI`), Kartu `PESANAN AKTIF` dengan tombol `LACAK`, dan `Momen Wisata`.
- **Agro Tourism (`Jelajah`)**: Katalog kebun & filter kategori (`Semua`, `Petik Apel`, `Kebun Sayur`), Peta interaktif OpenStreetMap (`flutter_map`), Paket Promo & Voucher, Detail Paket Wisata (`Tentang Paket`, `Fasilitas`, `Ulasan`, `Diskusi`), dan Pemilihan Metode Pembayaran.
- **Pasar Rakyat (`Pasar`)**: Katalog komoditas unggulan (`Apel Batu`, `Sayur Segar`, `Stroberi Batu`, `Jeruk Madu Malang`), detail produk dengan stepper kuantitas & kalkulasi harga langsung, serta keranjang & checkout.
- **Pesanan & Lacak Pengiriman (`Pesanan`)**: Daftar pesanan aktif/selesai dan layar `Lacak Pesanan` dengan peta rute kurir + detail resi `0112345678901234` + konfirmasi penerimaan.
- **UMKM Kita (`Bisnis`)**: Dashboard UMKM (`Umkm Dashboard`) dengan shortcut `Pesanan Baru`, `Lacak Pesanan`, progress bar `Pesanan Saat Ini`, serta info akun & sign out.
- **Games (`Game`)**: `GamesHomeScreen` (`LVL 12 • 450 XP`, progres `Koleksi Apel 24/50`), `GameArenaScreen` (OSM), `CatchApelmonScreen` (mini-game tangkap Apelmon penambah XP), dan `GameBasketScreen` (penukaran voucher).
- **Donasi (`Donasi Petani Apel`)**: Progres penggalangan dana peremajaan bibit & pupuk organik, pilihan nominal cepat/kustom, metode pembayaran, dan toggle anonim.
- **Agro AI (`Digro`)**: Asisten chat interaktif untuk rekomendasi kebun, tips petik apel, dan informasi promo.

---

## 2. Arsitektur & Struktur Direktori

```text
LIKA/
├── android/                        # com.lika.mobile, minSdk >= 23, label LIKA
├── ios/                            # Konfigurasi iOS siap build di macOS/Xcode
├── assets/images/                  # 26 aset PNG resmi yang diekstrak dari Figma
├── lib/
│   ├── app/
│   │   ├── app.dart                # MaterialApp.router + AppTheme.light
│   │   ├── router/
│   │   │   ├── app_router.dart     # GoRouter + StatefulShellRoute 5-tab
│   │   │   ├── main_shell.dart     # Floating rounded bottom navigation bar
│   │   │   └── route_names.dart    # RoutePaths constants
│   │   └── theme/                  # app_colors, app_spacing, app_typography, app_theme
│   ├── core/
│   │   ├── constants/app_assets.dart
│   │   ├── storage/prefs_storage.dart
│   │   ├── utils/                  # currency_formatter, validators
│   │   └── widgets/                # LikaButton, LikaCard, LikaTextField, StatusBadge, AppEmptyState
│   ├── features/
│   │   ├── agro_ai/
│   │   ├── agro_tourism/
│   │   ├── authentication/
│   │   ├── donation/
│   │   ├── games/
│   │   ├── home/
│   │   ├── market/
│   │   ├── onboarding/
│   │   ├── orders/
│   │   └── umkm/
│   └── main.dart
├── test/
│   ├── widget_test.dart
│   └── features_test.dart
├── pubspec.yaml
└── PROJECT_CONTEXT.md
```

---

## 3. Tech Stack (`pubspec.yaml`)

- **Framework**: Flutter `3.50.0` / Dart `^3.14.0`
- **State Management**: `flutter_riverpod: ^3.5.0`
- **Navigasi**: `go_router: ^18.1.4`
- **Penyimpanan Lokal**: `shared_preferences: ^2.5.6`
- **UI, Font & Ikon**: `google_fonts: ^9.0.0` (Plus Jakarta Sans & Poppins), `lucide_icons_flutter: ^4.0.3`, `flutter_svg: ^2.4.0`
- **Peta & Format Lokal**: `flutter_map: ^8.3.2`, `latlong2: ^0.10.1`, `intl: ^0.20.3`

---

## 4. Perintah Development, Testing & Build

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release
```
