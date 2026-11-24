import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography scale built on Plus Jakarta Sans (Figma UI) and Poppins (Onboarding/Auth).
abstract final class AppTypography {
  static TextStyle get displaySm => GoogleFonts.plusJakartaSans(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.inkPrimary,
    height: 1.2,
  );

  static TextStyle get headingLg => GoogleFonts.plusJakartaSans(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.inkPrimary,
    height: 1.25,
  );

  static TextStyle get headingMd => GoogleFonts.plusJakartaSans(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.inkPrimary,
    height: 1.3,
  );

  static TextStyle get headingSm => GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.inkPrimary,
    height: 1.35,
  );

  static TextStyle get bodyMd => GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.inkPrimary,
    height: 1.45,
  );

  static TextStyle get bodySm => GoogleFonts.plusJakartaSans(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.inkSecondary,
    height: 1.45,
  );

  static TextStyle get label => GoogleFonts.plusJakartaSans(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppColors.inkPrimary,
    height: 1.3,
  );

  static TextStyle get caption => GoogleFonts.plusJakartaSans(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.inkMuted,
    height: 1.3,
  );

  static TextStyle get buttonLg => GoogleFonts.poppins(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.3,
  );

  static TextTheme get textTheme => TextTheme(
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
