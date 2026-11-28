# Audit Redesign Mobile-First — LIKA Mobile

**Proyek:** LIKA Mobile (*Layanan Interaktif Kusuma Agro*)  
**Package:** `com.lika.mobile` | **Target Platform:** Android & iOS (Offline-First)  
**Referensi Standar Implementasi (Read-Only):** `C:\Users\Thinkpad\Downloads\TEMPATIN MOBILE`  
**Tanggal Audit:** 28 November 2026  

---

## 1. Kondisi Layout LIKA Saat Ini

Berdasarkan inspeksi langsung terhadap struktur aktual di `lib/`, `assets/`, `android/`, `ios/`, dan `pubspec.yaml`:

- **Fondasi Arsitektur:** Fitur terstruktur rapi secara feature-first (`agro_ai`, `agro_tourism`, `authentication`, `donation`, `games`, `home`, `market`, `onboarding`, `orders`, `umkm`) menggunakan Riverpod (`NotifierProvider`) dan persistensi offline `SharedPreferences` (`lib/core/storage/prefs_storage.dart`).
- **Navigasi & Shell:** Menggunakan `GoRouter` (`lib/app/router/app_router.dart`) dengan `StatefulShellRoute.indexedStack` 5 tab (`Beranda`, `Jelajah`, `Pasar`, `Pesanan`, `Bisnis`) melalui `MainShell` (`lib/app/router/main_shell.dart`), namun belum menggunakan transisi rute terpusat (`CustomTransitionPage`).
- **Design System:** Sudah memiliki `AppColors`, `AppSpacing`, `AppRadii`, `AppTypography` (font lokal `Plus Jakarta Sans` dan `Poppins`), `AppTheme`, `LikaButton`, `LikaCard`, `StatusBadge`, `OfflineAwareMap`, dan `AppEmptyState`. Namun belum tersedia komponen standar untuk `AppBottomSheet`, `AppDialog`, `SkeletonBox`, `AppErrorState`, `AppMotion`, serta helper responsivitas (`AppBreakpoints`).
- **Identitas Visual & Native Resources:** Masih memakai ikon launcher default Flutter berwarna biru di `android/app/src/main/res/mipmap-*/ic_launcher.png` dan `ios/Runner/Assets.xcassets/AppIcon.appiconset/`, belum memiliki Android Adaptive Icon (`mipmap-anydpi-v26/ic_launcher.xml`), dan belum memiliki konfigurasi native splash Android 12 (`values-v31/styles.xml`).

---

## 2. Halaman yang Layout-nya Tidak Cocok untuk Mobile

| Area / File | Masalah Layout Saat Ini | Dampak Pengguna Mobile |
|---|---|---|
| **MainShell** (`lib/app/router/main_shell.dart`) | Memakai `extendBody: true` dan kapsul melayang tinggi `68px` + margin bawah `10px`. | Mengambil ruang vertikal ~90dp dan memaksa seluruh tab (`Home`, `Jelajah`, `Pasar`, `Pesanan`, `Bisnis`) menambahkan magic padding `bottom: 108`. |
| **OrderTrackingScreen** (`lib/features/orders/presentation/screens/orders_screens.dart`) | Menggunakan pembagian kaku `Expanded(flex: 5)` untuk peta dan `Expanded(flex: 6)` untuk bottom panel, ditambah `_StatusTimeline` horizontal 4 kolom. | Pada layar pendek (`320x568`), orientasi landscape, atau font besar, peta terhimpit sementara label timeline horizontal berimpitan. |
| **ProductDetailScreen** (`lib/features/market/presentation/screens/market_screens.dart`) | Menggunakan `transform: Matrix4.translationValues(0, -24, 0)` pada `Expanded` container di atas foto `290px`. | Meninggalkan celah kosong `24px` di atas sticky bar bawah dan membuat proporsi gambar tidak adaptif pada layar pendek. |
| **GamesHomeScreen** (`lib/features/games/presentation/screens/games_screens.dart`) | Menggunakan `Column` non-scrollable dengan `const Spacer()` langsung di atas background penuh. | Berisiko langsung `RenderFlex overflow` di perangkat `320x568`, landscape, atau saat accessibility font scale dinaikkan. |
| **CatchApelmonScreen** (`lib/features/games/presentation/screens/games_screens.dart`) | Menggunakan `Column` non-scrollable dengan 2x `Spacer()` dan gambar statis `200x200`. | Tidak adaptif pada tinggi layar sempit dan menampilkan aset beresolusi kecil (`game_maskot.png`, 4.7 KB) terlalu besar. |
| **UmkmDashboardScreen** (`lib/features/umkm/presentation/screens/umkm_dashboard_screen.dart`) | Memakai `GridView.count(crossAxisCount: 2, childAspectRatio: 2.15)` ala dashboard desktop dan 2 kotak aksi `height: 150` raksasa. | Kartu KPI terasa sempit secara vertikal bila teks nominal panjang/font besar, sedangkan 2 tombol aksi menghabiskan porsi layar terlalu dominan sebelum informasi pesanan dan akun. |
| **DonationScreen** (`lib/features/donation/presentation/screens/donation_screen.dart`) | Pilihan nominal menggunakan `GridView.count(crossAxisCount: 2, childAspectRatio: 2.9)` dengan rasio tinggi kaku. | Chip nominal berpotensi terpotong pada `320dp` ketika teks membesar (`textScaler > 1.0`). |

