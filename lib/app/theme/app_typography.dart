import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Offline-bundled typography scale using Plus Jakarta Sans & Poppins.
abstract final class AppTypography {
  static const String _primaryFont = 'Plus Jakarta Sans';
  static const String _ctaFont = 'Poppins';

  static const TextStyle displaySm = TextStyle(
    fontFamily: _primaryFont,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.inkPrimary,
    height: 1.2,
  );

  static const TextStyle headingLg = TextStyle(
    fontFamily: _primaryFont,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.inkPrimary,
    height: 1.25,
  );

  static const TextStyle headingMd = TextStyle(
    fontFamily: _primaryFont,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.inkPrimary,
    height: 1.3,
  );

  static const TextStyle headingSm = TextStyle(
    fontFamily: _primaryFont,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.inkPrimary,
    height: 1.35,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: _primaryFont,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.inkPrimary,
    height: 1.45,
  );

  static const TextStyle bodySm = TextStyle(
    fontFamily: _primaryFont,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.inkSecondary,
    height: 1.45,
  );

  static const TextStyle label = TextStyle(
    fontFamily: _primaryFont,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppColors.inkPrimary,
    height: 1.3,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: _primaryFont,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.inkMuted,
    height: 1.3,
  );

  static const TextStyle buttonLg = TextStyle(
    fontFamily: _ctaFont,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.3,
  );

  static TextTheme get textTheme => const TextTheme(
    displaySmall: displaySm,
    headlineMedium: headingLg,
    headlineSmall: headingMd,
    titleMedium: headingSm,
    bodyMedium: bodyMd,
    bodySmall: bodySm,
    labelLarge: label,
    labelSmall: caption,
  );
}
