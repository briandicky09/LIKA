<div align="center">
  <img src="assets/images/logo_lika.png" alt="LIKA Logo" width="160" />
  <h1>LIKA Mobile</h1>
  <p><strong>Offline-First Flutter App for Agrotourism, Local Market &amp; SME Empowerment in Kota Batu</strong></p>
  <p>
    <a href="#project-overview">Overview</a> ·
    <a href="#features">Features</a> ·
    <a href="#tech-stack">Tech Stack</a> ·
    <a href="#installation">Installation</a> ·
    <a href="#testing">Testing</a> ·
    <a href="#project-structure">Structure</a>
  </p>
</div>

---

## Project Overview

**LIKA Mobile** (*Layanan Interaktif Kusuma Agro*) is an offline-first cross-platform mobile application (**Android & iOS**) built with **Flutter** and **Dart** for agrotourism and apple-farming SME empowerment in **Desa Bumiaji, Kota Batu & Malang**. Designed mobile-first across compact (`320dp`) to tablet (`768dp+`) viewports, it operates 100% locally via `SharedPreferences` persistence, bundled local fonts (`Plus Jakarta Sans` and `Poppins`), feature-first **Riverpod** state management, 5-tab **GoRouter** navigation, and an `OfflineAwareMap` fallback.

---

## Features

- **Onboarding & Local Auth:** SVG-branded splash screen, 5-step responsive onboarding, welcome screen, quick demo login, registration, and local password reset simulation.
- **Home Hub (`Beranda`):** Branded AppBar, cross-module local search, promo carousel, adaptive quick-access tiles, active order summary card with tracking shortcut, orchard recommendations, **Digro AI** shortcut, and **Momen Wisata** gallery.
- **Agrotourism Explorer (`Jelajah`):** Apple & organic farm catalog, `OfflineAwareMap` orchard map, voucher claim flow, `SliverAppBar` package detail views (overview, facilities, reviews, discussion), and simulated e-ticket booking.
- **Local Farmers Market (`Pasar`):** Commodity catalog with quick add-to-cart, product detail views, persistent shopping cart, and local checkout.
- **Orders, SME Hub, Games & Social:** Order list and vertical mobile tracking timeline (`Pesanan`), **UMKM Kita** partner dashboard (`Bisnis`), **Apelmon** orchard mini-game with XP-to-voucher rewards, **Donasi Petani Apel** campaign tracker, and offline **Digro AI** assistant.

---

## Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Framework & Language** | Flutter `3.50.0` · Dart `^3.14.0` |
| **UI & Typography** | `material_ui` (`^1.1.0`) · `google_fonts` (`^9.0.0`, offline bundled) · `lucide_icons_flutter` (`^4.0.3`) · `flutter_svg` (`^2.4.0`) |
| **State Management** | `flutter_riverpod` (`^3.5.0`) — 7 `NotifierProvider` modules |
| **Navigation** | `go_router` (`^18.1.4`) — 5-tab `StatefulShellRoute.indexedStack` + `CustomTransitionPage` |
| **Local Persistence** | `shared_preferences` (`^2.5.6`) for auth session, favorites, cart, orders, XP & donations |
| **Mapping & Formatting** | `flutter_map` (`^8.3.2`) · `latlong2` (`^0.10.1`) · `intl` (`^0.20.3`) |
| **Testing & Linting** | `flutter_test` · `flutter_lints` (`^6.0.0`) |

---

## Screenshots

LIKA Mobile targets native **Android** and **iOS** devices (no Flutter Web target). Bundled offline map preview assets are stored in [`assets/images/agro_map_preview.png`](assets/images/agro_map_preview.png); live device screenshots can be captured from an Android emulator or physical USB device via `flutter run`.

---

## Installation

### Prerequisites

- Flutter SDK (`3.50.0+`, Dart `^3.14.0`)
- Android Studio / Android SDK (or Xcode on macOS for iOS)

### Local Setup

```powershell
git clone https://github.com/briandicky09/LIKA.git
cd LIKA
flutter pub get
flutter devices
flutter run
```

To build a release Android APK:

```powershell
flutter build apk --release
```

---

## Environment Configuration

**LIKA Mobile** runs **100% offline-first** without external backend URLs or `.env` secrets. All typography (`assets/fonts/`), branding vectors (`assets/branding/`), and media assets (`assets/images/`) are bundled inside the application, while runtime state persists locally via `SharedPreferences` (`lib/core/storage/prefs_storage.dart`) and runtime Google Fonts network fetching is explicitly disabled (`GoogleFonts.config.allowRuntimeFetching = false` in `lib/main.dart`).

---

## Usage

1. Launch the app (`flutter run`) and step through the 5-slide onboarding or skip to the Welcome/Login screen.
2. Tap **Masuk Cepat (Akun Demo Sobat Agro)** on the Login screen to enter the 5-tab docked shell immediately without manual registration.
3. Navigate across **Beranda**, **Jelajah**, **Pasar**, **Pesanan**, and **Bisnis**, or explore **Games (Apelmon)**, **Donasi**, and **Digro AI** from the home tiles.

---

## Testing

```powershell
flutter analyze
flutter test
```

**Verified Locally in Audit Session:**
- `flutter analyze`: `No issues found!` (`0` errors/warnings)
- `flutter test`: `14 / 14 passed` (`test/features_test.dart` and `test/widget_test.dart`, covering Riverpod offline persistence and responsive layout sweeps across `320x568`, `360x800`, `390x844`, `412x915`, and `768x1024`)

---

## Project Structure

```text
LIKA/
├── assets/
│   ├── branding/               # LIKA master SVG, horizontal logo, symbol & splash assets
│   ├── fonts/                  # Bundled Plus Jakarta Sans & Poppins .ttf fonts
│   └── images/                 # Product, orchard, moment & mascot assets
├── docs/                       # LIKA_MOBILE_REDESIGN_AUDIT.md & LIKA_MOBILE_REDESIGN_REPORT.md
├── lib/
│   ├── app/                    # LikaApp, GoRouter config, 5-tab MainShell & theme tokens
│   ├── core/                   # Asset constants, SharedPreferences storage, validators & shared widgets
│   └── features/               # agro_ai, agro_tourism, authentication, donation, games, home, market, onboarding, orders, umkm
├── test/                       # features_test.dart & widget_test.dart (14 automated tests)
├── PROJECT_CONTEXT.md
└── pubspec.yaml
```

---

## Author

**Brian Dicky** — Informatics Student at UPN "Veteran" Jawa Timur  
- GitHub: [github.com/briandicky09](https://github.com/briandicky09)  
- LinkedIn: [linkedin.com/in/briandicky](https://www.linkedin.com/in/briandicky/)
