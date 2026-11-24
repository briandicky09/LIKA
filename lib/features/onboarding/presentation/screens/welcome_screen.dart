import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';

/// Welcome landing screen matching Figma node 4:361, responsive across all viewports.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 26,
                      vertical: 20,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 40,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            const SizedBox(height: 16),
                            Text(
                              'Agrowisata Platform',
                              style: AppTypography.headingMd.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            const SizedBox(height: 16),
                            Image.asset(
                              AppAssets.logoLika,
                              height: (constraints.maxHeight * 0.27)
                                  .clamp(140.0, 230.0),
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Jelajahi Keindahan Alam\nAgrowisata Terbaik Indonesia',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodyMd.copyWith(
                                color: Colors.white,
                                fontSize: 15.5,
                                height: 1.45,
                              ),
                            ),
                            const Spacer(),
                            const SizedBox(height: 24),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.2,
                                ),
                              ),
                              child: LikaButton(
                                label: 'Sign Up',
                                variant: LikaButtonVariant.primaryGradient,
                                size: LikaButtonSize.large,
                                borderRadius: 15,
                                onPressed: () =>
                                    context.push(RoutePaths.register),
                              ),
                            ),
                            const SizedBox(height: 12),
                            LikaButton(
                              label: 'Sign In',
                              variant: LikaButtonVariant.cream,
                              size: LikaButtonSize.large,
                              borderRadius: 15,
                              onPressed: () => context.push(RoutePaths.login),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () async {
                                await ref
                                    .read(authSessionProvider.notifier)
                                    .signIn(
                                      identifier: 'sobat.agro@lika.id',
                                      keepSignedIn: true,
                                    );
                                if (context.mounted) {
                                  context.go(RoutePaths.beranda);
                                }
                              },
                              child: Text(
                                'Masuk Cepat Mode Demo Offline',
                                style: AppTypography.label.copyWith(
                                  color: Colors.white,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
