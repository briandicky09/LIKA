import 'package:material_ui/material_ui.dart';

/// LIKA Agrowisata color system derived from the Figma design tokens.
abstract final class AppColors {
  // Primary Agro Greens
  static const Color primary = Color(0xFF1B5E20);
  static const Color primaryDark = Color(0xFF144718);
  static const Color primaryBright = Color(0xFF16A34A);
  static const Color primaryNeon = Color(0xFF1A9F0C);
  static const Color primaryLight = Color(0xFF26E000);

  // Splash & Onboarding Gradients
  static const Color splashTop = Color(0xFF31E30E);
  static const Color splashMid = Color(0xFF82FF72);
  static const Color splashBottom = Color(0xFF0F8400);

  // Button Gradients
  static const Color creamStart = Color(0xFFF6FFC4);
  static const Color creamEnd = Color(0xFFE3FFD5);

  // Surfaces & Canvas
  static const Color canvas = Color(0xFFF8FAF8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F5F1);
  static const Color inputFill = Color(0xFFF3F6F3);

  // Typography & Borders
  static const Color inkPrimary = Color(0xFF191C1B);
  static const Color inkSecondary = Color(0xFF5C6460);
  static const Color inkMuted = Color(0xFF8A948E);
  static const Color borderHairline = Color(0x14000000);
  static const Color borderSubtle = Color(0xFFE5EAE5);

  // Quick Access Tile Tints (Beranda)
  static const Color tileGreenBg = Color(0xFFE8F5E9);
  static const Color tileOrangeBg = Color(0xFFFFF3E0);
  static const Color tileMintBg = Color(0xFFD1FAE5);
  static const Color tilePinkBg = Color(0xFFFCE7F3);
  static const Color tileSkyBg = Color(0xFFBAE6FD);
  static const Color tileGameBg = Color(0xFFEAF7EB);

  // Accents & Status Badges
  static const Color accentOrange = Color(0xFFFF5722);
  static const Color accentAmber = Color(0xFFFACC15);
  static const Color accentBrown = Color(0xFF78350F);

  static const Color successBg = Color(0xFFDCFCE7);
  static const Color successText = Color(0xFF166534);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color warningText = Color(0xFF92400E);
  static const Color transitBg = Color(0xFFFEECE6);
  static const Color transitText = Color(0xFFB45309);
  static const Color dangerBg = Color(0xFFFEE2E2);
  static const Color dangerText = Color(0xFFB91C1C);

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [splashTop, splashMid, splashBottom],
    stops: [0.0, 0.5, 0.9],
  );

  static const LinearGradient primaryCtaGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF39E618), Color(0xFF0F8401)],
  );

  static const LinearGradient bannerGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryNeon, primaryLight],
  );

  static const LinearGradient creamCtaGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [creamStart, creamEnd],
  );
}
