<div align="center">

<img src="assets/images/logo_lika.png" alt="LIKA Logo" width="180" />

<h3>Layanan Interaktif Kusuma Agro — Platform Agrowisata, Pasar Rakyat & UMKM Kota Batu</h3>

[![Flutter](https://img.shields.io/badge/Flutter-3.50.0-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Riverpod](https://img.shields.io/badge/Riverpod-3.x-2D79C7?style=for-the-badge)](https://riverpod.dev)
[![GoRouter](https://img.shields.io/badge/GoRouter-18.x-1B5E20?style=for-the-badge)](https://pub.dev/packages/go_router)
[![OpenStreetMap](https://img.shields.io/badge/Maps-OpenStreetMap-7EBC6F?style=for-the-badge&logo=openstreetmap&logoColor=white)](https://www.openstreetmap.org)

<p>
  <a href="#fitur-utama">Fitur Utama</a> •
  <a href="#alur-pengguna">Alur Pengguna</a> •
  <a href="#tech-stack--arsitektur">Tech Stack</a> •
  <a href="#cara-menjalankan-local-dev--physical-android-device">Cara Menjalankan</a> •
  <a href="#dokumentasi">Dokumentasi</a>
</p>

</div>

---

## Tentang LIKA Mobile

**LIKA Mobile** adalah aplikasi mobile cross-platform (**Android & iOS**) berbasis **Flutter** untuk ekosistem agrowisata dan pemberdayaan UMKM apel di **Desa Bumiaji, Kota Batu & Malang**.  
Aplikasi ini dirancang dengan pendekatan **mobile-first** (adaptif dari layar kompak `320dp` hingga tablet `768dp+`), bekerja **100% offline-first** melalui persistensi lokal `SharedPreferences`, font lokal (`Plus Jakarta Sans` & `Poppins`), identitas brand vektor SVG khusus LIKA beserta Android Adaptive Icon & Android 12 Native Splash, arsitektur *feature-first* berbasis **Riverpod**, navigasi 5-tab **GoRouter**, serta peta `OfflineAwareMap`.

---

## Fitur Utama

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>Eksplorasi, Wisata & Pasar</h3>
      <ul>
        <li><b>Onboarding & Autentikasi</b>: Splash screen berlogo SVG, 5 langkah onboarding responsif, Welcome, Login (<i>Masuk Cepat Akun Demo</i>), Register, serta simulasi lokal <i>Forgot Password → Verify Email → Create Password</i>.</li>
        <li><b>Beranda</b>: AppBar berlogo LIKA, pencarian lokal lintas modul, promo carousel proporsional, quick tiles adaptif, ringkasan <b>PESANAN AKTIF</b>, rekomendasi kebun, shortcut <b>Digro AI</b>, dan galeri <b>Momen Wisata</b>.</li>
        <li><b>Agro Tourism (Jelajah)</b>: Katalog kebun apel & sayur organik, peta kebun <b>OfflineAwareMap</b>, klaim voucher promo, detail paket <i>SliverAppBar</i> (<i>Tentang, Fasilitas, Ulasan, Diskusi</i>), hingga booking e-tiket simulasi.</li>
        <li><b>Pasar Rakyat (Pasar)</b>: Katalog komoditas petani dengan aksi tambah cepat ke keranjang, detail produk, keranjang belanja, dan checkout lokal.</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>Pesanan, UMKM, Games & Sosial</h3>
      <ul>
        <li><b>Pesanan & Lacak Pengiriman</b>: Daftar pesanan dengan filter status, halaman <b>Lacak Pesanan</b> berpeta rute simulasi + <b>timeline vertikal mobile</b>, salin kode resi, dan konfirmasi penerimaan.</li>
        <li><b>UMKM Kita (Bisnis)</b>: Dashboard mitra mobile-first dengan profil, strip KPI horizontal, akses cepat <b>Pesanan Baru</b> & <b>Lacak Pesanan</b>, ubah alamat/profil lokal, dan logout aman.</li>
        <li><b>Games Petualangan (Apelmon)</b>: Progres level & XP, peta arena kebun, mini-game tangkap <b>Apelmon</b>, serta penukaran XP menjadi voucher di <b>Keranjang Games</b>.</li>
        <li><b>Donasi & Agro AI (Digro)</b>: Kampanye <b>Donasi Petani Apel</b> dengan pilihan nominal fleksibel & riwayat lokal, serta asisten chat offline <b>Digro AI</b>.</li>
      </ul>
    </td>
  </tr>
</table>

---

## Alur Pengguna

```mermaid
flowchart LR
    A["Splash & Onboarding\n(5 Slide LIKA)"] --> B["Welcome / Login / Register\n(Akun Demo atau Daftar)"]
    B --> C["5-Tab Docked Shell\nBeranda • Jelajah • Pasar • Pesanan • Bisnis"]
    C --> D["Agro Tourism\nPilih Kebun & Bayar E-Tiket"]
    C --> E["Pasar Rakyat\nKeranjang & Checkout"]
    C --> F["Game & Donasi\nTangkap Apelmon / Donasi Petani"]
    D --> G["Pesanan & Lacak\nPeta & Timeline Vertikal"]
    E --> G
```

---

## Tech Stack & Arsitektur

| Lapisan | Teknologi |
| :--- | :--- |
| **Framework & Bahasa** | Flutter `3.50.0` • Dart `^3.14.0` |
| **UI & Komponen** | `material_ui` (`^1.1.0`) • `google_fonts` (`^9.0.0`, offline bundled) • `lucide_icons_flutter` (`^4.0.3`) • `flutter_svg` (`^2.4.0`) |
| **State Management** | `flutter_riverpod` (`^3.5.0`) — 7 `NotifierProvider` |
| **Navigasi** | `go_router` (`^18.1.4`) — `StatefulShellRoute.indexedStack` 5-tab & `CustomTransitionPage` |
| **Penyimpanan Lokal** | `shared_preferences` (`^2.5.6`) untuk sesi, favorit, keranjang, pesanan, XP game & donasi |
| **Peta & Format Lokal** | `flutter_map` (`^8.3.2`) • `latlong2` (`^0.10.1`) • `intl` (`^0.20.3`) |

<details>
<summary><b>Struktur Direktori <code>lib/</code> &amp; <code>assets/</code></b></summary>

```text
assets/
├── branding/                    # SVG Master, Horizontal, Symbol, Splash LIKA
├── fonts/                       # Plus Jakarta Sans & Poppins offline (.ttf)
└── images/                      # Aset foto produk, kebun, momen & avatar teraudit
lib/
├── app/
│   ├── app.dart                 # Root MaterialApp.router + AppTheme.light
│   ├── router/                  # app_router.dart, main_shell.dart (Docked), route_names.dart
│   └── theme/                   # app_colors, app_spacing (+ AppBreakpoints), app_motion, app_typography, app_theme
├── core/
│   ├── constants/app_assets.dart
│   ├── storage/prefs_storage.dart
│   ├── utils/                   # currency_formatter.dart, validators.dart
│   └── widgets/                 # LikaLogo, AppBottomSheet, AppDialog, LikaButton, LikaCard, OfflineAwareMap, ResponsiveContent, Skeletons
├── features/
│   ├── agro_ai/                 # Asisten chat offline Digro AI
│   ├── agro_tourism/            # Katalog kebun, peta OSM/offline, promo, Sliver detail, pembayaran
│   ├── authentication/          # Login, Register, Forgot/Verify/Reset Password
│   ├── donation/                # Donasi Petani Apel Batu
│   ├── games/                   # Games Hub, Maps Game Arena, Tangkap Apelmon, Keranjang Games
│   ├── home/                    # Beranda (AppBar, Search, Banner, Grid, Rekomendasi Kebun, Momen Wisata)
│   ├── market/                  # Pasar Rakyat, Sliver Detail Produk, Keranjang & Checkout
│   ├── onboarding/              # Splash, 5-Step Onboarding, Welcome
│   ├── orders/                  # Daftar Pesanan & Lacak Pesanan (Timeline Vertikal Mobile)
│   └── umkm/                    # UMKM Kita Dashboard & Pengaturan Akun
└── main.dart
```

</details>

---

## Cara Menjalankan (Local Dev — Physical Android Device)

Pastikan Flutter SDK terpasang dan HP Android terhubung via USB dengan **USB Debugging** aktif.

### 1. Jalankan di Perangkat Android
```powershell
git clone https://github.com/briandicky09/LIKA.git
cd LIKA
flutter pub get
flutter devices
flutter run
```
> Di halaman Login, klik **Masuk Cepat (Akun Demo Sobat Agro)** untuk langsung masuk ke Beranda tanpa registrasi manual.

### 2. Verifikasi Kualitas & Build APK
```powershell
flutter analyze
flutter test
flutter build apk --release
```

---

## Hasil Verifikasi QA Terakhir

- **`flutter analyze`**: `No issues found!` (`0` error & `0` warning)
- **`flutter test`**: `14 / 14 passed` ([widget_test.dart](test/widget_test.dart) & [features_test.dart](test/features_test.dart)), termasuk sweep responsif tanpa overflow pada viewport **`320x568`**, **`360x800`**, **`390x844`**, **`412x915`**, dan **`768x1024`**
- **`flutter build apk --release`**: Berhasil — `build/app/outputs/flutter-apk/app-release.apk` (`68.3 MB`)
- **Offline-First Verified**: Font lokal (`assets/fonts/`), aset SVG/gambar (`assets/branding/`, `assets/images/`), `OfflineAwareMap`, dan seluruh persistensi `SharedPreferences` berjalan tanpa koneksi internet.

---

## Dokumentasi

- [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) — Ringkasan arsitektur lengkap, daftar layar, state Riverpod, dan panduan build.
- [docs/LIKA_MOBILE_REDESIGN_AUDIT.md](docs/LIKA_MOBILE_REDESIGN_AUDIT.md) — Audit komparatif awal dan inventaris masalah layout/aset.
- [docs/LIKA_MOBILE_REDESIGN_REPORT.md](docs/LIKA_MOBILE_REDESIGN_REPORT.md) — Laporan lengkap hasil redesign mobile-first, branding, dan QA rilis.

<div align="center">
  <br />
  <img src="assets/images/mascot_lika.png" alt="LIKA Mascot" width="48" />
  <br />
  <sub>Built with Flutter — LIKA Agrowisata Platform (Desa Bumiaji, Kota Batu)</sub>
</div>
