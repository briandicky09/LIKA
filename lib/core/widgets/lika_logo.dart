import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../constants/app_assets.dart';

enum LikaLogoVariant { horizontal, vertical, symbol, splash }

/// Renders the exact original LIKA Figma logo cleanly across Splash, Welcome, Login & AppBar.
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
    final logoImage = Image.asset(
      AppAssets.logoLika,
      height: height,
      fit: BoxFit.contain,
    );

    if (variant == LikaLogoVariant.horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRect(
            child: SizedBox(
              width: height * 1.45,
              height: height * 1.1,
              child: Transform.scale(
                scale: 1.9,
                child: Image.asset(
                  AppAssets.logoLika,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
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
                  height: 1.1,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return ClipRect(
      child: SizedBox(
        height: height,
        child: Transform.scale(
          scale: 1.65,
          child: logoImage,
        ),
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
