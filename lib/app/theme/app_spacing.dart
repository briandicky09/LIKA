import 'package:material_ui/material_ui.dart';

/// Spacing, breakpoints, and border-radius design tokens for LIKA Mobile.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: lg);
}

abstract final class AppBreakpoints {
  static const double compactPhone = 360;
  static const double mediumPhone = 412;
  static const double tablet = 600;
  static const double maxContentWidth = 680;

  static double horizontalPadding(double width) {
    if (width < compactPhone) return 12;
    if (width >= tablet) return 24;
    return 16;
  }

  static bool isCompact(double width) => width < compactPhone;
  static bool isTablet(double width) => width >= tablet;
}

abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 24;
  static const double banner = 28;
  static const double pill = 999;

  static BorderRadius get inputRadius => BorderRadius.circular(md);
  static BorderRadius get buttonRadius => BorderRadius.circular(16);
  static BorderRadius get cardRadius => BorderRadius.circular(lg);
  static BorderRadius get bannerRadius => BorderRadius.circular(banner);
  static BorderRadius get sheetRadius =>
      const BorderRadius.vertical(top: Radius.circular(xl));
  static BorderRadius get pillRadius => BorderRadius.circular(pill);
}
