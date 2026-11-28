import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/lika_logo.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';

/// Initial splash screen using LIKA's bespoke SVG brand mark with reduce-motion support.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 950), () {
      if (!mounted) return;
      final auth = ref.read(authSessionProvider);
      if (auth.isAuthenticated) {
        context.go(RoutePaths.beranda);
      } else if (auth.onboardingDone) {
        context.go(RoutePaths.welcome);
      } else {
        context.go(RoutePaths.onboarding);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = AppMotion.reduceMotion(context);
    final screenH = MediaQuery.sizeOf(context).height;
    final logoSize = (screenH * 0.24).clamp(132.0, 200.0);

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LikaLogo(variant: LikaLogoVariant.splash, height: logoSize),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Text(
            'Layanan Interaktif Kusuma Agro\nKota Batu & Malang',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.inkSecondary,
              height: 1.45,
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        children: [
          const Positioned.fill(
            child: LikaBrandPattern(color: AppColors.primary),
          ),
          SafeArea(
            child: Column(
              children: [
                const Spacer(),
                Center(
                  child: reduceMotion
                      ? content
                      : TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.9, end: 1.0),
                          duration: AppMotion.entrance,
                          curve: AppMotion.emphasized,
                          builder: (context, value, child) => Opacity(
                            opacity: ((value - 0.9) / 0.1).clamp(0.0, 1.0),
                            child: Transform.scale(scale: value, child: child),
                          ),
                          child: content,
                        ),
                ),
                const Spacer(),
                const Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: StatusBadge(
                    label: 'Siap Offline • Agrowisata Batu',
                    icon: Icons.eco_rounded,
                    backgroundColor: AppColors.tileGreenBg,
                    textColor: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
