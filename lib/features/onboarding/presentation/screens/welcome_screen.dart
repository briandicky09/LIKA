import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/widgets/lika_button.dart';

/// Welcome landing screen matching Figma node 4:361 (Splash Screen with Sign Up / Sign In).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: Stack(
          children: [
            Positioned(
              right: -70,
              top: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.16),
                ),
              ),
            ),
            Positioned(
              left: -55,
              bottom: 60,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0.2,
                child: Image.asset(
                  AppAssets.appleWatermark,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 30),
                    Text(
                      'Agrowisata Platform',
                      style: AppTypography.headingMd.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Image.asset(
                      AppAssets.logoLika,
                      height: 240,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Jelajahi Keindahan Alam\nAgrowisata Terbaik Indonesia',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMd.copyWith(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.45,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.white, width: 1.2),
                      ),
                      child: LikaButton(
                        label: 'Sign Up',
                        variant: LikaButtonVariant.primaryGradient,
                        borderRadius: 15,
                        onPressed: () => context.push(RoutePaths.register),
                      ),
                    ),
                    const SizedBox(height: 14),
                    LikaButton(
                      label: 'Sign In',
                      variant: LikaButtonVariant.cream,
                      borderRadius: 15,
                      onPressed: () => context.push(RoutePaths.login),
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