---

## 3. Komponen yang Terlalu Besar, Kecil, Padat, atau Tidak Proporsional

1. **Bottom Navigation Pill (`68px` + shadow):** Terlalu tebal dan melayang sehingga memotong konten scroll di belakangnya.
2. **Hero Gambar Statis (`height: 175`, `height: 210`, `height: 290`):** Belum memakai `AspectRatio` responsif (misal `16/9` atau `SliverAppBar` collapsible), sehingga pada tablet terlihat gepeng dan pada ponsel kecil menghabiskan >45% tinggi layar.
3. **Kartu Aksi UMKM (`height: 150`):** Terlalu besar untuk dua pintasan sederhana (`Pesanan Baru` dan `Lacak Pesanan`).
4. **Duplikasi Raw Bottom Sheet & Dialog:** `showModalBottomSheet` dan `AlertDialog` ditulis manual berulang kali di `home_screen.dart`, `package_detail_screen.dart`, `umkm_dashboard_screen.dart`, `games_screens.dart`, `donation_screen.dart`, dan `orders_screens.dart` tanpa drag-handle, close button, `SafeArea`, dan keyboard-inset yang konsisten.
5. **Splash & Onboarding Illustration (`height: 260`):** Pada `OnboardingScreen`, gambar fixed `260px` tanpa scroll wrapper berisiko menekan teks judul dan tombol bawah pada layar `568dp`.

---

## 4. Elemen yang Terpotong atau Berpotensi Overflow

- **Viewport `320dp` & `textScaler > 1.0`:**
  - `GamesHomeScreen`: `Column` + `Spacer` tidak bisa di-scroll -> overflow vertikal.
  - `CatchApelmonScreen`: `Column` + 2x `Spacer` + `200x200` image -> overflow vertikal.
  - `OnboardingScreen`: `PageView` berisi `Column` dengan `height: 260` tanpa `SingleChildScrollView`.
  - `DonationScreen`: `GridView.count(childAspectRatio: 2.9)` + `Row` 3 metode pembayaran -> teks chip & nominal rentan terpotong.
  - `UmkmDashboardScreen`: `_StatCard` dengan `childAspectRatio: 2.15` membatasi tinggi sel KPI saat `CurrencyFormatter.formatRp(totalRevenue)` panjang.
  - `OrderTrackingScreen`: `_StatusTimeline` horizontal 4 langkah sempit di `320dp`.
- **Tablet `>= 600dp`:**
  - Seluruh layar masih membentang penuh (`double.infinity`) tanpa batas lebar maksimal (`maxWidth: 680dp`) dan tanpa kolom grid adaptif, membuat form login, keranjang, dan kartu wisata tampak terlalu melebar.

---

## 5. Navigasi yang Kurang Praktis

