<div align="center">

<img src="assets/images/logo_lika.png" alt="LIKA Logo" width="210" />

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
Seluruh tampilan dan pengalaman pengguna diimplementasikan langsung dari desain **Figma LIKA** dengan sistem visual hijau agro segar (`#1B5E20` Primary, `#16A34A` Accent CTA, `#F8FAF8` Canvas, tipografi **Plus Jakarta Sans** & **Poppins**), arsitektur *feature-first* berbasis **Riverpod**, navigasi **GoRouter** 5-tab, serta peta interaktif **OpenStreetMap**.

---

## Fitur Utama

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>Eksplorasi, Wisata & Pasar</h3>
      <ul>
        <li><b>Onboarding & Autentikasi</b>: Splash screen, 5 langkah onboarding interaktif, Welcome (<i>Sign Up / Sign In</i>), Login (<i>Masuk Cepat Akun Demo</i>), Register, serta alur <i>Forgot Password → Verify Email → Create Password</i>.</li>
        <li><b>Beranda</b>: Pencarian cepat, carousel promo panen raya, 6 <i>Quick Access Tiles</i>, kartu ringkasan <b>PESANAN AKTIF</b> dengan tombol <code>LACAK</code>, dan galeri cerita <b>Momen Wisata</b>.</li>
        <li><b>Agro Tourism (Jelajah)</b>: Katalog kebun apel & sayur organik, filter kategori, peta sebaran kebun <b>OpenStreetMap</b>, klaim voucher promo, detail paket (<i>Tentang Paket, Fasilitas, Ulasan, Diskusi</i>), hingga pilih metode pembayaran & e-tiket.</li>
        <li><b>Pasar Rakyat (Pasar)</b>: Katalog komoditas unggulan (<i>Apel Batu, Sayur Segar, Stroberi Batu, Jeruk Madu</i>), detail produk dengan kalkulator kuantitas, keranjang belanja, dan checkout.</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>Pesanan, UMKM, Games & Sosial</h3>
      <ul>
        <li><b>Pesanan & Lacak Pengiriman</b>: Daftar pesanan Pasar Rakyat & Agro Tourism, lengkap dengan layar <b>Lacak Pesanan</b> berpeta rute kurir, kode resi, estimasi tiba, dan konfirmasi penerimaan.</li>
        <li><b>UMKM Kita (Bisnis)</b>: <i>Umkm Dashboard</i> dengan akses cepat <b>Pesanan Baru</b>, <b>Lacak Pesanan</b>, indikator progres pengiriman aktif, serta manajemen akun mitra.</li>
        <li><b>Games Petualangan (Apelmon)</b>: Progres level & XP (<code>LVL 12 • 450 XP</code>), peta arena OpenStreetMap, mini-game tangkap <b>Apelmon</b>, dan <b>Keranjang Games</b> untuk penukaran voucher wisata.</li>
        <li><b>Donasi & Agro AI (Digro)</b>: Kampanye <b>Donasi Petani Apel</b> dengan pilihan nominal cepat/kustom & progres donasi langsung, serta asisten chat pintar <b>Digro (Agro AI)</b>.</li>
      </ul>
    </td>
  </tr>
</table>

---

## Alur Pengguna

```mermaid
flowchart LR
    A["Splash & Onboarding\n(5 Slide LIKA)"] --> B["Welcome / Login\n(Akun Demo atau Daftar)"]
    B --> C["5-Tab Main Shell\nBeranda • Jelajah • Pasar • Pesanan • Bisnis"]
    C --> D["Agro Tourism\nPilih Kebun & Bayar E-Tiket"]
    C --> E["Pasar Rakyat\nKeranjang & Checkout"]
    C --> F["Game & Donasi\nTangkap Apelmon / Donasi Petani"]
    D --> G["Pesanan & Lacak\nPeta Rute & Konfirmasi Terima"]
    E --> G
```

---

## Tech Stack & Arsitektur

| Lapisan | Teknologi |
| :--- | :--- |
| **Framework & Bahasa** | Flutter `3.50.0` • Dart `^3.14.0` |
| **UI & Komponen** | `material_ui` (`^1.1.0`) • `google_fonts` (`^9.0.0`) • `lucide_icons_flutter` (`^4.0.3`) • `flutter_svg` (`^2.4.0`) |
| **State Management** | `flutter_riverpod` (`^3.5.0`) |
| **Navigasi** | `go_router` (`^18.1.4`) dengan `StatefulShellRoute.indexedStack` 5-tab |
| **Penyimpanan Lokal** | `shared_preferences` (`^2.5.6`) untuk sesi, favorit, XP game & progres donasi |
| **Peta & Format Lokal** | `flutter_map` (`^8.3.2`) • `latlong2` (`^0.10.1`) • `intl` (`^0.20.3`) |

<details>
<summary><b>Struktur Direktori <code>lib/</code></b></summary>

```text
lib/
├── app/
│   ├── app.dart                 # MaterialApp.router + AppTheme.light
│   ├── router/                  # app_router.dart, main_shell.dart, route_names.dart
│   └── theme/                   # app_colors, app_spacing, app_typography, app_theme
├── core/
│   ├── constants/app_assets.dart
│   ├── storage/prefs_storage.dart
│   ├── utils/                   # currency_formatter.dart, validators.dart
│   └── widgets/                 # LikaButton, LikaCard, LikaTextField, StatusBadge, AppEmptyState
├── features/
│   ├── agro_ai/                 # Asisten chat Digro (Agro AI)
│   ├── agro_tourism/            # Katalog kebun, peta OSM, promo, detail paket, pembayaran
│   ├── authentication/          # Login, Register, Forgot/Verify/Reset Password
│   ├── donation/                # Donasi Petani Apel Batu
│   ├── games/                   # Games Hub, Maps Game Arena, Tangkap Apelmon, Keranjang Games
│   ├── home/                    # Beranda (Banner, Quick Tiles, Pesanan Aktif, Momen Wisata)
│   ├── market/                  # Pasar Rakyat, Detail Produk, Keranjang & Checkout
│   ├── onboarding/              # Splash, 5-Step Onboarding, Welcome
│   ├── orders/                  # Daftar Pesanan & Lacak Pesanan
│   └── umkm/                    # UMKM Kita Dashboard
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
flutter build apk --debug
flutter build apk --release
```

---

## Hasil Verifikasi QA Terakhir

- **`flutter analyze`**: `No issues found!` (`0` error & `0` warning)
- **`flutter test`**: `11 / 11 passed` ([widget_test.dart](test/widget_test.dart) & [features_test.dart](test/features_test.dart))
- **`flutter build apk --debug`**: Berhasil (`build/app/outputs/flutter-apk/app-debug.apk`)
- **Offline-First Verified**: Font lokal (`assets/fonts/`), aset gambar (`assets/images/`), `OfflineAwareMap`, dan seluruh persistensi `SharedPreferences` berjalan tanpa koneksi internet.

---

## Dokumentasi

- [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) — Ringkasan arsitektur lengkap, pemetaan layar Figma, daftar fitur, dan panduan build.

<div align="center">
  <br />
  <img src="assets/images/mascot_lika.png" alt="LIKA Mascot" width="48" />
  <br />
  <sub>Built with Flutter — LIKA Agrowisata Platform (Desa Bumiaji, Kota Batu)</sub>
</div>
