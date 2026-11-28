import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../constants/app_assets.dart';

enum LikaLogoVariant { horizontal, vertical, symbol, splash }

/// Displays the official Figma LIKA logo inside a unified, high-contrast
/// deep-agro-green badge so both the ribbon emblem and white "LIKA" wordmark stand out.
class LikaLogo extends StatelessWidget {
  const LikaLogo({
    super.key,
    this.variant = LikaLogoVariant.horizontal,
    this.height = 40,
  });

  final LikaLogoVariant variant;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (variant == LikaLogoVariant.horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LogoTile(size: height * 1.15),
          const SizedBox(width: 9),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LIKA',
                style: AppTypography.headingSm.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  height: 1.0,
                ),
              ),
              Text(
                'Kusuma Agro',
                style: AppTypography.caption.copyWith(
                  fontSize: 10,
                  color: AppColors.inkSecondary,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ],
      );
    }

    if (variant == LikaLogoVariant.symbol) {
      return _LogoTile(size: height);
    }

    return _LogoTile(
      size: height,
      borderRadius: (height * 0.24).clamp(16.0, 44.0),
      padding: (height * 0.1).clamp(8.0, 20.0),
    );
  }
}

class _LogoTile extends StatelessWidget {
  const _LogoTile({
    required this.size,
    this.borderRadius,
    this.padding,
  });

  final double size;
  final double? borderRadius;
  final double? padding;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? (size * 0.26).clamp(8.0, 28.0);
    final innerPad = padding ?? (size * 0.12).clamp(3.0, 14.0);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(innerPad),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Image.asset(
        AppAssets.logoLika,
        fit: BoxFit.contain,
      ),
    );
  }
}

/// Subtle, zero-bitmap agro botanical background pattern.
class LikaBrandPattern extends StatelessWidget {
  const LikaBrandPattern({super.key, this.color = Colors.white});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _LikaBotanicalPainter(color: color),
        size: Size.infinite,
      ),
    );
  }
}

class _LikaBotanicalPainter extends CustomPainter {
  const _LikaBotanicalPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width * 0.9, size.height * 0.1),
      96,
      fillPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.9, size.height * 0.1),
      130,
      ringPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.08, size.height * 0.78),
      84,
      fillPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.08, size.height * 0.78),
      116,
      ringPaint,
    );

    for (int i = 0; i < 4; i++) {
      final dx = size.width * (0.18 + i * 0.22);
      final dy = size.height * (i.isEven ? 0.28 : 0.64);
      final path = Path()
        ..moveTo(dx, dy)
        ..quadraticBezierTo(dx + 16, dy - 18, dx + 34, dy - 6)
        ..quadraticBezierTo(dx + 18, dy + 12, dx, dy);
      canvas.drawPath(path, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LikaBotanicalPainter oldDelegate) =>
      oldDelegate.color != color;
}