1. **Tidak Ada Transisi Antarhalaman Terkonsolidasi:** `app_router.dart` langsung menggunakan `builder:` standar tanpa `CustomTransitionPage` yang konsisten dan tanpa menghormati pengaturan `MediaQuery.disableAnimationsOf(context)`.
2. **Akses Keranjang & Digro AI Tidak Seragam:** Ikon keranjang ada di Beranda dan Pasar, tetapi di `AgroTourismScreen` belum ada header `AppBar` dengan akses cepat Peta & Promo di posisi ergonomis satu tangan.
3. **Register & Onboarding Flow:** Pada `WelcomeScreen`, tombol `Sign Up` dan `Sign In` terbungkus border manual yang menumpuk gaya, sedangkan link antara `LoginScreen` dan `RegisterScreen` belum seragam dengan komponen `LikaButton` terbaru.
4. **Halaman Detail tanpa Collapsible AppBar:** `PackageDetailScreen` menaruh `AppBar` putih statis di atas `PageView`, sementara `ProductDetailScreen` menaruh tombol kembali melayang di atas foto tanpa `SliverAppBar` scroll-aware.

---

## 6. Audit Aset Gambar (`assets/images/`)

Hasil inspeksi ukuran file dan referensi aktual seluruh 26 file di `assets/images/`:

| File Aset | Ukuran | Format Aktual | Referensi UI (`lib/`) | Status & Tindakan |
|---|---:|---|---|---|
| `apelmon.png` | 849 B | JPEG | 0 referensi (`unused`) | **HAPUS** — aset mati dan sangat buram. |
| `apelmon_hero.png` | 1.5 KB | JPEG | Hanya deklarasi di `app_assets.dart` (0 UI) | **HAPUS** — tidak pernah ditampilkan di UI. |
| `digro_tips.png` | 2.7 KB | JPEG | Hanya deklarasi di `app_assets.dart` (0 UI) | **HAPUS** — duplikat kecil dari `agro_ai_avatar.png`. |
| `apple_watermark.png` | 1.15 MB | PNG (1024x1536) | Overlay opacity 0.16–0.20 di Splash/Onboarding/Welcome | **HAPUS** — diganti pola vektor `CustomPaint` ringan (<1 KB, hemat >1.1 MB APK). |
| `game_profil.png` | 2.1 KB | JPEG | Avatar kecil di `GamesHomeScreen` | Pertahankan sementara / lapisi container avatar agar tajam. |
| `game_maskot.png` | 4.8 KB | JPEG | Maskot di `GamesHomeScreen`, `CatchApelmonScreen` (`200x200`!), `GameBasketScreen` | **Kurangi porsi tampilan:** di `CatchApelmonScreen` jangan direnggangkan `200x200`; pakai visual vektor/maskot resolusi tinggi (`mascot_lika.png`) agar tajam. |
| `logo_lika.png` | 250 KB | PNG (1536x1024) | Splash, Onboarding, Welcome, Login, README | **GANTI** dengan identitas SVG LIKA baru (`assets/branding/lika_logo_*.svg`) + regenerate `logo_lika.png` resolusi bersih untuk dokumentasi. |
| `agro_ai_avatar.png` | 105 KB | PNG (500x500) | Beranda & Digro AI Chat | **Pertahankan** — bersih dan tajam. |
| `kebun_cakka.png`, `kebun_bisma.png`, `paket_apel_hero.png`, `promo_banner.png`, `agro_map_preview.png`, `donasi_orchard.png`, `game_orchard_bg.png` | 112 KB – 630 KB | PNG (512x512) | Katalog wisata, banner, peta fallback, donasi, games | **Pertahankan** dengan `AspectRatio` & `BoxFit.cover` seragam. |
| `market_apel.png`, `market_sayur.png`, `market_stroberi.png` | 346 KB – 1.56 MB | PNG | Katalog & detail Pasar Rakyat | **Pertahankan** dengan thumbnail proporsional. |
| `momen_apel.png`, `momen_jeruk.png`, `momen_rice.png`, `avatar_ananda.png`, `avatar_petani.png`, `review_photo_1.png`, `review_photo_2.png`, `mascot_lika.png` | 18 KB – 2.36 MB | PNG / JPEG | Momen wisata, ulasan, profil, onboarding | **Pertahankan** dengan `LikaAssetImage` error fallback. |

Selain aset dalam `assets/images/`, **ikon aplikasi Android (`mipmap-*`) dan iOS (`AppIcon.appiconset`) masih default Flutter biru**. Seluruh aset branding, adaptive icon (`mipmap-anydpi-v26`), dan Android 12 native splash (`values-v31/styles.xml`) wajib dibuat khusus untuk LIKA.

---

## 7. Halaman yang Memerlukan Redesign Besar

1. **`MainShell` (Bottom Navigation):** Ganti floating pill `extendBody: true` menjadi docked mobile navigation bar bersih dengan hairline border, `SafeArea`, dan indikator aktif lembut tanpa menutupi konten.
2. **`HomeScreen` (Beranda):** Tata ulang menjadi `AppBar` ringkas berlogo SVG LIKA + keranjang + profil sheet, search bar terintegrasi, banner `16:8.5`, grid akses cepat responsif (`LayoutBuilder`), strip Pesanan Aktif, preview Rekomendasi Kebun, kartu ajakan Digro AI, dan Momen Wisata.
3. **`AgroTourismScreen` & `PackageDetailScreen`:** Tambahkan `AppBar` dengan aksi Peta/Promo di `AgroTourismScreen`, kartu `16:9` responsif; bangun ulang `PackageDetailScreen` memakai `CustomScrollView` + `SliverAppBar` collapsible + `AppBottomSheet` ulasan/diskusi.
4. **`MarketScreen` & `ProductDetailScreen`:** Rapikan katalog dengan tombol tambah cepat ke keranjang (`+`), hapus hack `Matrix4.translationValues(0, -24, 0)` pada `ProductDetailScreen` dan ganti dengan `CustomScrollView` + `SliverAppBar` + sticky bar bawah.
5. **`OrdersScreen` & `OrderTrackingScreen`:** Ganti split `flex: 5 / flex: 6` & timeline horizontal sempit pada `OrderTrackingScreen` dengan layout scrollable terpadu: peta proporsional + ringkasan resi + **timeline vertikal mobile** (`Dibuat` -> `Disiapkan Mitra` -> `Simulasi Pengiriman` -> `Diterima`).
6. **`UmkmDashboardScreen` (Bisnis):** Hilangkan grid KPI `childAspectRatio: 2.15` ala desktop dan dua kotak raksasa `150px`; ubah menjadi kartu profil mitra + strip statistik scrollable horizontal + tombol aksi proporsional + kartu pesanan aktif + daftar menu Akun & Pengaturan terstruktur.
7. **`GamesHomeScreen` & `CatchApelmonScreen`:** Ubah menjadi layout scrollable (`LayoutBuilder` + `SingleChildScrollView`) agar 100% bebas overflow di `320x568`, dengan target visual tajam dan kontrol sentuh ergonomis.
8. **`DonationScreen`:** Ganti `GridView.count(childAspectRatio: 2.9)` dengan `Wrap` nominal responsif, `AppBottomSheet` metode pembayaran, dan `AppDialog` konfirmasi.
9. **`AgroAiScreen`:** Tambahkan kartu pengantar Digro saat percakapan baru dimulai, header lebih bersih, bubble directional rapi, dan composer sticky aman keyboard.

---

## 8. Halaman yang Cukup Disempurnakan

1. **`SplashScreen`:** Gunakan `LikaLogo.splash` SVG baru, tambahkan transisi halus hormati `disableAnimations`, dan hilangkan watermark bitmap 1.15 MB.
2. **`OnboardingScreen`:** Bungkus isi slide dengan `SingleChildScrollView`, gunakan proporsi gambar adaptif (max `240dp`), perjelas progress pill & tombol navigasi satu tangan.
3. **`WelcomeScreen`:** Tampilkan `LikaLogo` baru dengan pola vektor ringan, rapikan jarak tombol `Masuk` / `Daftar Akun Baru` / `Mode Demo Offline`.
4. **Auth Flow (`LoginScreen`, `RegisterScreen`, `RegisterSuccessScreen`, `ForgotPasswordScreen`, `VerifyEmailScreen`, `CreatePasswordScreen`):** Seragamkan lebar maksimal responsif (`ResponsiveContent`), `AppBar` konsisten, `AppBottomSheet` untuk syarat & ketentuan, dan pastikan tautan Daftar mudah ditemukan dari Welcome maupun Login.
5. **Sub-halaman Checkout & Peta (`AgroMapScreen`, `PromoPackagesScreen`, `PaymentMethodScreen`, `BookingSuccessScreen`, `MarketCartScreen`, `MarketSuccessScreen`, `GameArenaScreen`, `GameBasketScreen`):** Terapkan `ResponsiveContent`, `AppDialog` konfirmasi hapus/tukar, dan spacing token `AppSpacing`.

---

## 9. Rekomendasi Layout Baru per Halaman

- **Standar Umum:** Maksimal lebar konten `680dp` terpusat pada tablet (`>=600dp`), padding horizontal adaptif (`12dp` untuk `<360dp`, `16dp` untuk `360-599dp`, `24dp` untuk `>=600dp`), seluruh form berada dalam `SingleChildScrollView` dengan `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag`, dan setiap CTA bawah dibungkus `SafeArea(top: false)`.
- **Pola Detail:** `CustomScrollView` + `SliverAppBar(expandedHeight: 240..280, pinned: true)` + body kartu rapi + sticky bottom bar.
- **Pola Modal & Konfirmasi:** Seluruh sheet memakai `AppBottomSheet.show` (drag handle, title, close icon, `viewInsets.bottom` padding) dan seluruh konfirmasi destruktif/simulasi transaksi memakai `AppDialog.confirm`.

---

## 10. Perbandingan Standar Implementasi dengan `TEMPATIN MOBILE`

| Aspek Teknis | Implementasi di `TEMPATIN MOBILE` (Referensi) | Kondisi LIKA Saat Ini | Target Redesign LIKA |
|---|---|---|---|
| **Bottom Navigation Shell** | `CustomerShell` memakai `BottomNavigationBar` docked putih bersih + hairline top border (`1px`), tanpa overlap konten. | `MainShell` memakai `extendBody: true` + kapsul melayang 68px + margin bawah manual `108px`. | **Docked LIKA Navigation Bar** di `Scaffold.bottomNavigationBar` dengan `SafeArea`, indikator kapsul hijau lembut, dan zero overlap. |
| **Bottom Sheet & Dialog** | `AppBottomSheet` terstandar (drag handle, header, close button, scroll + keyboard padding). | Raw `showModalBottomSheet` dan `AlertDialog` tersebar di 6 file berbeda. | Buat `AppBottomSheet` & `AppDialog` terpusat beridentitas LIKA. |
| **Router & Transisi** | `app_router.dart` memakai `CustomTransitionPage` dengan durasi seragam dan redirect terpusat. | `GoRoute(builder: ...)` tanpa transisi custom. | `CustomTransitionPage` (fade + slide ringan `260ms`) yang otomatis nonaktif bila `disableAnimations` aktif. |
| **Explore / Katalog** | `ExploreScreen` memakai `AppBar` terintegrasi + filter/search terstruktur + jarak konsisten. | `AgroTourismScreen` & `MarketScreen` tidak memiliki `AppBar`, langsung `SafeArea` + `ListView`. | Gunakan `AppBar` bersih dengan tombol Peta/Promo/Keranjang + search bar & filter responsif. |
| **Branding, Launcher & Android 12 Splash** | Memiliki `mipmap-anydpi-v26/ic_launcher.xml`, `drawable-*/ic_launcher_foreground.png`, `values-v31/styles.xml`, dan `android12splash.png`. | Masih default Flutter blue `"F"` icon di semua density & iOS, tanpa adaptive icon dan tanpa `values-v31` splash. | Desain logo SVG khusus LIKA + generate lengkap Android `mipmap-*`, Adaptive Icon, Android 12 native splash, dan iOS `AppIcon`. |
